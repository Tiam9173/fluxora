import 'dart:async';
import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/manager/chain_proxy_manager.dart';
import 'package:fluxora/manager/profile_chain_manager.dart';
import 'package:fluxora/manager/warp_manager.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/models/warp_config.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/views/proxies/chain_hop_picker.dart';
import 'package:fluxora/views/proxies/notification_switch_card.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

typedef _DraftValidation = ({
  Map<String, dynamic> source,
  ProfileChainConfig chain,
  WarpConfig warp,
  Map<String, String> selectedMap,
});
typedef _DraftValidationResult = ({bool invalidPath, String? error});

// Pure read-only work: this entry point is also used in an isolate for large
// subscriptions. It must not initialize managers, transports or persistence.
_DraftValidationResult _checkDraftTopology(_DraftValidation draft) {
  try {
    final preview = profileChainManager.previewChain(
      draft.source,
      draft.chain,
      warp: draft.warp,
      selectedMap: draft.selectedMap,
    );
    final review = preflightConfig(jsonEncode(preview));
    return (
      invalidPath:
          review.issueCodes.contains('reference_cycle') ||
          review.issueCodes.contains('self_reference'),
      error: null,
    );
  } catch (error) {
    return (invalidPath: false, error: redactDiagnosticText(error.formatError));
  }
}

class ProfileChainDialog extends StatefulWidget {
  final Profile profile;

  const ProfileChainDialog({super.key, required this.profile});

  static Future<void> show(BuildContext context, Profile profile) => showDialog(
    context: context,
    animationStyle: AnimationStyle(
      duration: FluxoraMotion.ofContext(context).base,
      reverseDuration: FluxoraMotion.ofContext(context).fast,
    ),
    builder: (_) => ProfileChainDialog(profile: profile),
  );

  @override
  State<ProfileChainDialog> createState() => _ProfileChainDialogState();
}

class _ProfileChainDialogState extends State<ProfileChainDialog> {
  late ProfileChainConfig _config;
  late ProfileChainConfig _saved;
  final _customPreCtrl = TextEditingController();
  final _customLandingCtrl = TextEditingController();
  final _scroll = ScrollController();
  Timer? _validationTimer;
  int _loadGeneration = 0;
  int _validationGeneration = 0;
  bool _validationBusy = false;
  _DraftValidation? _pendingValidation;
  List<Group> _candidateGroups = [];
  Map<String, Proxy> _candidates = {};
  Map<String, dynamic>? _source;
  bool _dynamicSource = false;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _validating = false;
  String? _loadError;
  String? _saveError;
  String? _validationError;

  bool get _dirty =>
      _config.enable != _saved.enable ||
      _config.preProxy != _saved.preProxy ||
      _config.landingProxy != _saved.landingProxy;
  bool get _canSave =>
      !_isSaving &&
      !_isLoading &&
      !_validating &&
      _loadError == null &&
      _validationError == null;
  String get _profileName => widget.profile.label ?? widget.profile.id;

  @override
  void initState() {
    super.initState();
    _resetDraft();
    _loadCandidates();
  }

  void _resetDraft() {
    _config = _saved = profileChainManager.getChain(widget.profile.id);
    _customPreCtrl.text = _config.preProxy ?? '';
    _customLandingCtrl.text = _config.landingProxy ?? '';
    _source = null;
    _candidates = {};
    _candidateGroups = [];
    _saveError = _validationError = null;
    _validationTimer?.cancel();
    _validationGeneration++;
    _pendingValidation = null;
    _validating = false;
  }

