// ignore_for_file: invalid_annotation_target
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluxora/clash/core.dart';
import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:synchronized/synchronized.dart';

import 'clash_config.dart';

part 'generated/profile.freezed.dart';
part 'generated/profile.g.dart';

typedef SelectedMap = Map<String, String>;

@freezed
abstract class SubscriptionInfo with _$SubscriptionInfo {
  const factory SubscriptionInfo({
    @Default(0) int upload,
    @Default(0) int download,
    @Default(0) int total,
    @Default(0) int expire,
  }) = _SubscriptionInfo;

  factory SubscriptionInfo.fromJson(Map<String, Object?> json) =>
      _$SubscriptionInfoFromJson(json);

  factory SubscriptionInfo.formHString(String? info) {
    if (info == null) return const SubscriptionInfo();
    final list = info.split(';');
    Map<String, int?> map = {};
    for (final i in list) {
      final keyValue = i.trim().split('=');
      if (keyValue.length != 2) continue;
      final key = keyValue[0].trim();
      final raw = keyValue[1].trim();
      final numeric = num.tryParse(raw);
      if (numeric == null ||
          !numeric.isFinite ||
          numeric < 0 ||
          numeric > 0x7fffffffffffffff ||
          (key == 'expire' && numeric > 8640000000000)) {
        continue;
      }
      map[key] = numeric.toInt();
    }
    return SubscriptionInfo(
      upload: map['upload'] ?? 0,
      download: map['download'] ?? 0,
      total: map['total'] ?? 0,
      expire: map['expire'] ?? 0,
    );
  }

  static SubscriptionInfo? fromHeaderOrPrevious(
    String? info, {
    SubscriptionInfo? previous,
  }) {
    if (info?.trim().isNotEmpty != true) return previous;
    return SubscriptionInfo.formHString(info);
  }
}

extension SubscriptionInfoExtension on SubscriptionInfo {
  String? get expireDesc {
    if (expire > 0) {
      final expireDate = DateTime.fromMillisecondsSinceEpoch(
        expire * 1000,
      ).show;
      final isExpired = expire * 1000 < DateTime.now().millisecondsSinceEpoch;
      return isExpired
          ? '${appLocalizations.expired} · $expireDate'
          : expireDate;
    }
    return total > 0 ? appLocalizations.infiniteTime : null;
  }
}

enum ProfilePortalSource { unset, subscription, manual }

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    String? label,
    String? currentGroupName,
    @Default('') String url,
    @Default('') String portalUrl,
    @Default('') String portalLabel,
    @Default(ProfilePortalSource.unset) ProfilePortalSource portalSource,
    DateTime? lastUpdateDate,
    required Duration autoUpdateDuration,
    SubscriptionInfo? subscriptionInfo,
    @Default(true) bool autoUpdate,
    @Default({}) SelectedMap selectedMap,
    @Default({}) Set<String> unfoldSet,
    @Default(OverrideData()) OverrideData overrideData,
    @JsonKey(includeToJson: false, includeFromJson: false)
    @Default(false)
    bool isUpdating,
    @Default(true) bool useScriptOverride,
    String? scriptId,
    String? ageSecretKey,
    @Default(false) bool skipCertVerify,
    String? userAgent,
    @JsonKey(name: 'group-switches')
    @Default({})
    Map<String, bool> groupSwitches,

    /// 是否参与多订阅聚合。
    ///
    /// 打开后这个订阅会作为一个 `proxy-providers` 条目注入运行配置，节点出现在
    /// 「聚合节点」组里。聚合由内核完成，我们只负责把 provider 写进 YAML。
    @Default(false) bool joinAggregate,

    /// 聚合时的节点名前缀，留空则用 label。
    @Default('') String aggregateAlias,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) =>
      _$ProfileFromJson(json);

  factory Profile.normal({
    String? label,
    String url = '',
    String? ageSecretKey,
  }) {
    return Profile(
      label: label,
      url: url,
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      autoUpdateDuration: defaultUpdateDuration,
      ageSecretKey: ageSecretKey,
    );
  }
}

