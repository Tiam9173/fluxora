import 'package:dio/dio.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/dns_query.dart';
import 'package:fluxora/services/dns_query_service.dart';
import 'package:fluxora/widgets/fluxora/fluxora_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dns_events.dart';

String dnsQueriesTitle(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'zh'
    ? 'DNS 查询'
    : 'DNS lookup';

/// Body for an AdaptiveSheetScaffold. Prefilling never sends a DNS question.
class DnsQueriesView extends StatefulWidget {
  const DnsQueriesView({super.key, this.initialName, this.service});

  final String? initialName;
  final DnsQueryService? service;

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

  String tr(String zh, String en) =>
      Localizations.localeOf(context).languageCode == 'zh' ? zh : en;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _service = widget.service ?? DnsQueryService();
  }

  @override
  void didUpdateWidget(covariant DnsQueriesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialName != widget.initialName ||
        oldWidget.service != widget.service) {
      _invalidate();
      _nameController.text = widget.initialName ?? '';
      _service = widget.service ?? DnsQueryService();
    }
  }

  void _invalidate() {
    _generation++;
    _token?.cancel();
    _token = null;
    _busy = false;
    _result = null;
    _failure = null;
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
    } on DnsQueryException catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() => _failure = error);
    } catch (_) {
      if (!mounted || generation != _generation) return;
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
      '内核尚未就绪。请启动连接并等待配置加载后重试。',
      'The core is not ready. Start the connection and wait for its configuration to load.',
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
      '使用内核检测到的系统 DNS。系统路由或 VPN 仍可能影响请求。',
      'Uses system DNS detected by the core. System routing or VPN may still affect requests.',
    ),
    DnsQuerySource.custom => tr(
      '仅本次查询使用指定服务器，不更改配置。需要内核服务运行。',
      'Uses this resolver for one lookup without changing the profile. Requires the core service.',
    ),
  };

  String _statusText(DnsQueryResult result) => switch (result.rcode) {
    0 when result.answers.isEmpty => tr(
      'NOERROR · 查询成功，未返回此类型的答案。',
      'NOERROR · The lookup succeeded with no answers of this type.',
    ),
    0 => 'NOERROR · ${tr('答案', 'Answers')} ${result.answers.length}',
    2 => tr(
      'SERVFAIL · DNS 服务器未能完成解析。',
      'SERVFAIL · The DNS server could not resolve the query.',
    ),
    3 => tr('NXDOMAIN · 域名不存在。', 'NXDOMAIN · The domain does not exist.'),
    5 => tr(
      'REFUSED · DNS 服务器拒绝查询。',
      'REFUSED · The DNS server refused the query.',
    ),
    _ => result.status,
  };

  Widget _form() => FluxoraCard(
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FluxoraSpacing.md,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final source in DnsQuerySource.values)
                ChoiceChip(
                  key: ValueKey('dns-source-${source.name}'),
                  label: Text(_sourceLabel(source)),
                  selected: _source == source,
                  onSelected: (_) => setState(() {
                    _invalidate();
                    _source = source;
                  }),
                ),
            ],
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
              final type = DropdownButtonFormField<DnsRecordType>(
                key: const ValueKey('dns-type'),
                initialValue: _type,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: tr('记录类型', 'Record type'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final type in DnsRecordType.values)
                    DropdownMenuItem(value: type, child: Text(type.label)),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _invalidate();
                    _type = value;
                  });
                },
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
                children: [
                  Expanded(child: type),
                  const SizedBox(width: FluxoraSpacing.md),
                  Flexible(child: actions),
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

  Widget _record(DnsResourceRecord record) => Padding(
    padding: const EdgeInsets.only(bottom: FluxoraSpacing.sm),
    child: FluxoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FluxoraSpacing.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SelectableText(
                  record.name ?? appLocalizations.unknown,
                  style: context.textTheme.bodyMedium,
                ),
              ),
              IconButton(
                tooltip: appLocalizations.copy,
                onPressed: () => _copy(record.copyText),
                icon: const Icon(Icons.copy_outlined),
              ),
            ],
          ),
          Wrap(
            spacing: FluxoraSpacing.md,
            runSpacing: FluxoraSpacing.xs,
            children: [
              Text(
                dnsRecordTypeLabel(record.type),
                style: context.textTheme.labelLarge,
              ),
              Text(
                'TTL ${record.ttl == null ? "—" : "${record.ttl} s"}',
                style: context.textTheme.bodySmall,
              ),
            ],
          ),
          SelectableText(
            record.data ?? tr('未提供', 'Not provided'),
            style: context.textTheme.bodyMedium?.copyWith(
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    ),
  );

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
                                              result.rcode == 0
                                                  ? tr(
                                                      '查询完成',
                                                      'Lookup complete',
                                                    )
                                                  : tr(
                                                      'DNS 返回异常',
                                                      'DNS response error',
                                                    ),
                                              result.rcode == 0
                                                  ? Icons.check_circle_outline
                                                  : Icons.warning_amber_rounded,
                                              result.rcode == 0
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
                              ('Answer', result.answers),
                              ('Authority', result.authority),
                              ('Additional', result.additional),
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
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusHeading(String text, IconData icon, Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: FluxoraSpacing.sm,
    children: [
      Icon(icon, color: color, size: 20),
      Expanded(
        child: Text(
          text,
          style: context.textTheme.titleSmall?.copyWith(color: color),
        ),
      ),
    ],
  );
}