  @override
  void didUpdateWidget(covariant ProfileChainDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.id != widget.profile.id) {
      _resetDraft();
      _loadCandidates();
    } else if (oldWidget.profile.lastUpdateDate !=
        widget.profile.lastUpdateDate) {
      _loadCandidates();
    }
  }

  @override
  void dispose() {
    _validationTimer?.cancel();
    _scroll.dispose();
    _customPreCtrl.dispose();
    _customLandingCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCandidates() async {
    final generation = ++_loadGeneration;
    _validationGeneration++;
    _pendingValidation = null;
    final profile = widget.profile;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      await warpManager.init();
      final currentMap = await globalState.getProfileConfig(profile.id);
      if (!mounted || generation != _loadGeneration) return;
      final candidates = <String, Proxy>{};
      final warp = warpManager.config;
      if (warp.enable && warp.privateKey.isNotEmpty) {
        candidates[warp.proxyName] = Proxy(
          name: warp.proxyName,
          type: 'wireguard',
        );
      }
      for (final p
          in (currentMap['proxies'] as List? ?? const []).whereType<Map>()) {
        if (p['name'] case final String name) {
          candidates[name] = Proxy(
            name: name,
            type: p['type']?.toString() ?? '',
          );
        }
      }
      final definitions =
          (currentMap['proxy-groups'] as List?)?.whereType<Map>().toList() ??
          const <Map>[];
      for (final group in definitions) {
        if (group['name'] case final String name when name != 'GLOBAL') {
          candidates[name] = Proxy(
            name: name,
            type: GroupType.parseProfileType(
              group['type']?.toString() ?? '',
            ).name,
          );
        }
      }
      setState(() {
        _source = currentMap;
        _dynamicSource =
            (currentMap['proxy-providers'] as Map?)?.isNotEmpty == true ||
            (profile.useScriptOverride &&
                globalState.config.scriptProps.currentScript != null) ||
            globalState.config.aggregateForProfile(profile.id) != null;
        _candidates = candidates;
        _candidateGroups = [
          Group(
            name: 'GLOBAL',
            type: GroupType.Selector,
            all: candidates.values.toList(),
          ),
          for (final group in definitions)
            if (group['name'] is String && group['name'] != 'GLOBAL')
              Group(
                name: group['name'] as String,
                type: GroupType.parseProfileType(
                  group['type']?.toString() ?? '',
                ),
                all: [
                  for (final member in (group['proxies'] as List?) ?? const [])
                    ?candidates[member],
                ],
              ),
        ];
        _isLoading = false;
        _validateDraft();
      });
    } catch (error) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _loadError = redactDiagnosticText(error.toString());
        _isLoading = false;
      });
    }
  }

  bool _isWarp(String? name) =>
      name == ProfileChainConfig.warpEntry ||
      name == ProfileChainConfig.warpExit;
  bool _isKnownProxy(String? name) =>
      _candidates.containsKey(name) || _isWarp(name);
  bool _unresolved(String? name) =>
      name?.isNotEmpty == true && !_isKnownProxy(name);
  String _proxyLabel(String name) => switch (name) {
    ProfileChainConfig.warpEntry => appLocalizations.profileChainWarpEntry,
    ProfileChainConfig.warpExit => appLocalizations.profileChainWarpExit,
    _ => name,
  };

  void _validateDraft() {
    _validationGeneration++;
    _pendingValidation = null;
    _validating = false;
    _validationError = null;
    if (!_config.hasActiveChains || _source == null) return;
    if ([_config.preProxy, _config.landingProxy].any((n) => _isWarp(n)) &&
        warpManager.config.privateKey.trim().isEmpty) {
      _validationError = appLocalizations.profileChainWarpMissing;
      return;
    }
    if ([_config.preProxy, _config.landingProxy].any(_unresolved)) {
      // A local read cannot prove that a provider/script-generated node is gone.
      if (!_dynamicSource) {
        _validationError = appLocalizations.profileChainMissingNode;
      }
      return;
    }
    if (_dynamicSource) return;
    final warp = warpManager.config;
    // WARP's global node is injected before profile chains at runtime. A raw
    // subscription cannot validate that reference yet; keep the runtime check.
    if (warp.enable &&
        warp.privateKey.trim().isNotEmpty &&
        [_config.preProxy, _config.landingProxy].contains(warp.proxyName) &&
        !((_source!['proxies'] as List?) ?? const []).whereType<Map>().any(
          (node) => node['name'] == warp.proxyName,
        )) {
      return;
    }
    final draft = (
      source: _source!,
      chain: _config,
      warp: warpManager.config,
      selectedMap: widget.profile.selectedMap,
    );
    final count =
        ((_source!['proxies'] as List?)?.length ?? 0) +
        ((_source!['proxy-groups'] as List?)?.length ?? 0) +
        ((_source!['rules'] as List?)?.length ?? 0);
    final groupExit = _candidateGroups.any(
      (group) => group.name == _config.landingProxy,
    );
    if (count <= 128 && !groupExit) {
      _acceptValidation(_checkDraftTopology(draft));
    } else {
      _validating = true;
      _pendingValidation = draft;
      unawaited(_validateInBackground());
    }
  }

  void _acceptValidation(_DraftValidationResult result) {
    _validationError = result.invalidPath
        ? appLocalizations.profileChainInvalidPath
        : result.error;
    _validating = false;
  }

  Future<void> _validateInBackground() async {
    if (_validationBusy) return;
    _validationBusy = true;
    try {
      // Keep one worker and only the latest pending draft. Rapid edits cannot
      // queue an isolate per keystroke or publish a stale validation result.
      while (mounted && _pendingValidation != null) {
        final draft = _pendingValidation!;
        final generation = _validationGeneration;
        _pendingValidation = null;
        _DraftValidationResult result;
        try {
          result = await compute(
            _checkDraftTopology,
            draft,
            debugLabel: 'profile-chain-preview',
          );
        } catch (error) {
          result = (
            invalidPath: false,
            error: redactDiagnosticText(error.formatError),
          );
        }
        if (!mounted || generation != _validationGeneration) continue;
        setState(() => _acceptValidation(result));
      }
    } finally {
      _validationBusy = false;
    }
  }

  void _edit(ProfileChainConfig value, {bool typing = false}) {
    _validationTimer?.cancel();
    _validationGeneration++;
    _pendingValidation = null;
    setState(() {
      _config = value;
      _saveError = null;
      _validationError = null;
      _validating = typing;
      if (!typing) _validateDraft();
    });
    if (typing) {
      _validationTimer = Timer(const Duration(milliseconds: 200), () {
        if (!mounted) return;
        setState(() {
          _validating = false;
          _validateDraft();
        });
      });
    }
  }

  Future<void> _pick(bool entry) {
    final profileId = widget.profile.id;
    return showChainHopPicker(
      context: context,
      title: entry
          ? appLocalizations.preProxySectionTitle
          : appLocalizations.landingProxySectionTitle,
      sourceProfileId: profileId,
      candidateGroups: _candidateGroups,
      selectedName: entry ? _config.preProxy : _config.landingProxy,
      allowFollowMain: false,
      excludeNames: const {},
      specialOptions: [
        SwitchCardSpecialOption(
          label: entry
              ? appLocalizations.preProxyOptionNone
              : appLocalizations.landingProxyOptionNone,
          value: '',
          icon: Icons.block_rounded,
        ),
        SwitchCardSpecialOption(
          label: entry
              ? appLocalizations.profileChainWarpEntry
              : appLocalizations.profileChainWarpExit,
          value: entry
              ? ProfileChainConfig.warpEntry
              : ProfileChainConfig.warpExit,
          icon: Icons.shield_rounded,
          enabled: warpManager.config.privateKey.trim().isNotEmpty,
        ),
      ],
      onSelect: (name) {
        if (!mounted || _isSaving || widget.profile.id != profileId) return;
        (entry ? _customPreCtrl : _customLandingCtrl).text = name;
        _edit(
          entry
              ? _config.copyWith(preProxy: name, clearPreProxy: name.isEmpty)
              : _config.copyWith(
                  landingProxy: name,
                  clearLandingProxy: name.isEmpty,
                ),
        );
      },
    );
  }

  Future<void> _save() async {
    if (!_canSave) return;
    final profileId = widget.profile.id;
    final pre = _customPreCtrl.text.trim();
    final landing = _customLandingCtrl.text.trim();
    final toSave = _config.copyWith(
      preProxy: pre,
      landingProxy: landing,
      clearPreProxy: pre.isEmpty,
      clearLandingProxy: landing.isEmpty,
    );
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      await profileChainManager.updateChain(profileId, (_) => toSave);
      if (mounted && widget.profile.id == profileId) {
        Navigator.of(context).pop();
        context.showNotifier(appLocalizations.profileChainSaved);
      }
    } catch (error) {
      if (mounted && widget.profile.id == profileId) {
        setState(
          () => _saveError = redactDiagnosticText(
            profileChainManager.configError ?? error.formatError,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _help(bool entry) => showDialog(
    context: context,
    builder: (context) => GlassAlertDialog(
      title: Text(
        entry
            ? appLocalizations.profileChainPreRole
            : appLocalizations.profileChainLandingRole,
      ),
      content: Text(
        entry
            ? appLocalizations.preProxySectionDesc
            : appLocalizations.landingProxySectionDesc,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(appLocalizations.confirm),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scheme = context.colorScheme;
    final motion = FluxoraMotion.ofContext(context);
    final narrow = width < 700;
    return PopScope(
      canPop: !_isSaving,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: narrow ? 12 : 28,
          vertical: 16,
        ),
        insetAnimationDuration: motion.fast,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: FluxoraRadius.dialogAll,
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 800),
          child: GlassSurface(
            radius: FluxoraRadius.dialog,
            readable: true,
            child: Material(
              type: MaterialType.transparency,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final roomy =
                      constraints.maxWidth >= 600 &&
                      MediaQuery.textScalerOf(context).scale(14) < 23;
                  final short = constraints.maxHeight < 440;
                  final padding = roomy ? 24.0 : 16.0;
                  return FocusTraversalGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!short) _header(padding),
                        Flexible(
                          child: Scrollbar(
                            controller: _scroll,
                            child: SingleChildScrollView(
                              controller: _scroll,
                              key: const ValueKey('profile-chain-content'),
                              padding: EdgeInsets.fromLTRB(
                                padding,
                                0,
                                padding,
                                16,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (short) _header(0),
                                  if (_isLoading)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 36,
                                      ),
                                      child: Column(
                                        children: [
                                          const SizedBox.square(
                                            dimension: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            appLocalizations
                                                .profileChainLoading,
                                          ),
                                        ],
                                      ),
                                    )
                                  else if (_loadError != null)
                                    _notice(
                                      _loadError!,
                                      error: true,
                                      retry: true,
                                    )
                                  else ...[
                                    _preview(roomy),
                                    const SizedBox(height: 12),
                                    _enable(),
                                    const SizedBox(height: 12),
                                    if (chainProxyManager.config.enable) ...[
                                      _notice(
                                        appLocalizations
                                            .profileChainGlobalOverride,
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    if (roomy)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(child: _selection(true)),
                                          const SizedBox(width: 12),
                                          Expanded(child: _selection(false)),
                                        ],
                                      )
                                    else ...[
                                      _selection(true),
                                      const SizedBox(height: 12),
                                      _selection(false),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        _footer(padding, short),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(double padding) {
    final scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(padding, 16, padding, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _roleIcon(Icons.alt_route_rounded, scheme.primary, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    appLocalizations.profileChainEditorTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Tooltip(
                  message: _profileName,
                  child: Text(
                    _profileName,
                    key: const ValueKey('profile-chain-profile-name'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            key: const ValueKey('profile-chain-close'),
            tooltip: appLocalizations.close,
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 20),
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ],
      ),
    );
  }

  Widget _preview(bool horizontal) {
    final scheme = context.colorScheme;
    final palette = FluxoraColorSet.of(scheme.brightness);
    final hops = <({String role, String name, IconData icon, Color color})>[
      (
        role: appLocalizations.chainNodeDeviceApp,
        name: appLocalizations.chainNodeLocal,
        icon: Icons.devices_rounded,
        color: scheme.onSurfaceVariant,
      ),
      if (_config.enable && _config.hasPreProxy)
        (
          role: appLocalizations.profileChainPreRole,
          name: _proxyLabel(_config.preProxy!),
          icon: Icons.login_rounded,
          color: scheme.primary,
        ),
      (
        role: appLocalizations.chainNodeSubscription,
        name: appLocalizations.chainNodeGroupNodes,
        icon: Icons.layers_rounded,
        color: palette.success,
      ),
      if (_config.enable && _config.hasLandingProxy)
        (
          role: appLocalizations.profileChainLandingRole,
          name: _proxyLabel(_config.landingProxy!),
          icon: Icons.flight_land_rounded,
          color: scheme.tertiary,
        ),
    ];
    final preview = Container(
      key: const ValueKey('profile-chain-preview'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: .7),
        borderRadius: FluxoraRadius.compactCardAll,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                appLocalizations.profileChainDraftPreview,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              for (final label in [
                if (_dirty) appLocalizations.profileChainUnsaved,
                if (!_config.enable) appLocalizations.profileChainInactive,
              ])
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_validating)
            _notice(appLocalizations.checking)
          else if (_validationError != null)
            _notice(_validationError!, error: true)
          else if (_candidates.isEmpty && !_dynamicSource)
            _notice(appLocalizations.profileChainEmpty, retry: true)
          else if (horizontal)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < hops.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Expanded(child: _hop(hops[i], horizontal: true)),
                ],
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < hops.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 9),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(
                          Icons.south_rounded,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  _hop(hops[i], horizontal: false),
                ],
              ],
            ),
        ],
      ),
    );
    final motion = FluxoraMotion.ofContext(context);
    return motion.reduceMotion
        ? preview
        : AnimatedSize(
            duration: motion.fast,
            alignment: Alignment.topCenter,
            curve: motion.standard,
            child: preview,
          );
  }

  Widget _hop(
    ({String role, String name, IconData icon, Color color}) hop, {
    required bool horizontal,
  }) {
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hop.role,
          style: TextStyle(
            fontSize: 11,
            color: hop.color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Tooltip(
          message: hop.name,
          child: Text(
            hop.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
    return horizontal
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _roleIcon(hop.icon, hop.color, size: 32),
              const SizedBox(height: 8),
              details,
            ],
          )
        : Row(
            children: [
              _roleIcon(hop.icon, hop.color, size: 32),
              const SizedBox(width: 12),
              Expanded(child: details),
            ],
          );
  }

  Widget _enable() => MergeSemantics(
    child: SwitchListTile.adaptive(
      key: const ValueKey('profile-chain-enable'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      title: Text(
        appLocalizations.profileChainEnableTitle,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          _config.enable
              ? appLocalizations.profileChainEnableHint
              : appLocalizations.profileChainDisabledHint,
          style: TextStyle(
            fontSize: 12,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      value: _config.enable,
      onChanged: _isSaving
          ? null
          : (value) => _edit(_config.copyWith(enable: value)),
    ),
  );

  Widget _selection(bool entry) {
    final scheme = context.colorScheme;
    final role = entry
        ? appLocalizations.profileChainPreRole
        : appLocalizations.profileChainLandingRole;
    final name = entry ? _config.preProxy : _config.landingProxy;
    final empty = name == null || name.isEmpty;
    final unresolved = _unresolved(name);
    final color = entry ? scheme.primary : scheme.tertiary;
    final proxy = _candidates[name];
    final policy = _candidateGroups.any((group) => group.name == name);
    final metadata = empty
        ? appLocalizations.profileChainChoose
        : _isWarp(name)
        ? 'WireGuard · WARP'
        : unresolved
        ? (_dynamicSource
              ? appLocalizations.profileChainDeferredNode
              : appLocalizations.profileChainMissingNode)
        : policy
        ? appLocalizations.profileChainPolicy
        : proxy?.type.toUpperCase() ?? '';
    return AnimatedContainer(
      duration: FluxoraMotion.ofContext(context).fast,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: .9),
        borderRadius: FluxoraRadius.compactCardAll,
        border: Border.all(
          color: unresolved && !_dynamicSource
              ? scheme.error
              : color.withValues(alpha: .28),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 4, top: 2),
              child: Row(
                children: [
                  Icon(
                    entry ? Icons.login_rounded : Icons.flight_land_rounded,
                    color: color,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      role,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                  IconButton(
                    key: ValueKey(
                      entry
                          ? 'profile-chain-pre-help'
                          : 'profile-chain-exit-help',
                    ),
                    tooltip: role,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: _isSaving ? null : () => _help(entry),
                    icon: Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              key: ValueKey(
                entry
                    ? 'profile-chain-pre-picker'
                    : 'profile-chain-exit-picker',
              ),
              borderRadius: FluxoraRadius.compactCardAll,
              onTap: _isSaving ? null : () => _pick(entry),
              child: Semantics(
                button: true,
                label: role,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Tooltip(
                              message: empty ? role : _proxyLabel(name),
                              child: Text(
                                empty
                                    ? (entry
                                          ? appLocalizations.preProxyOptionNone
                                          : appLocalizations
                                                .landingProxyOptionNone)
                                    : _proxyLabel(name),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            if (metadata.isNotEmpty) ...[
                              const SizedBox(height: 7),
                              Text(
                                metadata,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: unresolved && !_dynamicSource
                                      ? scheme.error
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 22,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (unresolved)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: TextField(
                  key: ValueKey(
                    entry
                        ? 'profile-chain-pre-name'
                        : 'profile-chain-exit-name',
                  ),
                  controller: entry ? _customPreCtrl : _customLandingCtrl,
                  enabled: !_isSaving,
                  decoration: InputDecoration(
                    labelText: entry
                        ? appLocalizations.customPreProxyName
                        : appLocalizations.customLandingProxyName,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  onChanged: (value) => _edit(
                    entry
                        ? _config.copyWith(
                            preProxy: value.trim(),
                            clearPreProxy: value.trim().isEmpty,
                          )
                        : _config.copyWith(
                            landingProxy: value.trim(),
                            clearLandingProxy: value.trim().isEmpty,
                          ),
                    typing: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _roleIcon(IconData icon, Color color, {double size = 36}) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: FluxoraRadius.mdAll,
    ),
    child: Icon(icon, size: size * .52, color: color),
  );

  Widget _notice(String message, {bool error = false, bool retry = false}) {
    final scheme = context.colorScheme;
    return Semantics(
      liveRegion: error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.info_outline_rounded,
                size: 18,
                color: error ? scheme.error : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: error ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (retry)
            TextButton.icon(
              onPressed: _isSaving ? null : _loadCandidates,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(appLocalizations.retry),
            ),
        ],
      ),
    );
  }

  Widget _footer(double padding, bool short) {
    final scheme = context.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(padding, 12, padding, short ? 8 : 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_saveError != null) ...[
              _notice(_saveError!, error: true),
              const SizedBox(height: 12),
            ],
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 12,
              overflowSpacing: 8,
              children: [
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(minimumSize: const Size(80, 48)),
                  child: Text(appLocalizations.cancel),
                ),
                FilledButton(
                  key: const ValueKey('profile-chain-save'),
                  onPressed: _canSave ? _save : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(144, 48),
                  ),
                  child: _isSaving
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(appLocalizations.profileChainSaving),
                            ),
                          ],
                        )
                      : Text(appLocalizations.saveAndApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
