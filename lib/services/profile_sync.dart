import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../common/diagnostic_redaction.dart';
import '../common/subscription_changes.dart';
import '../enum/enum.dart';
import '../models/profile.dart';

typedef ProfileSyncFailure = ({Profile profile, Object error});

enum ProfileSyncStatus { updated, failed, local, busy, removed, changed }

enum ProfileSyncIssue {
  network,
  timeout,
  auth,
  rateLimited,
  server,
  tls,
  format,
  io,
  unknown,
}

/// A receipt contains no download snapshot, response, or raw exception.
class ProfileSyncItem {
  const ProfileSyncItem({
    required this.id,
    required this.label,
    required this.requestKey,
    required this.status,
    this.issue,
    this.shared = false,
    this.changes,
  });

  final String id;
  final String label;
  final String requestKey;
  final ProfileSyncStatus status;
  final ProfileSyncIssue? issue;
  final bool shared;
  final SubscriptionChangeSummary? changes;

  ProfileSyncItem copyWith({
    String? label,
    ProfileSyncStatus? status,
    ProfileSyncIssue? issue,
    bool? shared,
    SubscriptionChangeSummary? changes,
  }) => ProfileSyncItem(
    id: id,
    label: label ?? this.label,
    requestKey: requestKey,
    status: status ?? this.status,
    issue: issue ?? this.issue,
    shared: shared ?? this.shared,
    changes: (status ?? this.status) == ProfileSyncStatus.updated
        ? changes ?? this.changes
        : null,
  );
}

class ProfileSyncReport {
  ProfileSyncReport(Iterable<ProfileSyncItem> items, {int? total})
    : items = List.unmodifiable(items),
      total = total ?? items.length;

  final List<ProfileSyncItem> items;
  final int total;
  int get completed => items.length;
  int get updated =>
      items.where((item) => item.status == ProfileSyncStatus.updated).length;
  int get failed =>
      items.where((item) => item.status == ProfileSyncStatus.failed).length;
  int get skipped => completed - updated - failed;
  Iterable<String> get retryIds => items
      .where((item) => item.status == ProfileSyncStatus.failed)
      .map((item) => item.id);
}

/// Only an opaque identity survives in a result used for a later retry.
String profileSyncRequestKey(Profile profile) => sha256
    .convert(
      utf8.encode(
        jsonEncode([
          profile.id,
          profile.url,
          profile.ageSecretKey,
          profile.skipCertVerify,
          profile.userAgent,
        ]),
      ),
    )
    .toString();

class ProfileSyncSourceException extends StateError {
  ProfileSyncSourceException(this.status)
    : super('Subscription source ${status.name}');
  final ProfileSyncStatus status;
}

class ProfileSyncException implements Exception {
  const ProfileSyncException(this.issue);
  final ProfileSyncIssue issue;

  @override
  String toString() => 'ProfileSyncException(${issue.name})';
}

ProfileSyncIssue profileSyncIssue(Object error) {
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) return ProfileSyncIssue.auth;
    if (status == 429) return ProfileSyncIssue.rateLimited;
    if (status != null && status >= 500) return ProfileSyncIssue.server;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ProfileSyncIssue.timeout,
      DioExceptionType.badCertificate => ProfileSyncIssue.tls,
      DioExceptionType.connectionError => ProfileSyncIssue.network,
      _ =>
        error.error is TlsException
            ? ProfileSyncIssue.tls
            : error.error is SocketException
            ? ProfileSyncIssue.network
            : ProfileSyncIssue.unknown,
    };
  }
  return switch (error) {
    TimeoutException() => ProfileSyncIssue.timeout,
    TlsException() => ProfileSyncIssue.tls,
    SocketException() => ProfileSyncIssue.network,
    FileSystemException() => ProfileSyncIssue.io,
    FormatException() => ProfileSyncIssue.format,
    _ => ProfileSyncIssue.unknown,
  };
}