@freezed
abstract class OverrideData with _$OverrideData {
  const factory OverrideData({
    @Default(false) bool enable,
    @Default(OverrideRule()) OverrideRule rule,
  }) = _OverrideData;

  factory OverrideData.fromJson(Map<String, Object?> json) =>
      _$OverrideDataFromJson(json);
}

extension OverrideDataExt on OverrideData {
  List<String> get runningRule {
    if (!enable) {
      return [];
    }
    return rule.rules.map((item) => item.value).toList();
  }
}

@freezed
abstract class OverrideRule with _$OverrideRule {
  const factory OverrideRule({
    @Default(OverrideRuleType.override) OverrideRuleType type,
    @Default([]) List<Rule> overrideRules,
    @Default([]) List<Rule> addedRules,
  }) = _OverrideRule;

  factory OverrideRule.fromJson(Map<String, Object?> json) =>
      _$OverrideRuleFromJson(json);
}

extension OverrideRuleExt on OverrideRule {
  /// Keep the edited rule's priority; additional entries follow it in order.
  OverrideRule upsertRules(List<Rule> replacements) {
    if (replacements.isEmpty) return this;
    return updateRules((rules) {
      final index = rules.indexWhere(
        (rule) => rule.id == replacements.first.id,
      );
      if (index < 0) return [...replacements, ...rules];
      return [...rules.take(index), ...replacements, ...rules.skip(index + 1)];
    });
  }

  List<Rule> get rules => switch (type == OverrideRuleType.override) {
    true => overrideRules,
    false => addedRules,
  };

  OverrideRule updateRules(List<Rule> Function(List<Rule> rules) builder) {
    if (type == OverrideRuleType.added) {
      return copyWith(addedRules: builder(addedRules));
    }
    return copyWith(overrideRules: builder(overrideRules));
  }
}

extension ProfilesExt on List<Profile> {
  Profile? getProfile(String? profileId) {
    final index = indexWhere((profile) => profile.id == profileId);
    return index == -1 ? null : this[index];
  }
}

extension ProfileExtension on Profile {
  // Refreshes and edits share the final version check and file replacement.
  // Network downloads and Core validation do not hold the publication lock.
  static final _publishLocks = <String, Lock>{};

  static Future<T> withPublicationLock<T>(
    String id,
    Future<T> Function() action,
  ) async {
    final lock = _publishLocks.putIfAbsent(id, Lock.new);
    try {
      return await lock.synchronized(action);
    } finally {
      if (!lock.locked && identical(_publishLocks[id], lock)) {
        _publishLocks.remove(id);
      }
    }
  }

  ProfileType get type =>
      url.isEmpty == true ? ProfileType.file : ProfileType.url;

  bool get realAutoUpdate => url.isEmpty == true ? false : autoUpdate;

  /// Applies an optional `profile-web-page-url` response header.
  ///
  /// A manual value (including an explicitly cleared one) always wins; an
  /// invalid header never erases an existing subscription link.
  Profile withSubscriptionPortalHeader(String? header) {
    final normalized = header?.trim() ?? '';
    final adopt =
        portalSource != ProfilePortalSource.manual && normalized.isSafeWebUrl;
    if (!adopt) return this;
    return copyWith(
      portalUrl: normalized,
      portalSource: ProfilePortalSource.subscription,
    );
  }

  Future<bool> check() async {
    final profilePath = await appPath.getProfilePath(id);
    return await File(profilePath).exists();
  }

  Future<File> getFile() async {
    final path = await appPath.getProfilePath(id);
    final file = File(path);
    final isExists = await file.exists();
    if (!isExists) {
      await file.create(recursive: true);
    }
    return file;
  }

  Future<int> get profileLastModified async {
    final file = File(await appPath.getProfilePath(id));
    if (!await file.exists()) return 0;
    return (await file.stat()).modified.microsecondsSinceEpoch;
  }

