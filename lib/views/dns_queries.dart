import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:fluxora/widgets/chip.dart';
import 'package:fluxora/widgets/ip_detail_dialog.dart';
import 'package:fluxora/widgets/tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dns_events.dart';

String dnsQueriesTitle(BuildContext context) => context.l10n.uiDNSLookup;

/// Body for an AdaptiveSheetScaffold. Prefilling never sends a DNS question.
class DnsQueriesView extends StatefulWidget {
  const DnsQueriesView({
    super.key,
    this.initialName,
    this.service,
    this.onResult,
    this.onFailure,
  });

  final String? initialName;
  final DnsQueryService? service;
  final ValueChanged<DnsQueryResult>? onResult;
  final VoidCallback? onFailure;

  @override
  State<DnsQueriesView> createState() => _DnsQueriesViewState();
}

class _DnsQueriesViewState extends State<DnsQueriesView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _serverController = TextEditingController(text: '1.1.1.1');
  late DnsQueryService _service;
  DnsRecordType _type = DnsRecordType.a;
  DnsQuerySource _source = DnsQuerySource.core;
  DnsQueryResult? _result;
  DnsQueryException? _failure;
  CancelToken? _token;
  var _generation = 0;
  var _busy = false;
  var _showHistory = false;
  var _showProtocol = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _service = widget.service ?? DnsQueryService();
    _source = _service.preferredSource;
  }

  @override
  void didUpdateWidget(covariant DnsQueriesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialName != widget.initialName ||
        oldWidget.service != widget.service) {
      _invalidate();
      _nameController.text = widget.initialName ?? '';
      _service = widget.service ?? DnsQueryService();
      _source = _service.preferredSource;
    }
  }

  void _invalidate() {
    _generation++;
    _token?.cancel();
    _token = null;
    _busy = false;
    _result = null;
    _failure = null;
    _showProtocol = false;
  }

  @override
  void dispose() {
    _invalidate();
    _nameController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  Future<void> _query() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final generation = ++_generation;
    final token = _token = CancelToken();
    final name = _nameController.text;
    final type = _type;
    setState(() {
      _busy = true;
      _result = null;
      _failure = null;
      _showProtocol = false;
    });
    try {
      final result = await _service.query(
        name,
        type: type,
        source: _source,
        server: _source == DnsQuerySource.custom
            ? _serverController.text
            : null,
        cancelToken: token,
      );
      if (!mounted || generation != _generation) return;
      setState(() => _result = result);
      widget.onResult?.call(result);
    } on DnsQueryException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() => _failure = error);
      widget.onFailure?.call();
    } catch (_) {
      if (!mounted || generation != _generation) return;
      widget.onFailure?.call();
      setState(
        () => _failure = const DnsQueryException(DnsQueryFailure.network),
      );
    } finally {
      if (mounted && generation == _generation) {
        setState(() {
          _busy = false;
          _token = null;
        });
      }
    }
  }

  void _cancel() => setState(() {
    _invalidate();
    _failure = const DnsQueryException(DnsQueryFailure.cancelled);
  });

  Future<void> _copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) context.showNotifier(appLocalizations.copySuccess);
    } catch (_) {
      if (mounted) {
        context.showNotifier(context.l10n.uiCouldNotCopyTryAgain);
      }
    }
  }

  String _failureText(DnsQueryFailure failure) => switch (failure) {
    DnsQueryFailure.invalidServer => context.l10n.uiEnterAUDPTCPDoHDoTOrDoQ,
    DnsQueryFailure.invalidName =>
      context.l10n.uiEnterAValidDomainNameIncludingIDNOr,
    DnsQueryFailure.unsupportedType =>
      context.l10n.uiThisCoreDoesNotSupportThisRecordType,
    DnsQueryFailure.coreNotReady =>
      context.l10n.uiTheCoreIsUnavailableLookUpIPv4IPv6,
    DnsQueryFailure.systemLookup =>
      context.l10n.uiTheSystemCouldNotResolveThisAddressCheck,
    DnsQueryFailure.controllerUnavailable =>
      context.l10n.uiTheLocalControllerIsUnavailableOrItsActive,
    DnsQueryFailure.dnsDisabled =>
      context.l10n.uiDNSIsDisabledInTheCurrentCoreConfiguration,
    DnsQueryFailure.unauthorized =>
      context
          .l10n
          .uiControllerAuthenticationFailedCheckTheActiveControllerSecret,
    DnsQueryFailure.forbidden => context.l10n.uiControllerAccessWasDenied,
    DnsQueryFailure.timeout => context.l10n.uiTheLookupTimedOutRetryOrCheckThe,
    DnsQueryFailure.cancelled => context.l10n.uiLookupCancelled,
    DnsQueryFailure.unsupported =>
      context.l10n.uiThisCoreDoesNotProvideTheDNSQuery,
    DnsQueryFailure.network =>
      context.l10n.uiCouldNotReachTheControllerCheckThatThe,
    DnsQueryFailure.invalidResponse =>
      context.l10n.uiTheControllerReturnedAnInvalidDNSResponse,
    DnsQueryFailure.serverError =>
      context.l10n.uiTheCoreCouldNotCompleteTheLookupCheck,
  };

  String _sourceLabel(DnsQuerySource source) => switch (source) {
    DnsQuerySource.core => context.l10n.core,
    DnsQuerySource.system => context.l10n.system,
    DnsQuerySource.custom => context.l10n.custom,
  };

  String get _sourceHint => switch (_source) {
    DnsQuerySource.core => context.l10n.uiUsesTheCoreDNSCacheAndPoliciesSee,
    DnsQuerySource.system =>
      context.l10n.uiIPv4IPv6UseSystemResolutionWithoutStartingThe,
    DnsQuerySource.custom =>
      context.l10n.uiUsesThisResolverForOneLookupWithoutChanging,
  };

  String _statusText(DnsQueryResult result) => switch (result.rcode) {
    0 when result.answers.isEmpty =>
      context.l10n.uiDNSRespondedWithNoRecordsOfThisType,
    0 || null when result.answers.isNotEmpty => context.l10n.uiRecordsFound(
      result.answers.length,
    ),
    2 => context.l10n.uiTheDNSServerFailedToResolveTheName,
    3 => context.l10n.uiNXDOMAINTheDomainDoesNotExist,
    5 => context.l10n.uiREFUSEDTheDNSServerRefusedTheQuery,
    _ => result.status,
  };

  String _typeLabel(int? type) => switch (type) {
    1 => context.l10n.uiIPv4Address,
    28 => context.l10n.uiIPv6Address,
    5 => context.l10n.uiAliasTarget,
    15 => context.l10n.uiMailServer,
    16 => context.l10n.uiTextRecord,
    2 => context.l10n.nameserver,
    65 => context.l10n.uiHTTPSService,
    33 => context.l10n.uiServiceLocation,
    6 => context.l10n.uiZoneInformation,
    41 => context.l10n.uiEDNSOptions,
    _ => dnsRecordTypeLabel(type),
  };

  String _ttlLabel(int? ttl) {
    if (ttl == null) return context.l10n.uiCacheLifetimeUnavailable;
    if (ttl == 0) return context.l10n.uiNotCached;
    final value = ttl % 3600 == 0
        ? '${ttl ~/ 3600} ${context.l10n.uiH}'
        : ttl % 60 == 0
        ? '${ttl ~/ 60} ${context.l10n.min}'
        : '$ttl ${context.l10n.seconds}';
    return context.l10n.uiCache2(value);
  }

  void _useSystem() {
    setState(() {
      _invalidate();
      _source = DnsQuerySource.system;
    });
    _query();
  }

  Widget _form() => FluxoraCard(
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FluxoraSpacing.md,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              void select(DnsQuerySource? source) {
                if (source == null || source == _source) return;
                setState(() {
                  _invalidate();
                  _source = source;
                });
              }

              // Let enlarged labels wrap rather than squeezing their targets.
              if (constraints.maxWidth < 320 &&
                  MediaQuery.textScalerOf(context).scale(13) > 19) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final source in DnsQuerySource.values)
                      CategoryFilterChip(
                        key: ValueKey('dns-source-${source.name}'),
                        label: _sourceLabel(source),
                        selected: _source == source,
                        onSelected: (_) => select(source),
                      ),
                  ],
                );
              }
              final scheme = context.colorScheme;
              return CommonTabBar<DnsQuerySource>(
                groupValue: _source,
                onValueChanged: select,
                cornerRadius: const Radius.circular(FluxoraRadius.full),
                thumbRadius: const Radius.circular(FluxoraRadius.full),
                padding: const EdgeInsets.all(4),
                backgroundColor: scheme.surfaceContainerHighest,
                thumbColor: scheme.secondaryContainer,
                children: {
                  for (final source in DnsQuerySource.values)
                    source: SizedBox(
                      key: ValueKey('dns-source-${source.name}'),
                      height: 44,
                      child: Center(
                        child: Text(
                          _sourceLabel(source),
                          maxLines: 1,
                          style: TextStyle(
                            color: source == _source
                                ? scheme.onSecondaryContainer
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                },
              );
            },
          ),
          if (_source == DnsQuerySource.custom)
            TextFormField(
              key: const ValueKey('dns-server'),
              controller: _serverController,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: context.l10n.uiDNSServer,
                hintText: '1.1.1.1 / https://dns.example/dns-query',
                border: const OutlineInputBorder(),
                errorMaxLines: 5,
              ),
              validator: (value) {
                try {
                  normalizeDnsQueryServer(value ?? '');
                  return null;
                } on FormatException {
                  return _failureText(DnsQueryFailure.invalidServer);
                }
              },
              onChanged: (_) => setState(_invalidate),
            ),
          TextFormField(
            key: const ValueKey('dns-name'),
            controller: _nameController,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: context.l10n.domainName,
              hintText: 'example.com',
              border: const OutlineInputBorder(),
              errorMaxLines: 5,
            ),
            validator: (value) => isDnsQueryName(value ?? '')
                ? null
                : _failureText(DnsQueryFailure.invalidName),
            onChanged: (_) => setState(_invalidate),
            onFieldSubmitted: (_) => _query(),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final type = Column(
                key: const ValueKey('dns-type'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.uiRecordType,
                    style: context.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final type in DnsRecordType.values)
                        CategoryFilterChip(
                          key: ValueKey('dns-type-${type.name}'),
                          label: type.label,
                          tooltip: '${type.label} · ${_typeLabel(type.code)}',
                          selected: _type == type,
                          onSelected: (_) => setState(() {
                            _invalidate();
                            _type = type;
                          }),
                        ),
                    ],
                  ),
                ],
              );
              final actions = Wrap(
                spacing: FluxoraSpacing.sm,
                runSpacing: FluxoraSpacing.sm,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('dns-query'),
                    onPressed: _busy ? null : _query,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.search),
                    label: Text(context.l10n.uiQuery),
                  ),
                  if (_busy)
                    OutlinedButton(
                      key: const ValueKey('dns-cancel'),
                      onPressed: _cancel,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(appLocalizations.cancel),
                    ),
                ],
              );
              if (constraints.maxWidth < 520 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.3) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: FluxoraSpacing.md,
                  children: [type, actions],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: type),
                  const SizedBox(width: FluxoraSpacing.md),
                  actions,
                ],
              );
            },
          ),
          if (_busy) ...[
            const LinearProgressIndicator(),
            Semantics(liveRegion: true, child: Text(context.l10n.uiLookingUp)),
          ],
        ],
      ),
    ),
  );

  Widget _record(DnsResourceRecord record) {
    final address = (record.type == 1 || record.type == 28)
        ? InternetAddress.tryParse(record.data ?? '')
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
      child: FluxoraCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FluxoraSpacing.sm,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _typeLabel(record.type),
                    style: context.textTheme.labelLarge,
                  ),
                ),
                IconButton(
                  tooltip: appLocalizations.copy,
                  onPressed: () => _copy(address?.address ?? record.copyText),
                  icon: const Icon(Icons.copy_outlined),
                ),
              ],
            ),
            SelectableText(
              record.data ?? context.l10n.uiNotProvided,
              style: address != null
                  ? context.textTheme.titleLarge
                  : context.textTheme.bodyMedium,
            ),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  record.name ?? appLocalizations.unknown,
                  style: context.textTheme.bodySmall,
                ),
                Text(_ttlLabel(record.ttl), style: context.textTheme.bodySmall),
              ],
            ),
            if (address != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => showIpDetailDialog(context, address.address),
                  icon: const Icon(Icons.public_rounded),
                  label: Text(context.l10n.uiIPInformation),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _protocol(DnsQueryResult result) => FluxoraCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.uiProtocolDetails),
          subtitle: Text(context.l10n.uiResponseCodeAuthorityAndEDNSOptions),
          trailing: Icon(_showProtocol ? Icons.expand_less : Icons.expand_more),
          onTap: () => setState(() => _showProtocol = !_showProtocol),
        ),
        if (_showProtocol) ...[
          Text(
            'RCODE: ${result.rcode == null ? context.l10n.uiNotAvailableFromOS : result.status}',
          ),
          for (final record in [...result.authority, ...result.additional])
            _protocolRecord(record),
        ],
      ],
    ),
  );

  Widget _protocolRecord(DnsResourceRecord record) {
    var data = record.data ?? '—';
    if (record.type == 41) {
      // Padding hides packet length; its bytes are not a resolved address.
      // Keep the original response available through Copy all results.
      data = data.replaceAllMapped(
        RegExp(r'^;?\s*PADDING: ([0-9A-Fa-f]+)$', multiLine: true),
        (match) {
          final hex = match[1]!;
          if (hex.length.isOdd) return match[0]!;
          return 'PADDING: ${context.l10n.uiPaddingBytes(hex.length ~/ 2)}';
        },
      );
    }
    final shortened = data.length > 2048;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_typeLabel(record.type)} · ${record.name ?? "—"}',
            style: context.textTheme.labelLarge,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: SingleChildScrollView(
              child: SelectableText(
                shortened ? '${data.substring(0, 2048)}…' : data,
                style: context.textTheme.bodySmall,
              ),
            ),
          ),
          if (shortened)
            Text(context.l10n.uiPreviewShortenedCopyTheFullResultsToInspect),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.search_rounded),
                      label: Text(context.l10n.uiLookup),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.history_rounded),
                      label: Text(context.l10n.uiHistory),
                    ),
                  ],
                  selected: {_showHistory},
                  onSelectionChanged: (selected) => setState(() {
                    _invalidate();
                    _showHistory = selected.single;
                  }),
                ),
              ),
              Expanded(
                child: _showHistory
                    ? DnsEventsView(service: _service)
                    : CustomScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.all(FluxoraSpacing.md),
                            sliver: SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: FluxoraSpacing.md,
                                children: [
                                  _form(),
                                  Text(
                                    _sourceHint,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color: context
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                  if (_failure != null)
                                    Semantics(
                                      liveRegion: true,
                                      child: FluxoraCard(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: FluxoraSpacing.sm,
                                          children: [
                                            _statusHeading(
                                              _failure!.failure ==
                                                      DnsQueryFailure.cancelled
                                                  ? context.l10n.uiCancelled
                                                  : context.l10n.ipRiskFailed,
                                              _failure!.failure ==
                                                      DnsQueryFailure.cancelled
                                                  ? Icons.info_outline
                                                  : Icons.error_outline,
                                              _failure!.failure ==
                                                      DnsQueryFailure.cancelled
                                                  ? context
                                                        .colorScheme
                                                        .onSurfaceVariant
                                                  : context.colorScheme.error,
                                            ),
                                            Text(
                                              _failureText(_failure!.failure),
                                              style:
                                                  context.textTheme.bodyMedium,
                                            ),
                                            if (_failure!.httpStatus != null &&
                                                ![401, 403].contains(
                                                  _failure!.httpStatus,
                                                ))
                                              Text(
                                                'HTTP ${_failure!.httpStatus}',
                                                style:
                                                    context.textTheme.bodySmall,
                                              ),
                                            if ((_type == DnsRecordType.a ||
                                                    _type ==
                                                        DnsRecordType.aaaa) &&
                                                _source !=
                                                    DnsQuerySource.system &&
                                                [
                                                  DnsQueryFailure.coreNotReady,
                                                  DnsQueryFailure
                                                      .controllerUnavailable,
                                                  DnsQueryFailure.dnsDisabled,
                                                ].contains(_failure!.failure))
                                              TextButton.icon(
                                                onPressed: _useSystem,
                                                icon: const Icon(
                                                  Icons.dns_outlined,
                                                ),
                                                label: Text(
                                                  context
                                                      .l10n
                                                      .uiUseSystemAddressLookup,
                                                ),
                                              ),
                                            TextButton.icon(
                                              onPressed: _query,
                                              icon: const Icon(Icons.refresh),
                                              label: Text(context.l10n.retry),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (result != null)
                                    Semantics(
                                      liveRegion: true,
                                      child: FluxoraCard(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: FluxoraSpacing.sm,
                                          children: [
                                            _statusHeading(
                                              result.successful &&
                                                      result.answers.isEmpty
                                                  ? context
                                                        .l10n
                                                        .uiNoRecordsOfThisType
                                                  : result.successful
                                                  ? context
                                                        .l10n
                                                        .uiLookupComplete
                                                  : context
                                                        .l10n
                                                        .uiDNSResponseError,
                                              result.successful &&
                                                      result.answers.isEmpty
                                                  ? Icons.info_outline_rounded
                                                  : result.successful
                                                  ? Icons.check_circle_outline
                                                  : Icons.warning_amber_rounded,
                                              result.successful &&
                                                      result.answers.isEmpty
                                                  ? context
                                                        .colorScheme
                                                        .onSurfaceVariant
                                                  : result.successful
                                                  ? context.colorScheme.primary
                                                  : FluxoraColorSet.of(
                                                      Theme.of(
                                                        context,
                                                      ).brightness,
                                                    ).warning,
                                            ),
                                            SelectableText(
                                              '${result.name} · ${result.type.label}',
                                              style:
                                                  context.textTheme.titleMedium,
                                            ),
                                            Text(
                                              _statusText(result),
                                              style:
                                                  context.textTheme.bodyMedium,
                                              key: const ValueKey(
                                                'dns-result-status',
                                              ),
                                            ),
                                            Wrap(
                                              spacing: 12,
                                              runSpacing: 4,
                                              children: [
                                                Text(
                                                  _sourceLabel(result.source),
                                                ),
                                                if (result.durationMs != null)
                                                  Text(
                                                    '${result.durationMs!.toStringAsFixed(1)} ms',
                                                  ),
                                              ],
                                            ),
                                            if (result.truncated)
                                              Text(
                                                context
                                                    .l10n
                                                    .uiTheResponseHasTheTCFlagAnswersMay,
                                              ),
                                            TextButton.icon(
                                              onPressed: () =>
                                                  _copy(result.copyText),
                                              icon: const Icon(
                                                Icons.copy_all_outlined,
                                              ),
                                              label: Text(
                                                context.l10n.uiCopyAllResults,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (result != null)
                            for (final section in [
                              (context.l10n.uiResolvedRecords, result.answers),
                            ])
                              if (section.$2.isNotEmpty) ...[
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    FluxoraSpacing.md,
                                    0,
                                    FluxoraSpacing.md,
                                    FluxoraSpacing.sm,
                                  ),
                                  sliver: SliverToBoxAdapter(
                                    child: Text(
                                      '${section.$1} · ${section.$2.length}',
                                      style: context.textTheme.titleSmall,
                                    ),
                                  ),
                                ),
                                SliverPadding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: FluxoraSpacing.md,
                                  ),
                                  sliver: SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) =>
                                          _record(section.$2[index]),
                                      childCount: section.$2.length,
                                    ),
                                  ),
                                ),
                              ],
                          if (result != null)
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              sliver: SliverToBoxAdapter(
                                child: _protocol(result),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusHeading(String text, IconData icon, Color color) =>
      StatusCapsule(label: text, icon: icon, color: color, maxLines: 2);
}