/// Keep recognizable friendly names, never URLs, credentials or path details.
String profileSyncSafeLabel(String? value) {
  final label = value?.trim() ?? '';
  if (label.isEmpty ||
      label.length > 256 ||
      redactDiagnosticText(label) != label ||
      label.contains(RegExp(r'[\x00-\x1f\\/?=&@:]')) ||
      label.contains(
        RegExp(
          r'\b(?:age-secret-key|bearer|basic|token|password|credential|authorization|cookie)\b|'
          r'\b(?:[0-9]{1,3}\.){3}[0-9]{1,3}\b|'
          r'\b[a-z0-9-]+(?:\.[a-z0-9-]+)*\.[a-z]{2,63}\b|'
          r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b|'
          r'[A-Za-z0-9._~+-]{32,}',
          caseSensitive: false,
        ),
      )) {
    return '';
  }
  return label;
}

/// Reserve queued members up front, sharing only the same source revision.
class ProfileSyncQueue {
  ProfileSyncQueue({this.limit = 3}) : assert(limit > 0);

  final int limit;
  final _pending =
      <
        String,
        ({
          String requestKey,
          bool Function() isCurrent,
          Future<ProfileSyncItem> result,
        })
      >{};
  final _queue = Queue<Future<void> Function()>();
  int _active = 0;

  Future<ProfileSyncItem> _schedule({
    required Profile profile,
    required Future<void> Function(Profile profile) update,
    Future<SubscriptionChangeSummary?> Function(Profile profile)?
    updateWithInsights,
    required void Function(String id, bool value) setUpdating,
    Profile? Function(String id)? readCurrent,
    bool Function(String id, String requestKey)? isCurrent,
    String? expectedRequest,
  }) {
    final requestKey = profileSyncRequestKey(profile);
    final receipt = ProfileSyncItem(
      id: profile.id,
      label: profileSyncSafeLabel(profile.label),
      requestKey: requestKey,
      status: ProfileSyncStatus.updated,
    );
    ProfileSyncStatus? stale(Profile current) {
      if (expectedRequest != null &&
          expectedRequest != profileSyncRequestKey(current)) {
        return ProfileSyncStatus.changed;
      }
      if (profileSyncRequestKey(current) != requestKey ||
          isCurrent?.call(profile.id, requestKey) == false) {
        return ProfileSyncStatus.changed;
      }
      return null;
    }

    final current = readCurrent == null ? profile : readCurrent(profile.id);
    if (current == null) {
      return Future.value(receipt.copyWith(status: ProfileSyncStatus.removed));
    }
    final invalid = stale(current);
    if (invalid != null) {
      return Future.value(receipt.copyWith(status: invalid));
    }
    if (current.type == ProfileType.file) {
      return Future.value(receipt.copyWith(status: ProfileSyncStatus.local));
    }
    final pending = _pending[profile.id];
    if (pending != null) {
      if (pending.requestKey != requestKey || !pending.isCurrent()) {
        return Future.value(
          receipt.copyWith(status: ProfileSyncStatus.changed),
        );
      }
      return pending.result.then((item) => item.copyWith(shared: true));
    }
    if (current.isUpdating) {
      return Future.value(receipt.copyWith(status: ProfileSyncStatus.busy));
    }
    final result = Completer<ProfileSyncItem>();
    _pending[profile.id] = (
      requestKey: requestKey,
      isCurrent: () {
        final latest = readCurrent == null ? profile : readCurrent(profile.id);
        return latest != null && stale(latest) == null;
      },
      result: result.future,
    );
    _queue.add(() async {
      var item = receipt;
      var started = false;
      try {
        final latest = readCurrent == null ? profile : readCurrent(profile.id);
        final invalid = latest == null
            ? ProfileSyncStatus.removed
            : stale(latest);
        if (invalid != null) {
          item = receipt.copyWith(status: invalid);
        } else if (latest!.isUpdating) {
          item = receipt.copyWith(status: ProfileSyncStatus.busy);
        } else {
          started = true;
          setUpdating(profile.id, true);
          if (updateWithInsights != null) {
            item = receipt.copyWith(changes: await updateWithInsights(latest));
          } else {
            await update(latest);
          }
        }
      } catch (error) {
        item = error is ProfileSyncSourceException
            ? receipt.copyWith(status: error.status)
            : receipt.copyWith(
                status: ProfileSyncStatus.failed,
                issue: profileSyncIssue(error),
              );
      } finally {
        if (started) {
          try {
            setUpdating(profile.id, false);
          } catch (error) {
            item = receipt.copyWith(
              status: ProfileSyncStatus.failed,
              issue: profileSyncIssue(error),
            );
          }
        }
        result.complete(item);
        _pending.remove(profile.id);
        _active--;
        _pump();
      }
    });
    _pump();
    return result.future;
  }