  Future<Profile> update({
    bool validate = true,
    Future<void> Function()? beforeWrite,
    FutureOr<void> Function()? beforeReplace,
    Future<void> Function(File file, String content)? captureBeforePublish,
  }) async {
    final response = await request.getFileResponseForUrl(
      url,
      skipCertVerify: skipCertVerify,
      userAgent: userAgent,
    );
    final disposition = response.headers['content-disposition']?.firstOrNull;
    final userinfo = response.headers['subscription-userinfo']?.firstOrNull;
    final portalHeader = response.headers['profile-web-page-url']?.firstOrNull
        ?.trim();
    return await withSubscriptionPortalHeader(portalHeader)
        .copyWith(
          label: label ?? utils.getFileNameForDisposition(disposition) ?? id,
          subscriptionInfo: SubscriptionInfo.fromHeaderOrPrevious(
            userinfo,
            previous: subscriptionInfo,
          ),
        )
        .saveFile(
          response.data,
          validate: validate,
          beforeWrite: beforeWrite,
          beforeReplace: beforeReplace,
          captureBeforePublish: captureBeforePublish,
        );
  }

  Future<Profile> saveFile(
    Uint8List bytes, {
    bool validate = true,
    Future<void> Function()? beforeWrite,
    FutureOr<void> Function()? beforeReplace,
    Future<void> Function(File file, String content)? captureBeforePublish,
  }) async {
    return _saveContent(
      utf8.decode(bytes),
      validate: validate,
      logLabel: 'Subscription',
      beforeWrite: beforeWrite,
      beforeReplace: beforeReplace,
      captureBeforePublish: captureBeforePublish,
    );
  }

  Future<Profile> saveFileWithString(
    String value, {
    bool validate = true,
    Future<void> Function()? beforeWrite,
    FutureOr<void> Function()? beforeReplace,
  }) => _saveContent(
    value,
    validate: validate,
    logLabel: 'Profile',
    beforeWrite: beforeWrite,
    beforeReplace: beforeReplace,
  );

  Future<Profile> _saveContent(
    String rawContent, {
    required bool validate,
    required String logLabel,
    Future<void> Function()? beforeWrite,
    FutureOr<void> Function()? beforeReplace,
    Future<void> Function(File file, String content)? captureBeforePublish,
  }) async {
    var content = rawContent;
    final key = ageSecretKey;
    if (key != null && key.isNotEmpty) {
      try {
        final decrypted = await clashCore.decryptAgeConfig(content, key);
        if (decrypted.isNotEmpty) {
          content = decrypted;
        }
      } catch (_) {}
    }
    content = utils.patchYamlConfig(content);
    final normalized = await normalizeDuplicateProxyNames(
      content,
      requireConfig: !validate,
    );
    content = normalized.content;
    if (normalized.renamedCount > 0) {
      commonPrint.log(
        '[$logLabel] assigned unique names to '
        '${normalized.renamedCount} duplicate proxy nodes',
      );
    }
    if (validate) {
      final message = await clashCore.validateConfig(
        content,
        ageSecretKey: ageSecretKey,
      );
      if (message.isNotEmpty) {
        final patched = await repairDefaultProxyYaml(
          utils.patchValidateConfig(content),
        );
        if (patched != content) {
          final patchedMessage = await clashCore.validateConfig(
            patched,
            ageSecretKey: ageSecretKey,
          );
          if (patchedMessage.isEmpty) {
            content = patched;
          } else {
            throw message;
          }
        } else {
          throw message;
        }
      }
    }
    final file = File(await appPath.getProfilePath(id));
    // Insights are observational; capture before the replacement lock so the
    // comparison cannot extend its critical section.
    try {
      await captureBeforePublish?.call(file, content);
    } catch (_) {}
    return withPublicationLock(id, () async {
      if (beforeWrite != null) await beforeWrite();
      await writeTextAtomically(file, content, beforeReplace: beforeReplace);
      return copyWith(lastUpdateDate: DateTime.now());
    });
  }
}
