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

String dnsQueriesTitle(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'zh'
    ? 'DNS 查询'
    : 'DNS lookup';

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

  String tr(String zh, String en) =>
      Localizations.localeOf(context).languageCode == 'zh' ? zh : en;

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
        context.showNotifier(tr('无法复制，请重试', 'Could not copy. Try again.'));
      }
    }
  }

  String _failureText(DnsQueryFailure failure) => switch (failure) {
    DnsQueryFailure.invalidServer => tr(
      '请输入 DNS 地址，支持 UDP、TCP、DoH、DoT 和 DoQ；请勿包含账号、查询参数或配置片段。',
      'Enter a UDP, TCP, DoH, DoT or DoQ resolver, without credentials, query parameters or configuration fragments.',
    ),
    DnsQueryFailure.invalidName => tr(
      '请输入有效域名，可使用中文域名或 Punycode。',
      'Enter a valid domain name, including IDN or Punycode.',
    ),
    DnsQueryFailure.unsupportedType => tr(
      '当前内核不支持此记录类型。',
      'This core does not support this record type.',
    ),
    DnsQueryFailure.coreNotReady => tr(
      '当前没有可查询的内核服务。可以直接使用系统查询 IPv4 / IPv6 地址，或启动服务后查询内核结果。',
      'The core is unavailable. Look up IPv4 / IPv6 addresses with the system resolver, or start the service for core results.',
    ),
    DnsQueryFailure.systemLookup => tr(
      '系统未能解析此地址。可检查网络，尝试另一种地址类型，或启动服务后比较内核与自定义 DNS。',
      'The system could not resolve this address. Check the network, try another address type, or start the service to compare DNS resolvers.',
    ),
    DnsQueryFailure.controllerUnavailable => tr(
      '当前本地控制器不可用，或尚无已生效的地址与鉴权信息。',
      'The local controller is unavailable or its active endpoint and credentials are not ready.',
    ),
    DnsQueryFailure.dnsDisabled => tr(
      '当前内核配置未启用 DNS。',
      'DNS is disabled in the current core configuration.',
    ),
    DnsQueryFailure.unauthorized => tr(
      '控制器鉴权失败（401）。请检查当前控制器密钥。',
      'Controller authentication failed (401). Check the active controller secret.',
    ),
    DnsQueryFailure.forbidden => tr(
      '控制器拒绝访问（403）。',
      'Controller access was denied (403).',
    ),
    DnsQueryFailure.timeout => tr(
      '查询超时，可重试或检查当前 DNS 配置。',
      'The lookup timed out. Retry or check the current DNS configuration.',
    ),
    DnsQueryFailure.cancelled => tr('查询已取消。', 'Lookup cancelled.'),
    DnsQueryFailure.unsupported => tr(
      '当前内核未提供 DNS 查询接口。',
      'This core does not provide the DNS query API.',
    ),
    DnsQueryFailure.network => tr(
      '无法连接当前控制器。请确认内核仍在运行。',
      'Could not reach the controller. Check that the core is still running.',
    ),
    DnsQueryFailure.invalidResponse => tr(
      '控制器返回的 DNS 数据无法识别。',
      'The controller returned an invalid DNS response.',
    ),
    DnsQueryFailure.serverError => tr(
      '内核未能完成查询，请检查当前 DNS 配置后重试。',
      'The core could not complete the lookup. Check the DNS configuration and retry.',
    ),
  };

  String _sourceLabel(DnsQuerySource source) => switch (source) {
    DnsQuerySource.core => tr('内核', 'Core'),
    DnsQuerySource.system => tr('系统', 'System'),
    DnsQuerySource.custom => tr('自定义', 'Custom'),
  };

  String get _sourceHint => switch (_source) {
    DnsQuerySource.core => tr(
      '使用当前内核 DNS 缓存与策略；Fake-IP 回答请查看查询记录。',
      'Uses the core DNS cache and policies. See History for Fake-IP replies.',
    ),
    DnsQuerySource.system => tr(
      'IPv4 / IPv6 使用系统解析，无需启动服务；其他类型需要内核。结果可能受系统 DNS、Hosts 或 VPN 影响。',
      'IPv4 / IPv6 use system resolution without starting the service. Other types require the core. System DNS, hosts or VPN may affect results.',
    ),
    DnsQuerySource.custom => tr(
      '仅本次查询使用指定服务器，不更改配置。需要内核服务运行。',
      'Uses this resolver for one lookup without changing the profile. Requires the core service.',
    ),
  };

  String _statusText(DnsQueryResult result) => switch (result.rcode) {
    0 when result.answers.isEmpty => tr(
      'DNS 已响应，但没有此类型的记录。可尝试 IPv4、IPv6 或其他记录类型。',
      'DNS responded with no records of this type. Try IPv4, IPv6 or another record type.',
    ),
    0 || null when result.answers.isNotEmpty => tr(
      '找到 ${result.answers.length} 条解析结果',
      '${result.answers.length} records found',
    ),
    2 => tr(
      'DNS 服务器解析失败（SERVFAIL）。可换一个服务器对比查询。',
      'The DNS server failed to resolve the name (SERVFAIL). Compare with another resolver.',
    ),
    3 => tr('NXDOMAIN · 域名不存在。', 'NXDOMAIN · The domain does not exist.'),
    5 => tr(
      'REFUSED · DNS 服务器拒绝查询。',
      'REFUSED · The DNS server refused the query.',
    ),
    _ => result.status,
  };

  String _typeLabel(int? type) => switch (type) {
    1 => tr('IPv4 地址', 'IPv4 address'),
    28 => tr('IPv6 地址', 'IPv6 address'),
    5 => tr('别名目标', 'Alias target'),
    15 => tr('邮件服务器', 'Mail server'),
    16 => tr('文本记录', 'Text record'),
    2 => tr('域名服务器', 'Name server'),
    65 => tr('HTTPS 服务', 'HTTPS service'),
    33 => tr('服务位置', 'Service location'),
    6 => tr('区域信息', 'Zone information'),
    41 => tr('EDNS 协议选项', 'EDNS options'),
    _ => dnsRecordTypeLabel(type),
  };

  String _ttlLabel(int? ttl) {
    if (ttl == null) return tr('缓存时间未提供', 'Cache lifetime unavailable');
    if (ttl == 0) return tr('不缓存', 'Not cached');
    final value = ttl % 3600 == 0
        ? '${ttl ~/ 3600} ${tr('小时', 'h')}'
        : ttl % 60 == 0
        ? '${ttl ~/ 60} ${tr('分钟', 'min')}'
        : '$ttl ${tr('秒', 's')}';
    return tr('缓存 $value', 'Cache $value');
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
                labelText: tr('DNS 服务器', 'DNS server'),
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
              labelText: tr('域名', 'Domain'),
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
                    tr('记录类型', 'Record type'),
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
                    label: Text(tr('查询', 'Query')),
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
            Semantics(
              liveRegion: true,
              child: Text(tr('正在查询…', 'Looking up…')),
            ),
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
              record.data ?? tr('未提供', 'Not provided'),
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
                  label: Text(tr('IP 信息', 'IP information')),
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
          title: Text(tr('协议详情', 'Protocol details')),
          subtitle: Text(
            tr(
              '响应码、权威记录与 EDNS 选项',
              'Response code, authority and EDNS options',
            ),
          ),
          trailing: Icon(_showProtocol ? Icons.expand_less : Icons.expand_more),
          onTap: () => setState(() => _showProtocol = !_showProtocol),
        ),
        if (_showProtocol) ...[
          Text(
            'RCODE: ${result.rcode == null ? tr('系统未提供', 'Not available from OS') : result.status}',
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
          return 'PADDING: ${tr('填充 ${hex.length ~/ 2} 字节', '${hex.length ~/ 2} padding bytes')}';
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
            Text(
              tr(
                '预览已截短，可复制完整结果。',
                'Preview shortened. Copy the full results to inspect.',
              ),
            ),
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
                      label: Text(tr('主动查询', 'Lookup')),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.history_rounded),
                      label: Text(tr('查询记录', 'History')),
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
                                                  ? tr('已取消', 'Cancelled')
                                                  : tr('查询失败', 'Lookup failed'),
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
                                                  tr(
                                                    '用系统查询地址',
                                                    'Use system address lookup',
                                                  ),
                                                ),
                                              ),
                                            TextButton.icon(
                                              onPressed: _query,
                                              icon: const Icon(Icons.refresh),
                                              label: Text(
                                                appLocalizations.retry,
                                              ),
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
                                                  ? tr(
                                                      '无此类记录',
                                                      'No records of this type',
                                                    )
                                                  : result.successful
                                                  ? tr(
                                                      '查询完成',
                                                      'Lookup complete',
                                                    )
                                                  : tr(
                                                      'DNS 返回异常',
                                                      'DNS response error',
                                                    ),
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
                                                tr(
                                                  '响应带有 TC 标志，答案可能不完整。',
                                                  'The response has the TC flag; answers may be incomplete.',
                                                ),
                                              ),
                                            TextButton.icon(
                                              onPressed: () =>
                                                  _copy(result.copyText),
                                              icon: const Icon(
                                                Icons.copy_all_outlined,
                                              ),
                                              label: Text(
                                                tr(
                                                  '复制全部结果',
                                                  'Copy all results',
                                                ),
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
                              (tr('解析结果', 'Resolved records'), result.answers),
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