  void _pump() {
    while (_active < limit && _queue.isNotEmpty) {
      _active++;
      unawaited(_queue.removeFirst()());
    }
  }
}

Future<ProfileSyncReport> syncProfileBatch({
  required Iterable<Profile> profiles,
  required Future<void> Function(Profile profile) update,
  Future<SubscriptionChangeSummary?> Function(Profile profile)?
  updateWithInsights,
  required void Function(String profileId, bool isUpdating) setUpdating,
  ProfileSyncQueue? queue,
  Profile? Function(String id)? readCurrent,
  bool Function(String id, String requestKey)? isCurrent,
  Map<String, String>? expectedRequests,
  void Function(ProfileSyncReport report)? onProgress,
}) async {
  final scheduler = queue ?? ProfileSyncQueue(limit: 1);
  final unique = <String, Profile>{};
  for (final profile in profiles) {
    unique.putIfAbsent(profile.id, () => profile);
  }
  final ordered = unique.values.toList(growable: false);
  final completed = <String, ProfileSyncItem>{};
  void notify() {
    try {
      final progressItems = <ProfileSyncItem>[];
      for (final profile in ordered) {
        final item = completed[profile.id];
        if (item != null) progressItems.add(item);
      }
      onProgress?.call(ProfileSyncReport(progressItems, total: ordered.length));
    } catch (_) {
      // A detached UI listener must not interrupt queued work.
    }
  }

  notify();
  final items = await Future.wait([
    for (final profile in ordered)
      scheduler
          ._schedule(
            profile: profile,
            update: update,
            updateWithInsights: updateWithInsights,
            setUpdating: setUpdating,
            readCurrent: readCurrent,
            isCurrent: isCurrent,
            expectedRequest: expectedRequests?[profile.id],
          )
          .then((item) {
            completed[profile.id] = item;
            notify();
            return item;
          }),
  ]);
  // Future.wait preserves the request order independently of completion order.
  return ProfileSyncReport(items);
}

/// Compatibility for callers that only consume failures. New feedback uses the
/// structured receipts and never retains these legacy raw error objects.
Future<List<ProfileSyncFailure>> syncRemoteProfiles({
  required Iterable<Profile> profiles,
  required Future<void> Function(Profile profile) update,
  required void Function(String profileId, bool isUpdating) setUpdating,
  ProfileSyncQueue? queue,
}) async {
  final sources = <String, Profile>{};
  for (final profile in profiles) {
    sources.putIfAbsent(profile.id, () => profile);
  }
  final errors = <String, Object>{};
  final report = await syncProfileBatch(
    profiles: sources.values,
    queue: queue,
    update: (profile) async {
      try {
        await update(profile);
      } catch (error) {
        errors[profile.id] = error;
        rethrow;
      }
    },
    setUpdating: setUpdating,
  );
  return [
    for (final item in report.items)
      if (item.status == ProfileSyncStatus.failed)
        (
          profile: sources[item.id]!,
          error:
              errors[item.id] ??
              ProfileSyncException(item.issue ?? ProfileSyncIssue.unknown),
        ),
  ];
}
