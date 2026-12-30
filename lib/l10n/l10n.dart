// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalizations {
  AppLocalizations();

  static AppLocalizations? _current;

  static AppLocalizations get current {
    assert(
      _current != null,
      'No instance of AppLocalizations was loaded. Try to initialize the AppLocalizations delegate before accessing AppLocalizations.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalizations> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalizations();
      AppLocalizations._current = instance;

      return instance;
    });
  }

  static AppLocalizations of(BuildContext context) {
    final instance = AppLocalizations.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalizations present in the widget tree. Did you add AppLocalizations.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  /// `Discard unsaved DNS changes?`
  String get dnsConfigDiscard {
    return Intl.message(
      'Discard unsaved DNS changes?',
      name: 'dnsConfigDiscard',
      desc: '',
      args: [],
    );
  }

  /// `Invalid DNS configuration at {field}. Check the YAML structure, field names and value types.`
  String dnsConfigInvalidField(String field) {
    return Intl.message(
      'Invalid DNS configuration at $field. Check the YAML structure, field names and value types.',
      name: 'dnsConfigInvalidField',
      desc: '',
      args: [field],
    );
  }

  /// `DNS configuration`
  String get dnsConfigEditor {
    return Intl.message(
      'DNS configuration',
      name: 'dnsConfigEditor',
      desc: '',
      args: [],
    );
  }

  /// `DNS settings changed while editing. Reopen the editor before saving.`
  String get dnsConfigChanged {
    return Intl.message(
      'DNS settings changed while editing. Reopen the editor before saving.',
      name: 'dnsConfigChanged',
      desc: '',
      args: [],
    );
  }

  /// `DNS configuration saved and applied`
  String get dnsConfigApplied {
    return Intl.message(
      'DNS configuration saved and applied',
      name: 'dnsConfigApplied',
      desc: '',
      args: [],
    );
  }

  /// `DNS configuration saved. It will apply when DNS override and the service are enabled.`
  String get dnsConfigSaved {
    return Intl.message(
      'DNS configuration saved. It will apply when DNS override and the service are enabled.',
      name: 'dnsConfigSaved',
      desc: '',
      args: [],
    );
  }

  /// `Could not restore the previous DNS configuration. Check the settings before reconnecting.`
  String get dnsConfigRollbackFailed {
    return Intl.message(
      'Could not restore the previous DNS configuration. Check the settings before reconnecting.',
      name: 'dnsConfigRollbackFailed',
      desc: '',
      args: [],
    );
  }

  /// `Managed by the subscription provider. View and export here; edit or remove nodes at the source.`
  String get nodeProviderReadOnly {
    return Intl.message(
      'Managed by the subscription provider. View and export here; edit or remove nodes at the source.',
      name: 'nodeProviderReadOnly',
      desc: '',
      args: [],
    );
  }

  /// `Configuration history`
  String get configHistoryTitle {
    return Intl.message(
      'Configuration history',
      name: 'configHistoryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Compare versions`
  String get configHistoryCompareVersions {
    return Intl.message(
      'Compare versions',
      name: 'configHistoryCompareVersions',
      desc: '',
      args: [],
    );
  }

  /// `Select two versions to compare.`
  String get configHistorySelectTwoVersions {
    return Intl.message(
      'Select two versions to compare.',
      name: 'configHistorySelectTwoVersions',
      desc: '',
      args: [],
    );
  }

  /// `History is scoped to this subscription and keeps only local rules and DNS overrides. Subscription content, providers, and scripts are not stored.`
  String get configHistoryDescription {
    return Intl.message(
      'History is scoped to this subscription and keeps only local rules and DNS overrides. Subscription content, providers, and scripts are not stored.',
      name: 'configHistoryDescription',
      desc: '',
      args: [],
    );
  }

  /// `Create restore point`
  String get configHistoryCreate {
    return Intl.message(
      'Create restore point',
      name: 'configHistoryCreate',
      desc: '',
      args: [],
    );
  }

  /// `Restore point created.`
  String get configHistoryCreated {
    return Intl.message(
      'Restore point created.',
      name: 'configHistoryCreated',
      desc: '',
      args: [],
    );
  }

  /// `No restore points yet`
  String get configHistoryEmpty {
    return Intl.message(
      'No restore points yet',
      name: 'configHistoryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Could not load configuration history.`
  String get configHistoryLoadFailed {
    return Intl.message(
      'Could not load configuration history.',
      name: 'configHistoryLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Manual restore point`
  String get configHistoryOperationManual {
    return Intl.message(
      'Manual restore point',
      name: 'configHistoryOperationManual',
      desc: '',
      args: [],
    );
  }

  /// `Before configuration change`
  String get configHistoryOperationBeforeChange {
    return Intl.message(
      'Before configuration change',
      name: 'configHistoryOperationBeforeChange',
      desc: '',
      args: [],
    );
  }

  /// `After restore`
  String get configHistoryOperationRestore {
    return Intl.message(
      'After restore',
      name: 'configHistoryOperationRestore',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get configHistorySource {
    return Intl.message(
      'Source',
      name: 'configHistorySource',
      desc: '',
      args: [],
    );
  }

  /// `Created by you`
  String get configHistorySourceManual {
    return Intl.message(
      'Created by you',
      name: 'configHistorySourceManual',
      desc: '',
      args: [],
    );
  }

  /// `Saved automatically before a change`
  String get configHistorySourceAutomatic {
    return Intl.message(
      'Saved automatically before a change',
      name: 'configHistorySourceAutomatic',
      desc: '',
      args: [],
    );
  }

  /// `Configuration restore`
  String get configHistorySourceRestore {
    return Intl.message(
      'Configuration restore',
      name: 'configHistorySourceRestore',
      desc: '',
      args: [],
    );
  }

  /// `Local rules`
  String get configHistorySectionRules {
    return Intl.message(
      'Local rules',
      name: 'configHistorySectionRules',
      desc: '',
      args: [],
    );
  }

  /// `Local DNS override`
  String get configHistorySectionDns {
    return Intl.message(
      'Local DNS override',
      name: 'configHistorySectionDns',
      desc: '',
      args: [],
    );
  }

  /// `Saved version`
  String get configHistorySavedVersion {
    return Intl.message(
      'Saved version',
      name: 'configHistorySavedVersion',
      desc: '',
      args: [],
    );
  }

  /// `Current version`
  String get configHistoryCurrentVersion {
    return Intl.message(
      'Current version',
      name: 'configHistoryCurrentVersion',
      desc: '',
      args: [],
    );
  }

  /// `No changes in this section.`
  String get configHistoryNoDifference {
    return Intl.message(
      'No changes in this section.',
      name: 'configHistoryNoDifference',
      desc: '',
      args: [],
    );
  }

  /// `Restore selected sections`
  String get configHistoryRestoreSelected {
    return Intl.message(
      'Restore selected sections',
      name: 'configHistoryRestoreSelected',
      desc: '',
      args: [],
    );
  }

  /// `Review restore`
  String get configHistoryPreviewTitle {
    return Intl.message(
      'Review restore',
      name: 'configHistoryPreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Only the selected user-managed sections will change. Subscription data, providers, scripts, and Core runtime state are not replaced.`
  String get configHistoryPreviewImpact {
    return Intl.message(
      'Only the selected user-managed sections will change. Subscription data, providers, scripts, and Core runtime state are not replaced.',
      name: 'configHistoryPreviewImpact',
      desc: '',
      args: [],
    );
  }

  /// `Selected sections restored.`
  String get configHistoryRestoreSuccess {
    return Intl.message(
      'Selected sections restored.',
      name: 'configHistoryRestoreSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The subscription changed. Reload history before restoring.`
  String get configHistoryIdentityChanged {
    return Intl.message(
      'The subscription changed. Reload history before restoring.',
      name: 'configHistoryIdentityChanged',
      desc: '',
      args: [],
    );
  }

  /// `DNS can only be restored while this subscription is active.`
  String get configHistoryDnsRequiresActive {
    return Intl.message(
      'DNS can only be restored while this subscription is active.',
      name: 'configHistoryDnsRequiresActive',
      desc: '',
      args: [],
    );
  }

  /// `An active override script controls these rules. Local history cannot replace them.`
  String get configHistoryScriptRulesBlocked {
    return Intl.message(
      'An active override script controls these rules. Local history cannot replace them.',
      name: 'configHistoryScriptRulesBlocked',
      desc: '',
      args: [],
    );
  }

  /// `Earlier rules or missing policy groups may affect behavior. Complex rule matching is not simulated.`
  String get configHistoryConflictWarning {
    return Intl.message(
      'Earlier rules or missing policy groups may affect behavior. Complex rule matching is not simulated.',
      name: 'configHistoryConflictWarning',
      desc: '',
      args: [],
    );
  }

  /// `Delete restore point`
  String get configHistoryDelete {
    return Intl.message(
      'Delete restore point',
      name: 'configHistoryDelete',
      desc: '',
      args: [],
    );
  }

  /// `Delete this restore point?`
  String get configHistoryDeleteConfirm {
    return Intl.message(
      'Delete this restore point?',
      name: 'configHistoryDeleteConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Clear history`
  String get configHistoryClear {
    return Intl.message(
      'Clear history',
      name: 'configHistoryClear',
      desc: '',
      args: [],
    );
  }

  /// `Delete all restore points for this subscription?`
  String get configHistoryClearConfirm {
    return Intl.message(
      'Delete all restore points for this subscription?',
      name: 'configHistoryClearConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Select at least one changed section.`
  String get configHistoryChooseSection {
    return Intl.message(
      'Select at least one changed section.',
      name: 'configHistoryChooseSection',
      desc: '',
      args: [],
    );
  }

  /// `Could not generate the AGE key pair.`
  String get uiErrorAgeKeyGeneration {
    return Intl.message(
      'Could not generate the AGE key pair.',
      name: 'uiErrorAgeKeyGeneration',
      desc: '',
      args: [],
    );
  }

  /// `Android Private DNS supplied an invalid hostname. Check the Private DNS setting and retry.`
  String get uiErrorPrivateDnsHostnameInvalid {
    return Intl.message(
      'Android Private DNS supplied an invalid hostname. Check the Private DNS setting and retry.',
      name: 'uiErrorPrivateDnsHostnameInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The existing profile is not a valid YAML configuration. No nodes were saved.`
  String get uiErrorProfileYaml {
    return Intl.message(
      'The existing profile is not a valid YAML configuration. No nodes were saved.',
      name: 'uiErrorProfileYaml',
      desc: '',
      args: [],
    );
  }

  /// `The local node overrides are invalid.`
  String get uiErrorNodeOverrides {
    return Intl.message(
      'The local node overrides are invalid.',
      name: 'uiErrorNodeOverrides',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the local node overrides. Please retry.`
  String get uiErrorSaveNodeOverrides {
    return Intl.message(
      'Could not save the local node overrides. Please retry.',
      name: 'uiErrorSaveNodeOverrides',
      desc: '',
      args: [],
    );
  }

  /// `The response exceeds the 64 MiB size limit.`
  String get uiErrorResponseTooLarge {
    return Intl.message(
      'The response exceeds the 64 MiB size limit.',
      name: 'uiErrorResponseTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `The server returned an empty response.`
  String get uiErrorResponseEmpty {
    return Intl.message(
      'The server returned an empty response.',
      name: 'uiErrorResponseEmpty',
      desc: '',
      args: [],
    );
  }

  /// `The compressed response is invalid or incomplete.`
  String get uiErrorCompressedResponse {
    return Intl.message(
      'The compressed response is invalid or incomplete.',
      name: 'uiErrorCompressedResponse',
      desc: '',
      args: [],
    );
  }

  /// `The local controller address is invalid. Check the controller settings.`
  String get uiErrorControllerEndpoint {
    return Intl.message(
      'The local controller address is invalid. Check the controller settings.',
      name: 'uiErrorControllerEndpoint',
      desc: '',
      args: [],
    );
  }

  /// `The icon collection needs a name and an icons list with name and url fields.`
  String get uiErrorIconCollectionFormat {
    return Intl.message(
      'The icon collection needs a name and an icons list with name and url fields.',
      name: 'uiErrorIconCollectionFormat',
      desc: '',
      args: [],
    );
  }

  /// `An icon collection must contain 1–10,000 icons.`
  String get uiErrorIconCount {
    return Intl.message(
      'An icon collection must contain 1–10,000 icons.',
      name: 'uiErrorIconCount',
      desc: '',
      args: [],
    );
  }

  /// `Each icon needs a valid name and an HTTP(S) URL.`
  String get uiErrorIconEntry {
    return Intl.message(
      'Each icon needs a valid name and an HTTP(S) URL.',
      name: 'uiErrorIconEntry',
      desc: '',
      args: [],
    );
  }

  /// `Enter an HTTP or HTTPS URL without embedded credentials.`
  String get uiErrorIconUrl {
    return Intl.message(
      'Enter an HTTP or HTTPS URL without embedded credentials.',
      name: 'uiErrorIconUrl',
      desc: '',
      args: [],
    );
  }

  /// `You can import up to 8 icon collections.`
  String get uiErrorIconCollectionCount {
    return Intl.message(
      'You can import up to 8 icon collections.',
      name: 'uiErrorIconCollectionCount',
      desc: '',
      args: [],
    );
  }

  /// `Imported icon collections must total 8 MiB or less.`
  String get uiErrorIconCollectionTotal {
    return Intl.message(
      'Imported icon collections must total 8 MiB or less.',
      name: 'uiErrorIconCollectionTotal',
      desc: '',
      args: [],
    );
  }

  /// `Rule`
  String get rule {
    return Intl.message('Rule', name: 'rule', desc: '', args: []);
  }

  /// `Global`
  String get global {
    return Intl.message(
      'Global',
      name: 'global',
      desc: 'Fluxora UI: arb/intl_fa.arb:3',
      args: [],
    );
  }

  /// `Direct`
  String get direct {
    return Intl.message('Direct', name: 'direct', desc: '', args: []);
  }

  /// `Home`
  String get dashboard {
    return Intl.message('Home', name: 'dashboard', desc: '', args: []);
  }

  /// `Custom Dashboard Title`
  String get customDashboardTitle {
    return Intl.message(
      'Custom Dashboard Title',
      name: 'customDashboardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Title is too long, maximum 20 characters supported`
  String get titleTooLong {
    return Intl.message(
      'Title is too long, maximum 20 characters supported',
      name: 'titleTooLong',
      desc: '',
      args: [],
    );
  }

  /// `Proxies`
  String get proxies {
    return Intl.message('Proxies', name: 'proxies', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Profiles`
  String get profiles {
    return Intl.message('Profiles', name: 'profiles', desc: '', args: []);
  }

  /// `Tools`
  String get tools {
    return Intl.message('Tools', name: 'tools', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `View captured logs`
  String get logsDesc {
    return Intl.message(
      'View captured logs',
      name: 'logsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resources`
  String get resources {
    return Intl.message('Resources', name: 'resources', desc: '', args: []);
  }

  /// `Sync All`
  String get syncAll {
    return Intl.message('Sync All', name: 'syncAll', desc: '', args: []);
  }

  /// `Sync Failed`
  String get syncFailed {
    return Intl.message('Sync Failed', name: 'syncFailed', desc: '', args: []);
  }

  /// `External resource info`
  String get resourcesDesc {
    return Intl.message(
      'External resource info',
      name: 'resourcesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Global override script config`
  String get scriptDesc {
    return Intl.message(
      'Global override script config',
      name: 'scriptDesc',
      desc: '',
      args: [],
    );
  }

  /// `Traffic Usage`
  String get trafficUsage {
    return Intl.message(
      'Traffic Usage',
      name: 'trafficUsage',
      desc: '',
      args: [],
    );
  }

  /// `Core Info`
  String get coreInfo {
    return Intl.message('Core Info', name: 'coreInfo', desc: '', args: []);
  }

  /// `Network Speed`
  String get networkSpeed {
    return Intl.message(
      'Network Speed',
      name: 'networkSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Real-time Speed`
  String get realTimeSpeed {
    return Intl.message(
      'Real-time Speed',
      name: 'realTimeSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Connections Sort`
  String get connectionsSort {
    return Intl.message(
      'Connections Sort',
      name: 'connectionsSort',
      desc: '',
      args: [],
    );
  }

  /// `Total Traffic`
  String get totalTraffic {
    return Intl.message(
      'Total Traffic',
      name: 'totalTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Since this session started`
  String get trafficSinceStart {
    return Intl.message(
      'Since this session started',
      name: 'trafficSinceStart',
      desc: '',
      args: [],
    );
  }

  /// `Restart App`
  String get restartApp {
    return Intl.message('Restart App', name: 'restartApp', desc: '', args: []);
  }

  /// `Outbound Mode`
  String get outboundMode {
    return Intl.message(
      'Outbound Mode',
      name: 'outboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Network`
  String get networkDetection {
    return Intl.message(
      'Network',
      name: 'networkDetection',
      desc: '',
      args: [],
    );
  }

  /// `Upload`
  String get upload {
    return Intl.message('Upload', name: 'upload', desc: '', args: []);
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `No Proxy`
  String get noProxy {
    return Intl.message('No Proxy', name: 'noProxy', desc: '', args: []);
  }

  /// `Please create or add a valid profile`
  String get noProxyDesc {
    return Intl.message(
      'Please create or add a valid profile',
      name: 'noProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `No profile. Please add one.`
  String get nullProfileDesc {
    return Intl.message(
      'No profile. Please add one.',
      name: 'nullProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Default`
  String get defaultText {
    return Intl.message('Default', name: 'defaultText', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `Enhanced Tools`
  String get otherSettings {
    return Intl.message(
      'Enhanced Tools',
      name: 'otherSettings',
      desc: '',
      args: [],
    );
  }

  /// `Modify enhanced tool settings`
  String get otherSettingsDesc {
    return Intl.message(
      'Modify enhanced tool settings',
      name: 'otherSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Smart Auto-Stop`
  String get smartAutoStop {
    return Intl.message(
      'Smart Auto-Stop',
      name: 'smartAutoStop',
      desc: '',
      args: [],
    );
  }

  /// `Stop VPN on specific networks`
  String get smartAutoStopDesc {
    return Intl.message(
      'Stop VPN on specific networks',
      name: 'smartAutoStopDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network Match`
  String get networkMatch {
    return Intl.message(
      'Network Match',
      name: 'networkMatch',
      desc: '',
      args: [],
    );
  }

  /// `Enter IP, CIDR or Gateway:IP/CIDR`
  String get networkMatchHint {
    return Intl.message(
      'Enter IP, CIDR or Gateway:IP/CIDR',
      name: 'networkMatchHint',
      desc: '',
      args: [],
    );
  }

  /// `Smart Auto-Stop running`
  String get smartAutoStopServiceRunning {
    return Intl.message(
      'Smart Auto-Stop running',
      name: 'smartAutoStopServiceRunning',
      desc: '',
      args: [],
    );
  }

  /// `Local proxy only`
  String get localProxyOnly {
    return Intl.message(
      'Local proxy only',
      name: 'localProxyOnly',
      desc: '',
      args: [],
    );
  }

  /// `Service Running`
  String get serviceRunning {
    return Intl.message(
      'Service Running',
      name: 'serviceRunning',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get coreConnected {
    return Intl.message('Connected', name: 'coreConnected', desc: '', args: []);
  }

  /// `Suspended`
  String get coreSuspended {
    return Intl.message('Suspended', name: 'coreSuspended', desc: '', args: []);
  }

  /// `Invalid IP or CIDR format`
  String get invalidIpFormat {
    return Intl.message(
      'Invalid IP or CIDR format',
      name: 'invalidIpFormat',
      desc: '',
      args: [],
    );
  }

  /// `Max 5 rules allowed`
  String get tooManyRules {
    return Intl.message(
      'Max 5 rules allowed',
      name: 'tooManyRules',
      desc: '',
      args: [],
    );
  }

  /// `Doze Support`
  String get dozeSuspend {
    return Intl.message(
      'Doze Support',
      name: 'dozeSuspend',
      desc: '',
      args: [],
    );
  }

  /// `Sync with system Doze mode`
  String get dozeSuspendDesc {
    return Intl.message(
      'Sync with system Doze mode',
      name: 'dozeSuspendDesc',
      desc: '',
      args: [],
    );
  }

  /// `Store Fix`
  String get storeFix {
    return Intl.message('Store Fix', name: 'storeFix', desc: '', args: []);
  }

  /// `Fix Play Store download issues`
  String get storeFixDesc {
    return Intl.message(
      'Fix Play Store download issues',
      name: 'storeFixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC`
  String get disableQuic {
    return Intl.message(
      'Disable QUIC',
      name: 'disableQuic',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC to resolve specific network issues`
  String get disableQuicDesc {
    return Intl.message(
      'Disable QUIC to resolve specific network issues',
      name: 'disableQuicDesc',
      desc: '',
      args: [],
    );
  }

  /// `High Priority`
  String get notificationHighPriority {
    return Intl.message(
      'High Priority',
      name: 'notificationHighPriority',
      desc: '',
      args: [],
    );
  }

  /// `Adjust current notification bar to foreground high priority`
  String get notificationHighPriorityDesc {
    return Intl.message(
      'Adjust current notification bar to foreground high priority',
      name: 'notificationHighPriorityDesc',
      desc: '',
      args: [],
    );
  }

  /// `High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?`
  String get notificationHighPriorityTip {
    return Intl.message(
      'High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?',
      name: 'notificationHighPriorityTip',
      desc: '',
      args: [],
    );
  }

  /// `Speed in Notification`
  String get networkSpeedNotification {
    return Intl.message(
      'Speed in Notification',
      name: 'networkSpeedNotification',
      desc: '',
      args: [],
    );
  }

  /// `Show speed and subscription info in notification bar`
  String get networkSpeedNotificationDesc {
    return Intl.message(
      'Show speed and subscription info in notification bar',
      name: 'networkSpeedNotificationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Title Buttons`
  String get alwaysShowTitleBar {
    return Intl.message(
      'Title Buttons',
      name: 'alwaysShowTitleBar',
      desc: '',
      args: [],
    );
  }

  /// `Always show the title bar buttons in the top-right corner`
  String get alwaysShowTitleBarDesc {
    return Intl.message(
      'Always show the title bar buttons in the top-right corner',
      name: 'alwaysShowTitleBarDesc',
      desc: '',
      args: [],
    );
  }

  /// `Tray Enhancement`
  String get trayEnhancement {
    return Intl.message(
      'Tray Enhancement',
      name: 'trayEnhancement',
      desc: '',
      args: [],
    );
  }

  /// `Control proxy groups in system tray menu`
  String get trayEnhancementDesc {
    return Intl.message(
      'Control proxy groups in system tray menu',
      name: 'trayEnhancementDesc',
      desc: '',
      args: [],
    );
  }

  /// `Tray Click Behavior`
  String get trayClickBehavior {
    return Intl.message(
      'Tray Click Behavior',
      name: 'trayClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Left Click`
  String get leftClickBehavior {
    return Intl.message(
      'Left Click',
      name: 'leftClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Right Click`
  String get rightClickBehavior {
    return Intl.message(
      'Right Click',
      name: 'rightClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Show Window`
  String get showPanel {
    return Intl.message('Show Window', name: 'showPanel', desc: '', args: []);
  }

  /// `Open Menu`
  String get showMenu {
    return Intl.message('Open Menu', name: 'showMenu', desc: '', args: []);
  }

  /// `Tray Speed`
  String get enableTraySpeed {
    return Intl.message(
      'Tray Speed',
      name: 'enableTraySpeed',
      desc: '',
      args: [],
    );
  }

  /// `Display upload and download rates in the menu bar`
  String get enableTraySpeedDesc {
    return Intl.message(
      'Display upload and download rates in the menu bar',
      name: 'enableTraySpeedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exclude China`
  String get excludeChina {
    return Intl.message(
      'Exclude China',
      name: 'excludeChina',
      desc: '',
      args: [],
    );
  }

  /// `Allow China QUIC traffic instead of blocking all`
  String get excludeChinaDesc {
    return Intl.message(
      'Allow China QUIC traffic instead of blocking all',
      name: 'excludeChinaDesc',
      desc: '',
      args: [],
    );
  }

  /// `Loopback Protection`
  String get loopbackProtection {
    return Intl.message(
      'Loopback Protection',
      name: 'loopbackProtection',
      desc: '',
      args: [],
    );
  }

  /// `Block loopback traffic from network errors`
  String get loopbackProtectionDesc {
    return Intl.message(
      'Block loopback traffic from network errors',
      name: 'loopbackProtectionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Port Fallback`
  String get portFallback {
    return Intl.message(
      'Port Fallback',
      name: 'portFallback',
      desc: '',
      args: [],
    );
  }

  /// `Use another port when the configured one is already taken`
  String get portFallbackDesc {
    return Intl.message(
      'Use another port when the configured one is already taken',
      name: 'portFallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Notify on port fallback`
  String get portFallbackNoticeSwitch {
    return Intl.message(
      'Notify on port fallback',
      name: 'portFallbackNoticeSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Tell me when a busy port was swapped for this session`
  String get portFallbackNoticeSwitchDesc {
    return Intl.message(
      'Tell me when a busy port was swapped for this session',
      name: 'portFallbackNoticeSwitchDesc',
      desc: '',
      args: [],
    );
  }

  /// `FCM Optimization`
  String get fcmOptimization {
    return Intl.message(
      'FCM Optimization',
      name: 'fcmOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Enhance FCM connection stability`
  String get fcmOptimizationDesc {
    return Intl.message(
      'Enhance FCM connection stability',
      name: 'fcmOptimizationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Quick Response`
  String get quickResponse {
    return Intl.message(
      'Quick Response',
      name: 'quickResponse',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect on network change (WiFi/Mobile)`
  String get quickResponseDesc {
    return Intl.message(
      'Disconnect on network change (WiFi/Mobile)',
      name: 'quickResponseDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network Fix`
  String get networkFix {
    return Intl.message('Network Fix', name: 'networkFix', desc: '', args: []);
  }

  /// `Fix system network globe icon issue`
  String get networkFixDesc {
    return Intl.message(
      'Fix system network globe icon issue',
      name: 'networkFixDesc',
      desc: '',
      args: [],
    );
  }

  /// `High Priority`
  String get highPriority {
    return Intl.message(
      'High Priority',
      name: 'highPriority',
      desc: '',
      args: [],
    );
  }

  /// `Increase priority of main process and core process`
  String get highPriorityDesc {
    return Intl.message(
      'Increase priority of main process and core process',
      name: 'highPriorityDesc',
      desc: '',
      args: [],
    );
  }

  /// `Battery Optimization`
  String get batteryOptimization {
    return Intl.message(
      'Battery Optimization',
      name: 'batteryOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Request battery optimization whitelist`
  String get batteryOptimizationDesc {
    return Intl.message(
      'Request battery optimization whitelist',
      name: 'batteryOptimizationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Already in whitelist`
  String get alreadyInWhitelist {
    return Intl.message(
      'Already in whitelist',
      name: 'alreadyInWhitelist',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Set theme color and icon`
  String get themeDesc {
    return Intl.message(
      'Set theme color and icon',
      name: 'themeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get override {
    return Intl.message('Override', name: 'override', desc: '', args: []);
  }

  /// `Override proxy configurations`
  String get overrideDesc {
    return Intl.message(
      'Override proxy configurations',
      name: 'overrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Allow LAN`
  String get allowLan {
    return Intl.message('Allow LAN', name: 'allowLan', desc: '', args: []);
  }

  /// `Allow LAN access to proxy`
  String get allowLanDesc {
    return Intl.message(
      'Allow LAN access to proxy',
      name: 'allowLanDesc',
      desc: '',
      args: [],
    );
  }

  /// `User Authentication`
  String get userAuth {
    return Intl.message(
      'User Authentication',
      name: 'userAuth',
      desc: '',
      args: [],
    );
  }

  /// `Skip Local Authentication`
  String get skipLocalAuth {
    return Intl.message(
      'Skip Local Authentication',
      name: 'skipLocalAuth',
      desc: '',
      args: [],
    );
  }

  /// `Allow local machine to access proxy without credentials`
  String get skipLocalAuthDesc {
    return Intl.message(
      'Allow local machine to access proxy without credentials',
      name: 'skipLocalAuthDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add User`
  String get addUser {
    return Intl.message('Add User', name: 'addUser', desc: '', args: []);
  }

  /// `Username cannot contain colons`
  String get usernameCannotContainColon {
    return Intl.message(
      'Username cannot contain colons',
      name: 'usernameCannotContainColon',
      desc: '',
      args: [],
    );
  }

  /// `TUN`
  String get tun {
    return Intl.message('TUN', name: 'tun', desc: '', args: []);
  }

  /// `Use TUN to take over device traffic`
  String get tunDesc {
    return Intl.message(
      'Use TUN to take over device traffic',
      name: 'tunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize on Exit`
  String get minimizeOnExit {
    return Intl.message(
      'Minimize on Exit',
      name: 'minimizeOnExit',
      desc: '',
      args: [],
    );
  }

  /// `Override default exit behavior`
  String get minimizeOnExitDesc {
    return Intl.message(
      'Override default exit behavior',
      name: 'minimizeOnExitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Launch`
  String get autoLaunch {
    return Intl.message('Auto Launch', name: 'autoLaunch', desc: '', args: []);
  }

  /// `Launch on system startup`
  String get autoLaunchDesc {
    return Intl.message(
      'Launch on system startup',
      name: 'autoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Smart Delay`
  String get smartDelayLaunch {
    return Intl.message(
      'Smart Delay',
      name: 'smartDelayLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Launch after network connected`
  String get smartDelayLaunchDesc {
    return Intl.message(
      'Launch after network connected',
      name: 'smartDelayLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Silent Launch`
  String get silentLaunch {
    return Intl.message(
      'Silent Launch',
      name: 'silentLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Start in the background`
  String get silentLaunchDesc {
    return Intl.message(
      'Start in the background',
      name: 'silentLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto delay test on start`
  String get autoDelayTest {
    return Intl.message(
      'Auto delay test on start',
      name: 'autoDelayTest',
      desc: '',
      args: [],
    );
  }

  /// `After the service starts, run one delay test on the current node or chain`
  String get autoDelayTestDesc {
    return Intl.message(
      'After the service starts, run one delay test on the current node or chain',
      name: 'autoDelayTestDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Run`
  String get autoRun {
    return Intl.message('Auto Run', name: 'autoRun', desc: '', args: []);
  }

  /// `Connect on app launch`
  String get autoRunDesc {
    return Intl.message(
      'Connect on app launch',
      name: 'autoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Log Capture`
  String get logcat {
    return Intl.message('Log Capture', name: 'logcat', desc: '', args: []);
  }

  /// `Show log capture entry`
  String get logcatDesc {
    return Intl.message(
      'Show log capture entry',
      name: 'logcatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Crash Analytics`
  String get enableCrashReport {
    return Intl.message(
      'Crash Analytics',
      name: 'enableCrashReport',
      desc: '',
      args: [],
    );
  }

  /// `Upload crash logs when needed`
  String get enableCrashReportDesc {
    return Intl.message(
      'Upload crash logs when needed',
      name: 'enableCrashReportDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Check Updates`
  String get autoCheckUpdate {
    return Intl.message(
      'Auto Check Updates',
      name: 'autoCheckUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Check updates on app launch`
  String get autoCheckUpdateDesc {
    return Intl.message(
      'Check updates on app launch',
      name: 'autoCheckUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Access Control`
  String get accessControl {
    return Intl.message(
      'Access Control',
      name: 'accessControl',
      desc: '',
      args: [],
    );
  }

  /// `Configure per-app access allowlist/blocklist`
  String get accessControlDesc {
    return Intl.message(
      'Configure per-app access allowlist/blocklist',
      name: 'accessControlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Clear Cache`
  String get clearCacheTitle {
    return Intl.message(
      'Clear Cache',
      name: 'clearCacheTitle',
      desc: '',
      args: [],
    );
  }

  /// `Clear FakeIP and DNS cache?`
  String get clearCacheDesc {
    return Intl.message(
      'Clear FakeIP and DNS cache?',
      name: 'clearCacheDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force Garbage Collection`
  String get forceGCTitle {
    return Intl.message(
      'Force Garbage Collection',
      name: 'forceGCTitle',
      desc: '',
      args: [],
    );
  }

  /// `Force kernel garbage collection? Experimental, use with caution.`
  String get forceGCDesc {
    return Intl.message(
      'Force kernel garbage collection? Experimental, use with caution.',
      name: 'forceGCDesc',
      desc: '',
      args: [],
    );
  }

  /// `FCM connection and support depend on the device itself, the results are for reference only. Due to system permission reasons, you need to disable "Allow bypass VPN" in settings to get accurate results`
  String get fcmTip {
    return Intl.message(
      'FCM connection and support depend on the device itself, the results are for reference only. Due to system permission reasons, you need to disable "Allow bypass VPN" in settings to get accurate results',
      name: 'fcmTip',
      desc: '',
      args: [],
    );
  }

  /// `Application`
  String get application {
    return Intl.message('Application', name: 'application', desc: '', args: []);
  }

  /// `Modify application settings`
  String get applicationDesc {
    return Intl.message(
      'Modify application settings',
      name: 'applicationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Update`
  String get update {
    return Intl.message('Update', name: 'update', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `{count, plural, one{year} other{years}}`
  String years(num count) {
    return Intl.plural(
      count,
      one: 'year',
      other: 'years',
      name: 'years',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{month} other{months}}`
  String months(num count) {
    return Intl.plural(
      count,
      one: 'month',
      other: 'months',
      name: 'months',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{hour} other{hours}}`
  String hours(num count) {
    return Intl.plural(
      count,
      one: 'hour',
      other: 'hours',
      name: 'hours',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{day} other{days}}`
  String days(num count) {
    return Intl.plural(
      count,
      one: 'day',
      other: 'days',
      name: 'days',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{minute} other{minutes}}`
  String minutes(num count) {
    return Intl.plural(
      count,
      one: 'minute',
      other: 'minutes',
      name: 'minutes',
      desc: '',
      args: [count],
    );
  }

  /// `Seconds`
  String get seconds {
    return Intl.message('Seconds', name: 'seconds', desc: '', args: []);
  }

  /// ` ago`
  String get ago {
    return Intl.message(' ago', name: 'ago', desc: '', args: []);
  }

  /// `Please close TUN first`
  String get pleaseCloseTunFirst {
    return Intl.message(
      'Please close TUN first',
      name: 'pleaseCloseTunFirst',
      desc: '',
      args: [],
    );
  }

  /// `Please close System Proxy first`
  String get pleaseCloseSystemProxyFirst {
    return Intl.message(
      'Please close System Proxy first',
      name: 'pleaseCloseSystemProxyFirst',
      desc: '',
      args: [],
    );
  }

  /// `Just now`
  String get just {
    return Intl.message('Just now', name: 'just', desc: '', args: []);
  }

  /// `QR Code`
  String get qrcode {
    return Intl.message('QR Code', name: 'qrcode', desc: '', args: []);
  }

  /// `Scan QR code to get profile`
  String get qrcodeDesc {
    return Intl.message(
      'Scan QR code to get profile',
      name: 'qrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Clipboard`
  String get clipboard {
    return Intl.message('Clipboard', name: 'clipboard', desc: '', args: []);
  }

  /// `Get profile link from clipboard`
  String get clipboardDesc {
    return Intl.message(
      'Get profile link from clipboard',
      name: 'clipboardDesc',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `Get profile via URL`
  String get urlDesc {
    return Intl.message(
      'Get profile via URL',
      name: 'urlDesc',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Upload profile file`
  String get fileDesc {
    return Intl.message(
      'Upload profile file',
      name: 'fileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Please enter a profile name`
  String get profileNameNullValidationDesc {
    return Intl.message(
      'Please enter a profile name',
      name: 'profileNameNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a profile URL`
  String get profileUrlNullValidationDesc {
    return Intl.message(
      'Please enter a profile URL',
      name: 'profileUrlNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid URL`
  String get profileUrlInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid URL',
      name: 'profileUrlInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Update`
  String get autoUpdate {
    return Intl.message('Auto Update', name: 'autoUpdate', desc: '', args: []);
  }

  /// `Auto update interval (min)`
  String get autoUpdateInterval {
    return Intl.message(
      'Auto update interval (min)',
      name: 'autoUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Please enter update interval`
  String get profileAutoUpdateIntervalNullValidationDesc {
    return Intl.message(
      'Please enter update interval',
      name: 'profileAutoUpdateIntervalNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid interval`
  String get profileAutoUpdateIntervalInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid interval',
      name: 'profileAutoUpdateIntervalInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Theme Mode`
  String get themeMode {
    return Intl.message('Theme Mode', name: 'themeMode', desc: '', args: []);
  }

  /// `Theme Color`
  String get themeColor {
    return Intl.message('Theme Color', name: 'themeColor', desc: '', args: []);
  }

  /// `Preview`
  String get preview {
    return Intl.message('Preview', name: 'preview', desc: '', args: []);
  }

  /// `Runtime Config`
  String get runtimeConfig {
    return Intl.message(
      'Runtime Config',
      name: 'runtimeConfig',
      desc: '',
      args: [],
    );
  }

  /// `Camera Permission Denied`
  String get cameraPermissionDenied {
    return Intl.message(
      'Camera Permission Denied',
      name: 'cameraPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Camera permission is required to scan QR codes. Please grant it in settings.`
  String get cameraPermissionDesc {
    return Intl.message(
      'Camera permission is required to scan QR codes. Please grant it in settings.',
      name: 'cameraPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Open Settings`
  String get openSettings {
    return Intl.message(
      'Open Settings',
      name: 'openSettings',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Permission to access installed apps is required. Grant now?`
  String get packageListPermissionRequired {
    return Intl.message(
      'Permission to access installed apps is required. Grant now?',
      name: 'packageListPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `Permission denied. Cannot access app list.`
  String get packageListPermissionDenied {
    return Intl.message(
      'Permission denied. Cannot access app list.',
      name: 'packageListPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Auto`
  String get auto {
    return Intl.message('Auto', name: 'auto', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Import from URL`
  String get importFromURL {
    return Intl.message(
      'Import from URL',
      name: 'importFromURL',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
  }

  /// `Do you want to pass`
  String get doYouWantToPass {
    return Intl.message(
      'Do you want to pass',
      name: 'doYouWantToPass',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Default Sort`
  String get defaultSort {
    return Intl.message(
      'Default Sort',
      name: 'defaultSort',
      desc: '',
      args: [],
    );
  }

  /// `Sort by Delay`
  String get delaySort {
    return Intl.message('Sort by Delay', name: 'delaySort', desc: '', args: []);
  }

  /// `Sort by Name`
  String get nameSort {
    return Intl.message('Sort by Name', name: 'nameSort', desc: '', args: []);
  }

  /// `Please upload a file`
  String get pleaseUploadFile {
    return Intl.message(
      'Please upload a file',
      name: 'pleaseUploadFile',
      desc: '',
      args: [],
    );
  }

  /// `Please upload a valid QR code`
  String get pleaseUploadValidQrcode {
    return Intl.message(
      'Please upload a valid QR code',
      name: 'pleaseUploadValidQrcode',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist Mode`
  String get blacklistMode {
    return Intl.message(
      'Blacklist Mode',
      name: 'blacklistMode',
      desc: '',
      args: [],
    );
  }

  /// `Whitelist Mode`
  String get whitelistMode {
    return Intl.message(
      'Whitelist Mode',
      name: 'whitelistMode',
      desc: '',
      args: [],
    );
  }

  /// `Filter System Apps`
  String get filterSystemApp {
    return Intl.message(
      'Filter System Apps',
      name: 'filterSystemApp',
      desc: '',
      args: [],
    );
  }

  /// `Show System Apps`
  String get cancelFilterSystemApp {
    return Intl.message(
      'Show System Apps',
      name: 'cancelFilterSystemApp',
      desc: '',
      args: [],
    );
  }

  /// `Select All`
  String get selectAll {
    return Intl.message('Select All', name: 'selectAll', desc: '', args: []);
  }

  /// `Deselect All`
  String get cancelSelectAll {
    return Intl.message(
      'Deselect All',
      name: 'cancelSelectAll',
      desc: '',
      args: [],
    );
  }

  /// `App Access Control`
  String get appAccessControl {
    return Intl.message(
      'App Access Control',
      name: 'appAccessControl',
      desc: '',
      args: [],
    );
  }

  /// `Only route selected apps through VPN`
  String get accessControlAllowDesc {
    return Intl.message(
      'Only route selected apps through VPN',
      name: 'accessControlAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exclude selected apps from VPN`
  String get accessControlNotAllowDesc {
    return Intl.message(
      'Exclude selected apps from VPN',
      name: 'accessControlNotAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Selected`
  String get selected {
    return Intl.message('Selected', name: 'selected', desc: '', args: []);
  }

  /// `Unable to update current profile`
  String get unableToUpdateCurrentProfileDesc {
    return Intl.message(
      'Unable to update current profile',
      name: 'unableToUpdateCurrentProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `No more info`
  String get noMoreInfoDesc {
    return Intl.message(
      'No more info',
      name: 'noMoreInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Profile parse error`
  String get profileParseErrorDesc {
    return Intl.message(
      'Profile parse error',
      name: 'profileParseErrorDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Port`
  String get proxyPort {
    return Intl.message('Proxy Port', name: 'proxyPort', desc: '', args: []);
  }

  /// `Set the Clash listening port`
  String get proxyPortDesc {
    return Intl.message(
      'Set the Clash listening port',
      name: 'proxyPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get port {
    return Intl.message('Port', name: 'port', desc: '', args: []);
  }

  /// `Log Level`
  String get logLevel {
    return Intl.message('Log Level', name: 'logLevel', desc: '', args: []);
  }

  /// `Show`
  String get show {
    return Intl.message('Show', name: 'show', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `System Proxy`
  String get systemProxy {
    return Intl.message(
      'System Proxy',
      name: 'systemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Project`
  String get project {
    return Intl.message('Project', name: 'project', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `Linkage Switch`
  String get showStartSwitch {
    return Intl.message(
      'Linkage Switch',
      name: 'showStartSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Display independent switch button on the homepage`
  String get showStartSwitchDesc {
    return Intl.message(
      'Display independent switch button on the homepage',
      name: 'showStartSwitchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fluxora is based on the powerful and flexible Mihomo (Clash.Meta) proxy kernel, dedicated to a superior user experience. Our vision: Clear routes, calm control`
  String get desc {
    return Intl.message(
      'Fluxora is based on the powerful and flexible Mihomo (Clash.Meta) proxy kernel, dedicated to a superior user experience. Our vision: Clear routes, calm control',
      name: 'desc',
      desc: '',
      args: [],
    );
  }

  /// `Starting...`
  String get startVpn {
    return Intl.message('Starting...', name: 'startVpn', desc: '', args: []);
  }

  /// `Stopping...`
  String get stopVpn {
    return Intl.message('Stopping...', name: 'stopVpn', desc: '', args: []);
  }

  /// `New Version Found`
  String get discovery {
    return Intl.message(
      'New Version Found',
      name: 'discovery',
      desc: '',
      args: [],
    );
  }

  /// `Compatible Mode`
  String get compatible {
    return Intl.message(
      'Compatible Mode',
      name: 'compatible',
      desc: '',
      args: [],
    );
  }

  /// `Enabling this mode may limit some features, but provides full Clash support`
  String get compatibleDesc {
    return Intl.message(
      'Enabling this mode may limit some features, but provides full Clash support',
      name: 'compatibleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Current proxy group cannot be selected.`
  String get notSelectedTip {
    return Intl.message(
      'Current proxy group cannot be selected.',
      name: 'notSelectedTip',
      desc: '',
      args: [],
    );
  }

  /// `Tip`
  String get tip {
    return Intl.message('Tip', name: 'tip', desc: '', args: []);
  }

  /// `Backup & Restore`
  String get backupAndRecovery {
    return Intl.message(
      'Backup & Restore',
      name: 'backupAndRecovery',
      desc: '',
      args: [],
    );
  }

  /// `Sync data via WebDAV or locally`
  String get backupAndRecoveryDesc {
    return Intl.message(
      'Sync data via WebDAV or locally',
      name: 'backupAndRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Backup`
  String get backup {
    return Intl.message('Backup', name: 'backup', desc: '', args: []);
  }

  /// `Restore`
  String get recovery {
    return Intl.message('Restore', name: 'recovery', desc: '', args: []);
  }

  /// `Restore Profiles Only`
  String get recoveryProfiles {
    return Intl.message(
      'Restore Profiles Only',
      name: 'recoveryProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Restore All Data`
  String get recoveryAll {
    return Intl.message(
      'Restore All Data',
      name: 'recoveryAll',
      desc: '',
      args: [],
    );
  }

  /// `Restore Successful`
  String get recoverySuccess {
    return Intl.message(
      'Restore Successful',
      name: 'recoverySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Select Backup Version`
  String get selectBackupVersion {
    return Intl.message(
      'Select Backup Version',
      name: 'selectBackupVersion',
      desc: '',
      args: [],
    );
  }

  /// `No backup file found`
  String get noBackupFileFound {
    return Intl.message(
      'No backup file found',
      name: 'noBackupFileFound',
      desc: '',
      args: [],
    );
  }

  /// `Legacy backup`
  String get legacyBackup {
    return Intl.message(
      'Legacy backup',
      name: 'legacyBackup',
      desc: '',
      args: [],
    );
  }

  /// `Backup Successful`
  String get backupSuccess {
    return Intl.message(
      'Backup Successful',
      name: 'backupSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No Info`
  String get noInfo {
    return Intl.message('No Info', name: 'noInfo', desc: '', args: []);
  }

  /// `Please bind WebDAV`
  String get pleaseBindWebDAV {
    return Intl.message(
      'Please bind WebDAV',
      name: 'pleaseBindWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Bind`
  String get bind {
    return Intl.message('Bind', name: 'bind', desc: '', args: []);
  }

  /// `Connectivity:`
  String get connectivity {
    return Intl.message(
      'Connectivity:',
      name: 'connectivity',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV Configuration`
  String get webDAVConfiguration {
    return Intl.message(
      'WebDAV Configuration',
      name: 'webDAVConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `WebDAV server address`
  String get addressHelp {
    return Intl.message(
      'WebDAV server address',
      name: 'addressHelp',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid WebDAV address`
  String get addressTip {
    return Intl.message(
      'Please enter a valid WebDAV address',
      name: 'addressTip',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Check for Updates`
  String get checkUpdate {
    return Intl.message(
      'Check for Updates',
      name: 'checkUpdate',
      desc: '',
      args: [],
    );
  }

  /// `New Version Available`
  String get discoverNewVersion {
    return Intl.message(
      'New Version Available',
      name: 'discoverNewVersion',
      desc: '',
      args: [],
    );
  }

  /// `Already on the latest version`
  String get checkUpdateError {
    return Intl.message(
      'Already on the latest version',
      name: 'checkUpdateError',
      desc: '',
      args: [],
    );
  }

  /// `Download Now`
  String get goDownload {
    return Intl.message('Download Now', name: 'goDownload', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `GeoData`
  String get geoData {
    return Intl.message('GeoData', name: 'geoData', desc: '', args: []);
  }

  /// `External Resources`
  String get externalResources {
    return Intl.message(
      'External Resources',
      name: 'externalResources',
      desc: '',
      args: [],
    );
  }

  /// `Checking...`
  String get checking {
    return Intl.message('Checking...', name: 'checking', desc: '', args: []);
  }

  /// `Country`
  String get country {
    return Intl.message('Country', name: 'country', desc: '', args: []);
  }

  /// `Probe chain`
  String get chainProbeNow {
    return Intl.message(
      'Probe chain',
      name: 'chainProbeNow',
      desc: '',
      args: [],
    );
  }

  /// `Check Failed`
  String get checkError {
    return Intl.message('Check Failed', name: 'checkError', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Replace`
  String get replace {
    return Intl.message('Replace', name: 'replace', desc: '', args: []);
  }

  /// `Replace All`
  String get replaceAll {
    return Intl.message('Replace All', name: 'replaceAll', desc: '', args: []);
  }

  /// `Allow Bypassing VPN`
  String get allowBypass {
    return Intl.message(
      'Allow Bypassing VPN',
      name: 'allowBypass',
      desc: '',
      args: [],
    );
  }

  /// `Allow specific apps to bypass VPN`
  String get allowBypassDesc {
    return Intl.message(
      'Allow specific apps to bypass VPN',
      name: 'allowBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `External Controller`
  String get externalController {
    return Intl.message(
      'External Controller',
      name: 'externalController',
      desc: '',
      args: [],
    );
  }

  /// `Control core via online port`
  String get externalControllerDesc {
    return Intl.message(
      'Control core via online port',
      name: 'externalControllerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Control Secret`
  String get controlSecret {
    return Intl.message(
      'Control Secret',
      name: 'controlSecret',
      desc: '',
      args: [],
    );
  }

  /// `RESTful API access password`
  String get controlSecretDesc {
    return Intl.message(
      'RESTful API access password',
      name: 'controlSecretDesc',
      desc: '',
      args: [],
    );
  }

  /// `Generate`
  String get generateSecret {
    return Intl.message('Generate', name: 'generateSecret', desc: '', args: []);
  }

  /// `Secret copied to clipboard`
  String get secretCopied {
    return Intl.message(
      'Secret copied to clipboard',
      name: 'secretCopied',
      desc: '',
      args: [],
    );
  }

  /// `Enable IPv6 traffic routing`
  String get ipv6Desc {
    return Intl.message(
      'Enable IPv6 traffic routing',
      name: 'ipv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get app {
    return Intl.message('App', name: 'app', desc: '', args: []);
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `Attach HTTP proxy to VpnService`
  String get vpnSystemProxyDesc {
    return Intl.message(
      'Attach HTTP proxy to VpnService',
      name: 'vpnSystemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `HTTP proxy is generally not recommended on non-desktop platforms. Only enable this feature when necessary and you fully understand the implications.`
  String get vpnSystemProxyConfirmDesc {
    return Intl.message(
      'HTTP proxy is generally not recommended on non-desktop platforms. Only enable this feature when necessary and you fully understand the implications.',
      name: 'vpnSystemProxyConfirmDesc',
      desc: '',
      args: [],
    );
  }

  /// `Set system proxy`
  String get systemProxyDesc {
    return Intl.message(
      'Set system proxy',
      name: 'systemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unified Delay`
  String get unifiedDelay {
    return Intl.message(
      'Unified Delay',
      name: 'unifiedDelay',
      desc: '',
      args: [],
    );
  }

  /// `Exclude handshake delays from testing`
  String get unifiedDelayDesc {
    return Intl.message(
      'Exclude handshake delays from testing',
      name: 'unifiedDelayDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP Concurrent`
  String get tcpConcurrent {
    return Intl.message(
      'TCP Concurrent',
      name: 'tcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Allow concurrent TCP connections`
  String get tcpConcurrentDesc {
    return Intl.message(
      'Allow concurrent TCP connections',
      name: 'tcpConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `GEO Low Memory`
  String get geodataLoader {
    return Intl.message(
      'GEO Low Memory',
      name: 'geodataLoader',
      desc: '',
      args: [],
    );
  }

  /// `Use GEO low memory loader`
  String get geodataLoaderDesc {
    return Intl.message(
      'Use GEO low memory loader',
      name: 'geodataLoaderDesc',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get requests {
    return Intl.message('Requests', name: 'requests', desc: '', args: []);
  }

  /// `View recent request logs`
  String get requestsDesc {
    return Intl.message(
      'View recent request logs',
      name: 'requestsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Find Process`
  String get findProcessMode {
    return Intl.message(
      'Find Process',
      name: 'findProcessMode',
      desc: '',
      args: [],
    );
  }

  /// `Init`
  String get init {
    return Intl.message('Init', name: 'init', desc: '', args: []);
  }

  /// `Never Expires`
  String get infiniteTime {
    return Intl.message(
      'Never Expires',
      name: 'infiniteTime',
      desc: '',
      args: [],
    );
  }

  /// `Expiration Time`
  String get expirationTime {
    return Intl.message(
      'Expiration Time',
      name: 'expirationTime',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get connections {
    return Intl.message('Connections', name: 'connections', desc: '', args: []);
  }

  /// `View active connections`
  String get connectionsDesc {
    return Intl.message(
      'View active connections',
      name: 'connectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Local IP`
  String get intranetIP {
    return Intl.message('Local IP', name: 'intranetIP', desc: '', args: []);
  }

  /// `View`
  String get view {
    return Intl.message('View', name: 'view', desc: '', args: []);
  }

  /// `Cut`
  String get cut {
    return Intl.message('Cut', name: 'cut', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `Test URL`
  String get testUrl {
    return Intl.message('Test URL', name: 'testUrl', desc: '', args: []);
  }

  /// `Delay Test`
  String get startTest {
    return Intl.message('Delay Test', name: 'startTest', desc: '', args: []);
  }

  /// `Add Profile`
  String get addProfile {
    return Intl.message('Add Profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Custom URL`
  String get customUrl {
    return Intl.message('Custom URL', name: 'customUrl', desc: '', args: []);
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Hide recent task card`
  String get exclude {
    return Intl.message(
      'Hide recent task card',
      name: 'exclude',
      desc: '',
      args: [],
    );
  }

  /// `Hides only the recent task card. VPN and service notifications stay active. Reopen from the app icon.`
  String get excludeDesc {
    return Intl.message(
      'Hides only the recent task card. VPN and service notifications stay active. Reopen from the app icon.',
      name: 'excludeDesc',
      desc: '',
      args: [],
    );
  }

  /// `1 Column`
  String get oneColumn {
    return Intl.message('1 Column', name: 'oneColumn', desc: '', args: []);
  }

  /// `2 Columns`
  String get twoColumns {
    return Intl.message('2 Columns', name: 'twoColumns', desc: '', args: []);
  }

  /// `3 Columns`
  String get threeColumns {
    return Intl.message('3 Columns', name: 'threeColumns', desc: '', args: []);
  }

  /// `4 Columns`
  String get fourColumns {
    return Intl.message('4 Columns', name: 'fourColumns', desc: '', args: []);
  }

  /// `Standard`
  String get expand {
    return Intl.message('Standard', name: 'expand', desc: '', args: []);
  }

  /// `Compact`
  String get shrink {
    return Intl.message('Compact', name: 'shrink', desc: '', args: []);
  }

  /// `Min`
  String get min {
    return Intl.message('Min', name: 'min', desc: '', args: []);
  }

  /// `Tab`
  String get tab {
    return Intl.message('Tab', name: 'tab', desc: '', args: []);
  }

  /// `List`
  String get list {
    return Intl.message('List', name: 'list', desc: '', args: []);
  }

  /// `Delay`
  String get delay {
    return Intl.message('Delay', name: 'delay', desc: '', args: []);
  }

  /// `Style`
  String get style {
    return Intl.message('Style', name: 'style', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Delay Animation`
  String get delayAnimation {
    return Intl.message(
      'Delay Animation',
      name: 'delayAnimation',
      desc: '',
      args: [],
    );
  }

  /// `Sync animation to other pages`
  String get syncDelayAnimation {
    return Intl.message(
      'Sync animation to other pages',
      name: 'syncDelayAnimation',
      desc: '',
      args: [],
    );
  }

  /// `Customize animation during delay testing`
  String get delayAnimationDesc {
    return Intl.message(
      'Customize animation during delay testing',
      name: 'delayAnimationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Default`
  String get noAnimation {
    return Intl.message('Default', name: 'noAnimation', desc: '', args: []);
  }

  /// `Rotating Circle`
  String get rotatingCircle {
    return Intl.message(
      'Rotating Circle',
      name: 'rotatingCircle',
      desc: '',
      args: [],
    );
  }

  /// `Pulse`
  String get pulse {
    return Intl.message('Pulse', name: 'pulse', desc: '', args: []);
  }

  /// `Spinning Lines`
  String get spinningLines {
    return Intl.message(
      'Spinning Lines',
      name: 'spinningLines',
      desc: '',
      args: [],
    );
  }

  /// `Three In Out`
  String get threeInOut {
    return Intl.message('Three In Out', name: 'threeInOut', desc: '', args: []);
  }

  /// `Three Bounce`
  String get threeBounce {
    return Intl.message(
      'Three Bounce',
      name: 'threeBounce',
      desc: '',
      args: [],
    );
  }

  /// `Circle`
  String get circle {
    return Intl.message('Circle', name: 'circle', desc: '', args: []);
  }

  /// `Fading Circle`
  String get fadingCircle {
    return Intl.message(
      'Fading Circle',
      name: 'fadingCircle',
      desc: '',
      args: [],
    );
  }

  /// `Fading Four`
  String get fadingFour {
    return Intl.message('Fading Four', name: 'fadingFour', desc: '', args: []);
  }

  /// `Wave`
  String get wave {
    return Intl.message('Wave', name: 'wave', desc: '', args: []);
  }

  /// `Double Bounce`
  String get doubleBounce {
    return Intl.message(
      'Double Bounce',
      name: 'doubleBounce',
      desc: '',
      args: [],
    );
  }

  /// `Sort`
  String get sort {
    return Intl.message('Sort', name: 'sort', desc: '', args: []);
  }

  /// `Columns`
  String get columns {
    return Intl.message('Columns', name: 'columns', desc: '', args: []);
  }

  /// `Proxy Settings`
  String get proxiesSetting {
    return Intl.message(
      'Proxy Settings',
      name: 'proxiesSetting',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Group`
  String get proxyGroup {
    return Intl.message('Proxy Group', name: 'proxyGroup', desc: '', args: []);
  }

  /// `Go`
  String get go {
    return Intl.message('Go', name: 'go', desc: '', args: []);
  }

  /// `External Link`
  String get externalLink {
    return Intl.message(
      'External Link',
      name: 'externalLink',
      desc: '',
      args: [],
    );
  }

  /// `Other Contributors (Random Order)`
  String get otherContributors {
    return Intl.message(
      'Other Contributors (Random Order)',
      name: 'otherContributors',
      desc: '',
      args: [],
    );
  }

  /// `Auto-Close Connections`
  String get autoCloseConnections {
    return Intl.message(
      'Auto-Close Connections',
      name: 'autoCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `Close connections when switching nodes`
  String get autoCloseConnectionsDesc {
    return Intl.message(
      'Close connections when switching nodes',
      name: 'autoCloseConnectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Traffic Only`
  String get onlyStatisticsProxy {
    return Intl.message(
      'Proxy Traffic Only',
      name: 'onlyStatisticsProxy',
      desc: '',
      args: [],
    );
  }

  /// `Only record proxy traffic`
  String get onlyStatisticsProxyDesc {
    return Intl.message(
      'Only record proxy traffic',
      name: 'onlyStatisticsProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Pure Black Mode`
  String get pureBlackMode {
    return Intl.message(
      'Pure Black Mode',
      name: 'pureBlackMode',
      desc: '',
      args: [],
    );
  }

  /// `TCP keep-alive interval`
  String get keepAliveIntervalDesc {
    return Intl.message(
      'TCP keep-alive interval',
      name: 'keepAliveIntervalDesc',
      desc: '',
      args: [],
    );
  }

  /// ` entries`
  String get entries {
    return Intl.message(' entries', name: 'entries', desc: '', args: []);
  }

  /// `Local`
  String get local {
    return Intl.message('Local', name: 'local', desc: '', args: []);
  }

  /// `Remote`
  String get remote {
    return Intl.message('Remote', name: 'remote', desc: '', args: []);
  }

  /// `Backup data to WebDAV`
  String get remoteBackupDesc {
    return Intl.message(
      'Backup data to WebDAV',
      name: 'remoteBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore data from WebDAV`
  String get remoteRecoveryDesc {
    return Intl.message(
      'Restore data from WebDAV',
      name: 'remoteRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Backup data locally`
  String get localBackupDesc {
    return Intl.message(
      'Backup data locally',
      name: 'localBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore data from file`
  String get localRecoveryDesc {
    return Intl.message(
      'Restore data from file',
      name: 'localRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get mode {
    return Intl.message('Mode', name: 'mode', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Source`
  String get source {
    return Intl.message('Source', name: 'source', desc: '', args: []);
  }

  /// `All Apps`
  String get allApps {
    return Intl.message('All Apps', name: 'allApps', desc: '', args: []);
  }

  /// `Third-Party Apps Only`
  String get onlyOtherApps {
    return Intl.message(
      'Third-Party Apps Only',
      name: 'onlyOtherApps',
      desc: '',
      args: [],
    );
  }

  /// `Action`
  String get action {
    return Intl.message('Action', name: 'action', desc: '', args: []);
  }

  /// `Smart Select`
  String get intelligentSelected {
    return Intl.message(
      'Smart Select',
      name: 'intelligentSelected',
      desc: '',
      args: [],
    );
  }

  /// `Import from Clipboard`
  String get clipboardImport {
    return Intl.message(
      'Import from Clipboard',
      name: 'clipboardImport',
      desc: '',
      args: [],
    );
  }

  /// `Export to Clipboard`
  String get clipboardExport {
    return Intl.message(
      'Export to Clipboard',
      name: 'clipboardExport',
      desc: '',
      args: [],
    );
  }

  /// `Layout`
  String get layout {
    return Intl.message('Layout', name: 'layout', desc: '', args: []);
  }

  /// `Compact`
  String get tight {
    return Intl.message('Compact', name: 'tight', desc: '', args: []);
  }

  /// `Standard`
  String get standard {
    return Intl.message('Standard', name: 'standard', desc: '', args: []);
  }

  /// `Loose`
  String get loose {
    return Intl.message('Loose', name: 'loose', desc: '', args: []);
  }

  /// `Profile Sorting`
  String get profilesSort {
    return Intl.message(
      'Profile Sorting',
      name: 'profilesSort',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get start {
    return Intl.message('Start', name: 'start', desc: '', args: []);
  }

  /// `No usage data`
  String get noUsageData {
    return Intl.message(
      'No usage data',
      name: 'noUsageData',
      desc: '',
      args: [],
    );
  }

  /// `Local File`
  String get localFile {
    return Intl.message('Local File', name: 'localFile', desc: '', args: []);
  }

  /// `Expired`
  String get expired {
    return Intl.message('Expired', name: 'expired', desc: '', args: []);
  }

  /// `Last edited`
  String get lastEdit {
    return Intl.message('Last edited', name: 'lastEdit', desc: '', args: []);
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Power`
  String get powerSwitch {
    return Intl.message('Power', name: 'powerSwitch', desc: '', args: []);
  }

  /// `Uptime`
  String get runTime {
    return Intl.message('Uptime', name: 'runTime', desc: '', args: []);
  }

  /// `Please add a profile first`
  String get checkOrAddProfile {
    return Intl.message(
      'Please add a profile first',
      name: 'checkOrAddProfile',
      desc: '',
      args: [],
    );
  }

  /// `Service Ready`
  String get serviceReady {
    return Intl.message(
      'Service Ready',
      name: 'serviceReady',
      desc: '',
      args: [],
    );
  }

  /// `App-related settings`
  String get appDesc {
    return Intl.message(
      'App-related settings',
      name: 'appDesc',
      desc: '',
      args: [],
    );
  }

  /// `VPN-related settings`
  String get vpnDesc {
    return Intl.message(
      'VPN-related settings',
      name: 'vpnDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS-related settings`
  String get dnsDesc {
    return Intl.message(
      'DNS-related settings',
      name: 'dnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
  }

  /// `Append hosts to current config`
  String get hostsDesc {
    return Intl.message(
      'Append hosts to current config',
      name: 'hostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restart VPN to apply changes`
  String get vpnTip {
    return Intl.message(
      'Restart VPN to apply changes',
      name: 'vpnTip',
      desc: '',
      args: [],
    );
  }

  /// `Route system traffic via VpnService`
  String get vpnEnableDesc {
    return Intl.message(
      'Route system traffic via VpnService',
      name: 'vpnEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Loopback Unlock`
  String get loopback {
    return Intl.message(
      'Loopback Unlock',
      name: 'loopback',
      desc: '',
      args: [],
    );
  }

  /// `UWP loopback unlocking tool`
  String get loopbackDesc {
    return Intl.message(
      'UWP loopback unlocking tool',
      name: 'loopbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Providers`
  String get providers {
    return Intl.message('Providers', name: 'providers', desc: '', args: []);
  }

  /// `Proxy Providers`
  String get proxyProviders {
    return Intl.message(
      'Proxy Providers',
      name: 'proxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule Providers`
  String get ruleProviders {
    return Intl.message(
      'Rule Providers',
      name: 'ruleProviders',
      desc: '',
      args: [],
    );
  }

  /// `Advanced Settings`
  String get advancedSettings {
    return Intl.message(
      'Advanced Settings',
      name: 'advancedSettings',
      desc: '',
      args: [],
    );
  }

  /// `Node Exclusion`
  String get nodeExclusion {
    return Intl.message(
      'Node Exclusion',
      name: 'nodeExclusion',
      desc: '',
      args: [],
    );
  }

  /// `Match node names, e.g. HK|Hong Kong. Use (?i) for case-insensitive matching; leave blank to show all. Subscription data is preserved.`
  String get nodeExclusionDesc {
    return Intl.message(
      'Match node names, e.g. HK|Hong Kong. Use (?i) for case-insensitive matching; leave blank to show all. Subscription data is preserved.',
      name: 'nodeExclusionDesc',
      desc: '',
      args: [],
    );
  }

  /// `HK|Hong Kong|🇭🇰`
  String get nodeExclusionPlaceholder {
    return Intl.message(
      'HK|Hong Kong|🇭🇰',
      name: 'nodeExclusionPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Please check the format`
  String get formatError {
    return Intl.message(
      'Please check the format',
      name: 'formatError',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get healthCheckTimeout {
    return Intl.message(
      'Timeout',
      name: 'healthCheckTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Node health check timeout`
  String get healthCheckTimeoutDesc {
    return Intl.message(
      'Node health check timeout',
      name: 'healthCheckTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Hide timed-out nodes`
  String get hideTimeoutProxies {
    return Intl.message(
      'Hide timed-out nodes',
      name: 'hideTimeoutProxies',
      desc: '',
      args: [],
    );
  }

  /// `Leave out nodes whose last delay test timed out`
  String get hideTimeoutProxiesDesc {
    return Intl.message(
      'Leave out nodes whose last delay test timed out',
      name: 'hideTimeoutProxiesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Concurrency Limit`
  String get concurrencyLimit {
    return Intl.message(
      'Concurrency Limit',
      name: 'concurrencyLimit',
      desc: '',
      args: [],
    );
  }

  /// `Parallel requests per batch (up to 50). Use 8–16 on slower devices.`
  String get concurrencyLimitDesc {
    return Intl.message(
      'Parallel requests per batch (up to 50). Use 8–16 on slower devices.',
      name: 'concurrencyLimitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not Recommended`
  String get notRecommended {
    return Intl.message(
      'Not Recommended',
      name: 'notRecommended',
      desc: '',
      args: [],
    );
  }

  /// `Override DNS`
  String get overrideDns {
    return Intl.message(
      'Override DNS',
      name: 'overrideDns',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's DNS settings`
  String get overrideDnsDesc {
    return Intl.message(
      'Override profile\'s DNS settings',
      name: 'overrideDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Config`
  String get overrideTestUrl {
    return Intl.message(
      'Override Config',
      name: 'overrideTestUrl',
      desc: '',
      args: [],
    );
  }

  /// `NTP`
  String get ntp {
    return Intl.message('NTP', name: 'ntp', desc: '', args: []);
  }

  /// `Use NTP time service`
  String get ntpDesc {
    return Intl.message(
      'Use NTP time service',
      name: 'ntpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override NTP`
  String get overrideNtp {
    return Intl.message(
      'Override NTP',
      name: 'overrideNtp',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's NTP settings`
  String get overrideNtpDesc {
    return Intl.message(
      'Override profile\'s NTP settings',
      name: 'overrideNtpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get ntpStatus {
    return Intl.message('Status', name: 'ntpStatus', desc: '', args: []);
  }

  /// `Enable NTP time service`
  String get ntpStatusDesc {
    return Intl.message(
      'Enable NTP time service',
      name: 'ntpStatusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Write to System`
  String get writeToSystem {
    return Intl.message(
      'Write to System',
      name: 'writeToSystem',
      desc: '',
      args: [],
    );
  }

  /// `Requires administrator privileges`
  String get writeToSystemDesc {
    return Intl.message(
      'Requires administrator privileges',
      name: 'writeToSystemDesc',
      desc: '',
      args: [],
    );
  }

  /// `Server`
  String get ntpServer {
    return Intl.message('Server', name: 'ntpServer', desc: '', args: []);
  }

  /// `Port`
  String get ntpPort {
    return Intl.message('Port', name: 'ntpPort', desc: '', args: []);
  }

  /// `Update Interval`
  String get ntpInterval {
    return Intl.message(
      'Update Interval',
      name: 'ntpInterval',
      desc: '',
      args: [],
    );
  }

  /// `Sniffer`
  String get sniffer {
    return Intl.message(
      'Sniffer',
      name: 'sniffer',
      desc: 'Fluxora UI: arb/intl_zh_CN.arb:405, arb/intl_zh_TC.arb:402',
      args: [],
    );
  }

  /// `Modify domain sniffer config`
  String get snifferDesc {
    return Intl.message(
      'Modify domain sniffer config',
      name: 'snifferDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Sniffer`
  String get overrideSniffer {
    return Intl.message(
      'Override Sniffer',
      name: 'overrideSniffer',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's Sniffer settings`
  String get overrideSnifferDesc {
    return Intl.message(
      'Override profile\'s Sniffer settings',
      name: 'overrideSnifferDesc',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get snifferStatus {
    return Intl.message('Status', name: 'snifferStatus', desc: '', args: []);
  }

  /// `Enable Sniffer service`
  String get snifferStatusDesc {
    return Intl.message(
      'Enable Sniffer service',
      name: 'snifferStatusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force DNS Mapping`
  String get forceDnsMapping {
    return Intl.message(
      'Force DNS Mapping',
      name: 'forceDnsMapping',
      desc: 'Fluxora UI: arb/intl_ru.arb:407',
      args: [],
    );
  }

  /// `Force mapping DNS results to connections`
  String get forceDnsMappingDesc {
    return Intl.message(
      'Force mapping DNS results to connections',
      name: 'forceDnsMappingDesc',
      desc: 'Fluxora UI: arb/intl_ru.arb:408',
      args: [],
    );
  }

  /// `Parse Pure IP`
  String get parsePureIp {
    return Intl.message(
      'Parse Pure IP',
      name: 'parsePureIp',
      desc: '',
      args: [],
    );
  }

  /// `Parse pure IP connections`
  String get parsePureIpDesc {
    return Intl.message(
      'Parse pure IP connections',
      name: 'parsePureIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Destination`
  String get overrideDestination {
    return Intl.message(
      'Override Destination',
      name: 'overrideDestination',
      desc: '',
      args: [],
    );
  }

  /// `Override destination with sniffed result`
  String get overrideDestinationDesc {
    return Intl.message(
      'Override destination with sniffed result',
      name: 'overrideDestinationDesc',
      desc: '',
      args: [],
    );
  }

  /// `HTTP Port Sniffing`
  String get httpPortSniffer {
    return Intl.message(
      'HTTP Port Sniffing',
      name: 'httpPortSniffer',
      desc: '',
      args: [],
    );
  }

  /// `TLS Port Sniffing`
  String get tlsPortSniffer {
    return Intl.message(
      'TLS Port Sniffing',
      name: 'tlsPortSniffer',
      desc: '',
      args: [],
    );
  }

  /// `QUIC Port Sniffing`
  String get quicPortSniffer {
    return Intl.message(
      'QUIC Port Sniffing',
      name: 'quicPortSniffer',
      desc: '',
      args: [],
    );
  }

  /// `Force Sniff Domain`
  String get forceDomain {
    return Intl.message(
      'Force Sniff Domain',
      name: 'forceDomain',
      desc: '',
      args: [],
    );
  }

  /// `Skip Domain`
  String get skipDomain {
    return Intl.message('Skip Domain', name: 'skipDomain', desc: '', args: []);
  }

  /// `Skip Source IP`
  String get skipSrcAddress {
    return Intl.message(
      'Skip Source IP',
      name: 'skipSrcAddress',
      desc: '',
      args: [],
    );
  }

  /// `Skip Destination IP`
  String get skipDstAddress {
    return Intl.message(
      'Skip Destination IP',
      name: 'skipDstAddress',
      desc: '',
      args: [],
    );
  }

  /// `Ports`
  String get snifferPorts {
    return Intl.message('Ports', name: 'snifferPorts', desc: '', args: []);
  }

  /// `e.g.: 80, 8080-8880`
  String get snifferPortsHint {
    return Intl.message(
      'e.g.: 80, 8080-8880',
      name: 'snifferPortsHint',
      desc: '',
      args: [],
    );
  }

  /// `One domain per line`
  String get snifferDomainHint {
    return Intl.message(
      'One domain per line',
      name: 'snifferDomainHint',
      desc: '',
      args: [],
    );
  }

  /// `One address per line`
  String get snifferAddressHint {
    return Intl.message(
      'One address per line',
      name: 'snifferAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Tunnel`
  String get tunnel {
    return Intl.message(
      'Tunnel',
      name: 'tunnel',
      desc: 'Fluxora UI: arb/intl_zh_CN.arb:428, arb/intl_zh_TC.arb:425',
      args: [],
    );
  }

  /// `Use traffic forwarding tunnel`
  String get tunnelDesc {
    return Intl.message(
      'Use traffic forwarding tunnel',
      name: 'tunnelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Tunnel`
  String get overrideTunnel {
    return Intl.message(
      'Override Tunnel',
      name: 'overrideTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's Tunnel settings`
  String get overrideTunnelDesc {
    return Intl.message(
      'Override profile\'s Tunnel settings',
      name: 'overrideTunnelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Forwarding List`
  String get tunnelList {
    return Intl.message(
      'Forwarding List',
      name: 'tunnelList',
      desc: '',
      args: [],
    );
  }

  /// `Add Forwarding`
  String get addTunnel {
    return Intl.message(
      'Add Forwarding',
      name: 'addTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Edit Forwarding`
  String get editTunnel {
    return Intl.message(
      'Edit Forwarding',
      name: 'editTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Delete Forwarding`
  String get deleteTunnel {
    return Intl.message(
      'Delete Forwarding',
      name: 'deleteTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Network Protocol`
  String get tunnelNetwork {
    return Intl.message(
      'Network Protocol',
      name: 'tunnelNetwork',
      desc: '',
      args: [],
    );
  }

  /// `e.g.: tcp, udp`
  String get tunnelNetworkHint {
    return Intl.message(
      'e.g.: tcp, udp',
      name: 'tunnelNetworkHint',
      desc: '',
      args: [],
    );
  }

  /// `Listen Address`
  String get tunnelAddress {
    return Intl.message(
      'Listen Address',
      name: 'tunnelAddress',
      desc: '',
      args: [],
    );
  }

  /// `e.g.: 127.0.0.1:6553`
  String get tunnelAddressHint {
    return Intl.message(
      'e.g.: 127.0.0.1:6553',
      name: 'tunnelAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Target Address`
  String get tunnelTarget {
    return Intl.message(
      'Target Address',
      name: 'tunnelTarget',
      desc: '',
      args: [],
    );
  }

  /// `e.g.: 114.114.114.114:53`
  String get tunnelTargetHint {
    return Intl.message(
      'e.g.: 114.114.114.114:53',
      name: 'tunnelTargetHint',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Name`
  String get tunnelProxy {
    return Intl.message('Proxy Name', name: 'tunnelProxy', desc: '', args: []);
  }

  /// `e.g.: proxy (optional)`
  String get tunnelProxyHint {
    return Intl.message(
      'e.g.: proxy (optional)',
      name: 'tunnelProxyHint',
      desc: '',
      args: [],
    );
  }

  /// `Experimental`
  String get experimental {
    return Intl.message(
      'Experimental',
      name: 'experimental',
      desc: 'Fluxora UI: arb/intl_zh_CN.arb:444, arb/intl_zh_TC.arb:441',
      args: [],
    );
  }

  /// `Use with caution`
  String get experimentalDesc {
    return Intl.message(
      'Use with caution',
      name: 'experimentalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Experimental`
  String get overrideExperimental {
    return Intl.message(
      'Override Experimental',
      name: 'overrideExperimental',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's Experimental settings`
  String get overrideExperimentalDesc {
    return Intl.message(
      'Override profile\'s Experimental settings',
      name: 'overrideExperimentalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC GSO`
  String get quicGoDisableGso {
    return Intl.message(
      'Disable QUIC GSO',
      name: 'quicGoDisableGso',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC Generic Segmentation Offload`
  String get quicGoDisableGsoDesc {
    return Intl.message(
      'Disable QUIC Generic Segmentation Offload',
      name: 'quicGoDisableGsoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC ECN`
  String get quicGoDisableEcn {
    return Intl.message(
      'Disable QUIC ECN',
      name: 'quicGoDisableEcn',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC Explicit Congestion Notification`
  String get quicGoDisableEcnDesc {
    return Intl.message(
      'Disable QUIC Explicit Congestion Notification',
      name: 'quicGoDisableEcnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enable Dialer IP4P Conversion`
  String get dialerIp4pConvert {
    return Intl.message(
      'Enable Dialer IP4P Conversion',
      name: 'dialerIp4pConvert',
      desc: '',
      args: [],
    );
  }

  /// `Enable dialer IP4P address conversion feature`
  String get dialerIp4pConvertDesc {
    return Intl.message(
      'Enable dialer IP4P address conversion feature',
      name: 'dialerIp4pConvertDesc',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `Uses system DNS when disabled`
  String get statusDesc {
    return Intl.message(
      'Uses system DNS when disabled',
      name: 'statusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Prioritize DoH HTTP/3`
  String get preferH3Desc {
    return Intl.message(
      'Prioritize DoH HTTP/3',
      name: 'preferH3Desc',
      desc: '',
      args: [],
    );
  }

  /// `Cache Algorithm`
  String get cacheAlgorithm {
    return Intl.message(
      'Cache Algorithm',
      name: 'cacheAlgorithm',
      desc: '',
      args: [],
    );
  }

  /// `Respect Rules`
  String get respectRules {
    return Intl.message(
      'Respect Rules',
      name: 'respectRules',
      desc: '',
      args: [],
    );
  }

  /// `DNS connections follow Rules`
  String get respectRulesDesc {
    return Intl.message(
      'DNS connections follow Rules',
      name: 'respectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS Mode`
  String get dnsMode {
    return Intl.message('DNS Mode', name: 'dnsMode', desc: '', args: []);
  }

  /// `FakeIP Range`
  String get fakeipRange {
    return Intl.message(
      'FakeIP Range',
      name: 'fakeipRange',
      desc: '',
      args: [],
    );
  }

  /// `FakeIPv6 Range`
  String get fakeipRangeV6 {
    return Intl.message(
      'FakeIPv6 Range',
      name: 'fakeipRangeV6',
      desc: '',
      args: [],
    );
  }

  /// `FakeIP Filter Mode`
  String get fakeIpFilterMode {
    return Intl.message(
      'FakeIP Filter Mode',
      name: 'fakeIpFilterMode',
      desc: '',
      args: [],
    );
  }

  /// `Specify FakeIP filter mode`
  String get fakeIpFilterModeDesc {
    return Intl.message(
      'Specify FakeIP filter mode',
      name: 'fakeIpFilterModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist`
  String get blacklist {
    return Intl.message('Blacklist', name: 'blacklist', desc: '', args: []);
  }

  /// `Whitelist`
  String get whitelist {
    return Intl.message('Whitelist', name: 'whitelist', desc: '', args: []);
  }

  /// `FakeIP Filter`
  String get fakeipFilter {
    return Intl.message(
      'FakeIP Filter',
      name: 'fakeipFilter',
      desc: '',
      args: [],
    );
  }

  /// `FakeIP TTL`
  String get fakeipTtl {
    return Intl.message('FakeIP TTL', name: 'fakeipTtl', desc: '', args: []);
  }

  /// `Default Nameserver`
  String get defaultNameserver {
    return Intl.message(
      'Default Nameserver',
      name: 'defaultNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Used to resolve DNS servers`
  String get defaultNameserverDesc {
    return Intl.message(
      'Used to resolve DNS servers',
      name: 'defaultNameserverDesc',
      desc: 'Fluxora UI: arb/intl_ko.arb:466, arb/intl_fa.arb:466',
      args: [],
    );
  }

  /// `Nameserver`
  String get nameserver {
    return Intl.message('Nameserver', name: 'nameserver', desc: '', args: []);
  }

  /// `Used to resolve domains`
  String get nameserverDesc {
    return Intl.message(
      'Used to resolve domains',
      name: 'nameserverDesc',
      desc: 'Fluxora UI: arb/intl_ko.arb:468, arb/intl_fa.arb:468',
      args: [],
    );
  }

  /// `Use Hosts`
  String get useHosts {
    return Intl.message('Use Hosts', name: 'useHosts', desc: '', args: []);
  }

  /// `Use System Hosts`
  String get useSystemHosts {
    return Intl.message(
      'Use System Hosts',
      name: 'useSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver Policy`
  String get nameserverPolicy {
    return Intl.message(
      'Nameserver Policy',
      name: 'nameserverPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Specify domain-specific nameservers`
  String get nameserverPolicyDesc {
    return Intl.message(
      'Specify domain-specific nameservers',
      name: 'nameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Nameserver`
  String get proxyNameserver {
    return Intl.message(
      'Proxy Nameserver',
      name: 'proxyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Used to resolve proxy nodes`
  String get proxyNameserverDesc {
    return Intl.message(
      'Used to resolve proxy nodes',
      name: 'proxyNameserverDesc',
      desc: 'Fluxora UI: arb/intl_ko.arb:474, arb/intl_fa.arb:474',
      args: [],
    );
  }

  /// `Direct Nameserver`
  String get directNameserver {
    return Intl.message(
      'Direct Nameserver',
      name: 'directNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Used to resolve direct domains`
  String get directNameserverDesc {
    return Intl.message(
      'Used to resolve direct domains',
      name: 'directNameserverDesc',
      desc: 'Fluxora UI: arb/intl_ko.arb:476, arb/intl_fa.arb:476',
      args: [],
    );
  }

  /// `Direct DNS Follows Policy`
  String get directNameserverFollowPolicy {
    return Intl.message(
      'Direct DNS Follows Policy',
      name: 'directNameserverFollowPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Fallback`
  String get fallback {
    return Intl.message('Fallback', name: 'fallback', desc: '', args: []);
  }

  /// `Usually offshore DNS`
  String get fallbackDesc {
    return Intl.message(
      'Usually offshore DNS',
      name: 'fallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fallback Filter`
  String get fallbackFilter {
    return Intl.message(
      'Fallback Filter',
      name: 'fallbackFilter',
      desc: '',
      args: [],
    );
  }

  /// `Fallback Concurrent`
  String get fallbackConcurrent {
    return Intl.message(
      'Fallback Concurrent',
      name: 'fallbackConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Query default DNS and Fallback synchronously`
  String get fallbackConcurrentDesc {
    return Intl.message(
      'Query default DNS and Fallback synchronously',
      name: 'fallbackConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `GeoIP Code`
  String get geoipCode {
    return Intl.message('GeoIP Code', name: 'geoipCode', desc: '', args: []);
  }

  /// `IP/CIDR`
  String get ipcidr {
    return Intl.message('IP/CIDR', name: 'ipcidr', desc: '', args: []);
  }

  /// `Domain`
  String get domainName {
    return Intl.message('Domain', name: 'domainName', desc: '', args: []);
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Show/Hide`
  String get action_view {
    return Intl.message('Show/Hide', name: 'action_view', desc: '', args: []);
  }

  /// `Start/Stop`
  String get action_start {
    return Intl.message('Start/Stop', name: 'action_start', desc: '', args: []);
  }

  /// `Switch Mode`
  String get action_mode {
    return Intl.message('Switch Mode', name: 'action_mode', desc: '', args: []);
  }

  /// `System Proxy`
  String get action_proxy {
    return Intl.message(
      'System Proxy',
      name: 'action_proxy',
      desc: '',
      args: [],
    );
  }

  /// `TUN`
  String get action_tun {
    return Intl.message('TUN', name: 'action_tun', desc: '', args: []);
  }

  /// `Disclaimer`
  String get disclaimer {
    return Intl.message('Disclaimer', name: 'disclaimer', desc: '', args: []);
  }

  /// `This free open-source software is for non-commercial learning and personal use only. Proxy services are independent of this software. By agreeing, you acknowledge this; otherwise, please exit.`
  String get disclaimerDesc {
    return Intl.message(
      'This free open-source software is for non-commercial learning and personal use only. Proxy services are independent of this software. By agreeing, you acknowledge this; otherwise, please exit.',
      name: 'disclaimerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Agree`
  String get agree {
    return Intl.message('Agree', name: 'agree', desc: '', args: []);
  }

  /// `Hotkey Management`
  String get hotkeyManagement {
    return Intl.message(
      'Hotkey Management',
      name: 'hotkeyManagement',
      desc: '',
      args: [],
    );
  }

  /// `Control app via keyboard`
  String get hotkeyManagementDesc {
    return Intl.message(
      'Control app via keyboard',
      name: 'hotkeyManagementDesc',
      desc: '',
      args: [],
    );
  }

  /// `Press a key`
  String get pressKeyboard {
    return Intl.message(
      'Press a key',
      name: 'pressKeyboard',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid hotkey`
  String get inputCorrectHotkey {
    return Intl.message(
      'Enter a valid hotkey',
      name: 'inputCorrectHotkey',
      desc: '',
      args: [],
    );
  }

  /// `Hotkey Conflict`
  String get hotkeyConflict {
    return Intl.message(
      'Hotkey Conflict',
      name: 'hotkeyConflict',
      desc: '',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `No Hotkeys`
  String get noHotKey {
    return Intl.message('No Hotkeys', name: 'noHotKey', desc: '', args: []);
  }

  /// `No Network`
  String get noNetwork {
    return Intl.message('No Network', name: 'noNetwork', desc: '', args: []);
  }

  /// `Allow IPv6 inbound`
  String get ipv6InboundDesc {
    return Intl.message(
      'Allow IPv6 inbound',
      name: 'ipv6InboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Export Logs`
  String get exportLogs {
    return Intl.message('Export Logs', name: 'exportLogs', desc: '', args: []);
  }

  /// `Export Successful`
  String get exportSuccess {
    return Intl.message(
      'Export Successful',
      name: 'exportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Icon Style`
  String get iconStyle {
    return Intl.message('Icon Style', name: 'iconStyle', desc: '', args: []);
  }

  /// `Icon Only`
  String get onlyIcon {
    return Intl.message('Icon Only', name: 'onlyIcon', desc: '', args: []);
  }

  /// `No Icon`
  String get noIcon {
    return Intl.message('No Icon', name: 'noIcon', desc: '', args: []);
  }

  /// `Stack Mode`
  String get stackMode {
    return Intl.message('Stack Mode', name: 'stackMode', desc: '', args: []);
  }

  /// `Strict Route`
  String get strictRoute {
    return Intl.message(
      'Strict Route',
      name: 'strictRoute',
      desc: '',
      args: [],
    );
  }

  /// `Use TUN strict routing mode`
  String get strictRouteDesc {
    return Intl.message(
      'Use TUN strict routing mode',
      name: 'strictRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `ICMP Forwarding`
  String get icmpForwarding {
    return Intl.message(
      'ICMP Forwarding',
      name: 'icmpForwarding',
      desc: '',
      args: [],
    );
  }

  /// `Enable ICMP Ping`
  String get icmpForwardingDesc {
    return Intl.message(
      'Enable ICMP Ping',
      name: 'icmpForwardingDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS Hijack`
  String get dnsHijack {
    return Intl.message('DNS Hijack', name: 'dnsHijack', desc: '', args: []);
  }

  /// `Redirect DNS queries to internal DNS module`
  String get dnsHijackDesc {
    return Intl.message(
      'Redirect DNS queries to internal DNS module',
      name: 'dnsHijackDesc',
      desc: '',
      args: [],
    );
  }

  /// `NAT Enhancement`
  String get endpointIndependentNat {
    return Intl.message(
      'NAT Enhancement',
      name: 'endpointIndependentNat',
      desc: '',
      args: [],
    );
  }

  /// `Optimize UDP/P2P application experience`
  String get endpointIndependentNatDesc {
    return Intl.message(
      'Optimize UDP/P2P application experience',
      name: 'endpointIndependentNatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enabling Endpoint-Independent NAT feature may slightly degrade performance. It is recommended to enable it only if necessary and you are familiar with it.`
  String get endpointIndependentNatConfirmDesc {
    return Intl.message(
      'Enabling Endpoint-Independent NAT feature may slightly degrade performance. It is recommended to enable it only if necessary and you are familiar with it.',
      name: 'endpointIndependentNatConfirmDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network`
  String get network {
    return Intl.message('Network', name: 'network', desc: '', args: []);
  }

  /// `Modify network-related settings`
  String get networkDesc {
    return Intl.message(
      'Modify network-related settings',
      name: 'networkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Bypass Domain`
  String get bypassDomain {
    return Intl.message(
      'Bypass Domain',
      name: 'bypassDomain',
      desc: '',
      args: [],
    );
  }

  /// `Active only when System Proxy is on`
  String get bypassDomainDesc {
    return Intl.message(
      'Active only when System Proxy is on',
      name: 'bypassDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to reset?`
  String get resetTip {
    return Intl.message(
      'Are you sure you want to reset?',
      name: 'resetTip',
      desc: '',
      args: [],
    );
  }

  /// `Restart core`
  String get restartCore {
    return Intl.message(
      'Restart core',
      name: 'restartCore',
      desc: '',
      args: [],
    );
  }

  /// `Stable`
  String get checkUpdateStable {
    return Intl.message(
      'Stable',
      name: 'checkUpdateStable',
      desc: '',
      args: [],
    );
  }

  /// `Preview`
  String get checkUpdatePrerelease {
    return Intl.message(
      'Preview',
      name: 'checkUpdatePrerelease',
      desc: '',
      args: [],
    );
  }

  /// `Telegram channel`
  String get telegramChannel {
    return Intl.message(
      'Telegram channel',
      name: 'telegramChannel',
      desc: '',
      args: [],
    );
  }

  /// `Official community`
  String get officialCommunity {
    return Intl.message(
      'Official community',
      name: 'officialCommunity',
      desc: '',
      args: [],
    );
  }

  /// `Switch`
  String get switchProxy {
    return Intl.message('Switch', name: 'switchProxy', desc: '', args: []);
  }

  /// `Timeout`
  String get timeoutLabel {
    return Intl.message('Timeout', name: 'timeoutLabel', desc: '', args: []);
  }

  /// `Telegram group`
  String get telegramGroup {
    return Intl.message(
      'Telegram group',
      name: 'telegramGroup',
      desc: '',
      args: [],
    );
  }

  /// `Port {from} is in use; using {to} for this session`
  String portFallbackNotice(Object from, Object to) {
    return Intl.message(
      'Port $from is in use; using $to for this session',
      name: 'portFallbackNotice',
      desc: '',
      args: [from, to],
    );
  }

  /// `Manually restart the core?`
  String get restartCoreDesc {
    return Intl.message(
      'Manually restart the core?',
      name: 'restartCoreDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restart the core? Active connections will briefly drop.`
  String get restartCoreTip {
    return Intl.message(
      'Restart the core? Active connections will briefly drop.',
      name: 'restartCoreTip',
      desc: '',
      args: [],
    );
  }

  /// `Title colour`
  String get titleColor {
    return Intl.message('Title colour', name: 'titleColor', desc: '', args: []);
  }

  /// `RegExp`
  String get regExp {
    return Intl.message('RegExp', name: 'regExp', desc: '', args: []);
  }

  /// `Icon`
  String get icon {
    return Intl.message('Icon', name: 'icon', desc: '', args: []);
  }

  /// `Icon Configuration`
  String get iconConfiguration {
    return Intl.message(
      'Icon Configuration',
      name: 'iconConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Reset Icon Cache`
  String get resetIconCache {
    return Intl.message(
      'Reset Icon Cache',
      name: 'resetIconCache',
      desc: '',
      args: [],
    );
  }

  /// `Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.`
  String get resetIconCacheDesc {
    return Intl.message(
      'Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.',
      name: 'resetIconCacheDesc',
      desc: '',
      args: [],
    );
  }

  /// `No Data`
  String get noData {
    return Intl.message('No Data', name: 'noData', desc: '', args: []);
  }

  /// `Admin Auto-Launch`
  String get adminAutoLaunch {
    return Intl.message(
      'Admin Auto-Launch',
      name: 'adminAutoLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Auto-start with admin privileges`
  String get adminAutoLaunchDesc {
    return Intl.message(
      'Auto-start with admin privileges',
      name: 'adminAutoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Font`
  String get fontFamily {
    return Intl.message('Font', name: 'fontFamily', desc: '', args: []);
  }

  /// `System Font`
  String get systemFont {
    return Intl.message('System Font', name: 'systemFont', desc: '', args: []);
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `System`
  String get system {
    return Intl.message('System', name: 'system', desc: '', args: []);
  }

  /// `Bypass Private Network`
  String get bypassPrivateRoute {
    return Intl.message(
      'Bypass Private Network',
      name: 'bypassPrivateRoute',
      desc: '',
      args: [],
    );
  }

  /// `Automatically bypass private network IP addresses`
  String get bypassPrivateRouteDesc {
    return Intl.message(
      'Automatically bypass private network IP addresses',
      name: 'bypassPrivateRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the admin password`
  String get pleaseInputAdminPassword {
    return Intl.message(
      'Please enter the admin password',
      name: 'pleaseInputAdminPassword',
      desc: '',
      args: [],
    );
  }

  /// `Copy Environment Variable`
  String get copyEnvVar {
    return Intl.message(
      'Copy Environment Variable',
      name: 'copyEnvVar',
      desc: '',
      args: [],
    );
  }

  /// `Memory`
  String get memoryInfo {
    return Intl.message('Memory', name: 'memoryInfo', desc: '', args: []);
  }

  /// `The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.`
  String get memoryInfoDesc {
    return Intl.message(
      'The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.',
      name: 'memoryInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `File modified. Save changes?`
  String get fileIsUpdate {
    return Intl.message(
      'File modified. Save changes?',
      name: 'fileIsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Profile modified. Disable auto-update?`
  String get profileHasUpdate {
    return Intl.message(
      'Profile modified. Disable auto-update?',
      name: 'profileHasUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Cache modifications?`
  String get hasCacheChange {
    return Intl.message(
      'Cache modifications?',
      name: 'hasCacheChange',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get navConnections {
    return Intl.message('Active', name: 'navConnections', desc: '', args: []);
  }

  /// `More`
  String get navTools {
    return Intl.message('More', name: 'navTools', desc: '', args: []);
  }

  /// `Copy Successful`
  String get copySuccess {
    return Intl.message(
      'Copy Successful',
      name: 'copySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Copied package name`
  String get copiedPackageName {
    return Intl.message(
      'Copied package name',
      name: 'copiedPackageName',
      desc: '',
      args: [],
    );
  }

  /// `Success`
  String get success {
    return Intl.message(
      'Success',
      name: 'success',
      desc: 'Fluxora UI: arb/intl_zh_CN.arb:566, arb/intl_zh_TC.arb:563',
      args: [],
    );
  }

  /// `Copy Link`
  String get copyLink {
    return Intl.message('Copy Link', name: 'copyLink', desc: '', args: []);
  }

  /// `Export File`
  String get exportFile {
    return Intl.message('Export File', name: 'exportFile', desc: '', args: []);
  }

  /// `Cache corrupted. Clear it?`
  String get cacheCorrupt {
    return Intl.message(
      'Cache corrupted. Clear it?',
      name: 'cacheCorrupt',
      desc: '',
      args: [],
    );
  }

  /// `Third-party API result (for reference only)`
  String get detectionTip {
    return Intl.message(
      'Third-party API result (for reference only)',
      name: 'detectionTip',
      desc: '',
      args: [],
    );
  }

  /// `Toggle Display`
  String get ipClickBehavior {
    return Intl.message(
      'Toggle Display',
      name: 'ipClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Hide IP Display`
  String get ipPrivacyProtection {
    return Intl.message(
      'Hide IP Display',
      name: 'ipPrivacyProtection',
      desc: '',
      args: [],
    );
  }

  /// `Refresh IP`
  String get manualRefreshIp {
    return Intl.message(
      'Refresh IP',
      name: 'manualRefreshIp',
      desc: '',
      args: [],
    );
  }

  /// `Please try manual refresh`
  String get tryManualRefresh {
    return Intl.message(
      'Please try manual refresh',
      name: 'tryManualRefresh',
      desc: '',
      args: [],
    );
  }

  /// `Refresh App List`
  String get refreshAppList {
    return Intl.message(
      'Refresh App List',
      name: 'refreshAppList',
      desc: '',
      args: [],
    );
  }

  /// `Refresh the app list?`
  String get refreshAppListConfirm {
    return Intl.message(
      'Refresh the app list?',
      name: 'refreshAppListConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Get Domestic IP`
  String get switchToDomesticIp {
    return Intl.message(
      'Get Domestic IP',
      name: 'switchToDomesticIp',
      desc: '',
      args: [],
    );
  }

  /// `Listen`
  String get listen {
    return Intl.message('Listen', name: 'listen', desc: '', args: []);
  }

  /// `Undo`
  String get undo {
    return Intl.message('Undo', name: 'undo', desc: '', args: []);
  }

  /// `Redo`
  String get redo {
    return Intl.message('Redo', name: 'redo', desc: '', args: []);
  }

  /// `None`
  String get none {
    return Intl.message('None', name: 'none', desc: '', args: []);
  }

  /// `Core Configuration`
  String get basicConfig {
    return Intl.message(
      'Core Configuration',
      name: 'basicConfig',
      desc: '',
      args: [],
    );
  }

  /// `Global core settings`
  String get basicConfigDesc {
    return Intl.message(
      'Global core settings',
      name: 'basicConfigDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count} items selected`
  String selectedCountTitle(Object count) {
    return Intl.message(
      '$count items selected',
      name: 'selectedCountTitle',
      desc: '',
      args: [count],
    );
  }

  /// `Add Rule`
  String get addRule {
    return Intl.message('Add Rule', name: 'addRule', desc: '', args: []);
  }

  /// `Rule Name`
  String get ruleName {
    return Intl.message('Rule Name', name: 'ruleName', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Sub Rule`
  String get subRule {
    return Intl.message('Sub Rule', name: 'subRule', desc: '', args: []);
  }

  /// `Rule Target`
  String get ruleTarget {
    return Intl.message('Rule Target', name: 'ruleTarget', desc: '', args: []);
  }

  /// `Source IP`
  String get sourceIp {
    return Intl.message('Source IP', name: 'sourceIp', desc: '', args: []);
  }

  /// `No Resolve`
  String get noResolve {
    return Intl.message('No Resolve', name: 'noResolve', desc: '', args: []);
  }

  /// `Original Rules`
  String get getOriginRules {
    return Intl.message(
      'Original Rules',
      name: 'getOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Override Original Rules`
  String get overrideOriginRules {
    return Intl.message(
      'Override Original Rules',
      name: 'overrideOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Append to Original Rules`
  String get addedOriginRules {
    return Intl.message(
      'Append to Original Rules',
      name: 'addedOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Enable Override`
  String get enableOverride {
    return Intl.message(
      'Enable Override',
      name: 'enableOverride',
      desc: '',
      args: [],
    );
  }

  /// `Save changes?`
  String get saveChanges {
    return Intl.message(
      'Save changes?',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Modify global settings`
  String get generalDesc {
    return Intl.message(
      'Modify global settings',
      name: 'generalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enable process matching`
  String get findProcessModeDesc {
    return Intl.message(
      'Enable process matching',
      name: 'findProcessModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Haptic Feedback`
  String get navBarHapticFeedback {
    return Intl.message(
      'Haptic Feedback',
      name: 'navBarHapticFeedback',
      desc: '',
      args: [],
    );
  }

  /// `Vibrate on navigation tab switch`
  String get navBarHapticFeedbackDesc {
    return Intl.message(
      'Vibrate on navigation tab switch',
      name: 'navBarHapticFeedbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to save?`
  String get saveTip {
    return Intl.message(
      'Are you sure you want to save?',
      name: 'saveTip',
      desc: '',
      args: [],
    );
  }

  /// `Color Schemes`
  String get colorSchemes {
    return Intl.message(
      'Color Schemes',
      name: 'colorSchemes',
      desc: '',
      args: [],
    );
  }

  /// `Palette`
  String get palette {
    return Intl.message('Palette', name: 'palette', desc: '', args: []);
  }

  /// `Tonal Spot`
  String get tonalSpotScheme {
    return Intl.message(
      'Tonal Spot',
      name: 'tonalSpotScheme',
      desc: '',
      args: [],
    );
  }

  /// `Fidelity`
  String get fidelityScheme {
    return Intl.message('Fidelity', name: 'fidelityScheme', desc: '', args: []);
  }

  /// `Monochrome`
  String get monochromeScheme {
    return Intl.message(
      'Monochrome',
      name: 'monochromeScheme',
      desc: '',
      args: [],
    );
  }

  /// `Neutral`
  String get neutralScheme {
    return Intl.message('Neutral', name: 'neutralScheme', desc: '', args: []);
  }

  /// `Vibrant`
  String get vibrantScheme {
    return Intl.message('Vibrant', name: 'vibrantScheme', desc: '', args: []);
  }

  /// `Expressive`
  String get expressiveScheme {
    return Intl.message(
      'Expressive',
      name: 'expressiveScheme',
      desc: '',
      args: [],
    );
  }

  /// `Content`
  String get contentScheme {
    return Intl.message('Content', name: 'contentScheme', desc: '', args: []);
  }

  /// `Rainbow`
  String get rainbowScheme {
    return Intl.message('Rainbow', name: 'rainbowScheme', desc: '', args: []);
  }

  /// `Fruit Salad`
  String get fruitSaladScheme {
    return Intl.message(
      'Fruit Salad',
      name: 'fruitSaladScheme',
      desc: '',
      args: [],
    );
  }

  /// `Developer Mode`
  String get developerMode {
    return Intl.message(
      'Developer Mode',
      name: 'developerMode',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode is enabled.`
  String get developerModeEnableTip {
    return Intl.message(
      'Developer mode is enabled.',
      name: 'developerModeEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Message Test`
  String get messageTest {
    return Intl.message(
      'Message Test',
      name: 'messageTest',
      desc: '',
      args: [],
    );
  }

  /// `This is a message.`
  String get messageTestTip {
    return Intl.message(
      'This is a message.',
      name: 'messageTestTip',
      desc: '',
      args: [],
    );
  }

  /// `Crash Test`
  String get crashTest {
    return Intl.message('Crash Test', name: 'crashTest', desc: '', args: []);
  }

  /// `Clear Data`
  String get clearData {
    return Intl.message('Clear Data', name: 'clearData', desc: '', args: []);
  }

  /// `Dangerous Operation`
  String get clearDataTipTitle {
    return Intl.message(
      'Dangerous Operation',
      name: 'clearDataTipTitle',
      desc: '',
      args: [],
    );
  }

  /// `This operation will reset the application. Please make backups. Are you sure you want to continue?`
  String get clearDataTipDesc {
    return Intl.message(
      'This operation will reset the application. Please make backups. Are you sure you want to continue?',
      name: 'clearDataTipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Text Scaling`
  String get textScale {
    return Intl.message('Text Scaling', name: 'textScale', desc: '', args: []);
  }

  /// `Invert Tray Icon`
  String get trayIconInvert {
    return Intl.message(
      'Invert Tray Icon',
      name: 'trayIconInvert',
      desc: '',
      args: [],
    );
  }

  /// `Invert the current tray icon color`
  String get trayIconInvertDesc {
    return Intl.message(
      'Invert the current tray icon color',
      name: 'trayIconInvertDesc',
      desc: '',
      args: [],
    );
  }

  /// `Dark Icon`
  String get darkIcon {
    return Intl.message('Dark Icon', name: 'darkIcon', desc: '', args: []);
  }

  /// `Manually switch dark app icon`
  String get darkIconDesc {
    return Intl.message(
      'Manually switch dark app icon',
      name: 'darkIconDesc',
      desc: '',
      args: [],
    );
  }

  /// `Font Fix`
  String get harmonyFont {
    return Intl.message('Font Fix', name: 'harmonyFont', desc: '', args: []);
  }

  /// `Use built-in font to fix display issues`
  String get harmonyFontDesc {
    return Intl.message(
      'Use built-in font to fix display issues',
      name: 'harmonyFontDesc',
      desc: '',
      args: [],
    );
  }

  /// `Internet`
  String get internet {
    return Intl.message('Internet', name: 'internet', desc: '', args: []);
  }

  /// `System App`
  String get systemApp {
    return Intl.message('System App', name: 'systemApp', desc: '', args: []);
  }

  /// `No Network App`
  String get noNetworkApp {
    return Intl.message(
      'No Network App',
      name: 'noNetworkApp',
      desc: '',
      args: [],
    );
  }

  /// `Contact Me`
  String get contactMe {
    return Intl.message('Contact Me', name: 'contactMe', desc: '', args: []);
  }

  /// `Recovery Strategy`
  String get recoveryStrategy {
    return Intl.message(
      'Recovery Strategy',
      name: 'recoveryStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get recoveryStrategy_override {
    return Intl.message(
      'Override',
      name: 'recoveryStrategy_override',
      desc: '',
      args: [],
    );
  }

  /// `Compatible`
  String get recoveryStrategy_compatible {
    return Intl.message(
      'Compatible',
      name: 'recoveryStrategy_compatible',
      desc: '',
      args: [],
    );
  }

  /// `Logs Test`
  String get logsTest {
    return Intl.message('Logs Test', name: 'logsTest', desc: '', args: []);
  }

  /// `{label} cannot be empty`
  String emptyTip(Object label) {
    return Intl.message(
      '$label cannot be empty',
      name: 'emptyTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a URL`
  String urlTip(Object label) {
    return Intl.message(
      '$label must be a URL',
      name: 'urlTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a number`
  String numberTip(Object label) {
    return Intl.message(
      '$label must be a number',
      name: 'numberTip',
      desc: '',
      args: [label],
    );
  }

  /// `Interval`
  String get interval {
    return Intl.message('Interval', name: 'interval', desc: '', args: []);
  }

  /// `{label} already exists`
  String existsTip(Object label) {
    return Intl.message(
      '$label already exists',
      name: 'existsTip',
      desc: '',
      args: [label],
    );
  }

  /// `Delete current {label}?`
  String deleteTip(Object label) {
    return Intl.message(
      'Delete current $label?',
      name: 'deleteTip',
      desc: '',
      args: [label],
    );
  }

  /// `Delete selected {label}?`
  String deleteMultipTip(Object label) {
    return Intl.message(
      'Delete selected $label?',
      name: 'deleteMultipTip',
      desc: '',
      args: [label],
    );
  }

  /// `No {label}`
  String nullTip(Object label) {
    return Intl.message('No $label', name: 'nullTip', desc: '', args: [label]);
  }

  /// `Script`
  String get script {
    return Intl.message('Script', name: 'script', desc: '', args: []);
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Rename`
  String get rename {
    return Intl.message('Rename', name: 'rename', desc: '', args: []);
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Please enter a script name`
  String get pleaseEnterScriptName {
    return Intl.message(
      'Please enter a script name',
      name: 'pleaseEnterScriptName',
      desc: '',
      args: [],
    );
  }

  /// `Inactive in script mode`
  String get overrideInvalidTip {
    return Intl.message(
      'Inactive in script mode',
      name: 'overrideInvalidTip',
      desc: '',
      args: [],
    );
  }

  /// `Mixed Port`
  String get mixedPort {
    return Intl.message('Mixed Port', name: 'mixedPort', desc: '', args: []);
  }

  /// `Socks Port`
  String get socksPort {
    return Intl.message('Socks Port', name: 'socksPort', desc: '', args: []);
  }

  /// `Redir Port`
  String get redirPort {
    return Intl.message('Redir Port', name: 'redirPort', desc: '', args: []);
  }

  /// `Tproxy Port`
  String get tproxyPort {
    return Intl.message('Tproxy Port', name: 'tproxyPort', desc: '', args: []);
  }

  /// `{label} must be between 1024 and 49151, 0 to disable`
  String portTip(Object label) {
    return Intl.message(
      '$label must be between 1024 and 49151, 0 to disable',
      name: 'portTip',
      desc: '',
      args: [label],
    );
  }

  /// `Please enter a different port`
  String get portConflictTip {
    return Intl.message(
      'Please enter a different port',
      name: 'portConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message('Import', name: 'import', desc: '', args: []);
  }

  /// `Import from Code`
  String get importFromCode {
    return Intl.message(
      'Import from Code',
      name: 'importFromCode',
      desc: '',
      args: [],
    );
  }

  /// `Import failed`
  String get importFailed {
    return Intl.message(
      'Import failed',
      name: 'importFailed',
      desc: '',
      args: [],
    );
  }

  /// `Import from File`
  String get importFile {
    return Intl.message(
      'Import from File',
      name: 'importFile',
      desc: '',
      args: [],
    );
  }

  /// `Import from URL`
  String get importUrl {
    return Intl.message(
      'Import from URL',
      name: 'importUrl',
      desc: '',
      args: [],
    );
  }

  /// `Auto Set System DNS`
  String get autoSetSystemDns {
    return Intl.message(
      'Auto Set System DNS',
      name: 'autoSetSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `Details`
  String get details {
    return Intl.message('Details', name: 'details', desc: '', args: []);
  }

  /// `Creation Time`
  String get creationTime {
    return Intl.message(
      'Creation Time',
      name: 'creationTime',
      desc: '',
      args: [],
    );
  }

  /// `Progress`
  String get progress {
    return Intl.message('Progress', name: 'progress', desc: '', args: []);
  }

  /// `Host`
  String get host {
    return Intl.message('Host', name: 'host', desc: '', args: []);
  }

  /// `Destination`
  String get destination {
    return Intl.message('Destination', name: 'destination', desc: '', args: []);
  }

  /// `Destination GeoIP`
  String get destinationGeoIP {
    return Intl.message(
      'Destination GeoIP',
      name: 'destinationGeoIP',
      desc: '',
      args: [],
    );
  }

  /// `Destination IP ASN`
  String get destinationIPASN {
    return Intl.message(
      'Destination IP ASN',
      name: 'destinationIPASN',
      desc: '',
      args: [],
    );
  }

  /// `Special Proxy`
  String get specialProxy {
    return Intl.message(
      'Special Proxy',
      name: 'specialProxy',
      desc: '',
      args: [],
    );
  }

  /// `Special Rules`
  String get specialRules {
    return Intl.message(
      'Special Rules',
      name: 'specialRules',
      desc: '',
      args: [],
    );
  }

  /// `Remote Destination`
  String get remoteDestination {
    return Intl.message(
      'Remote Destination',
      name: 'remoteDestination',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Chains`
  String get proxyChains {
    return Intl.message(
      'Proxy Chains',
      name: 'proxyChains',
      desc: '',
      args: [],
    );
  }

  /// `Log`
  String get log {
    return Intl.message('Log', name: 'log', desc: '', args: []);
  }

  /// `Active`
  String get connection {
    return Intl.message('Active', name: 'connection', desc: '', args: []);
  }

  /// `Request`
  String get request {
    return Intl.message('Request', name: 'request', desc: '', args: []);
  }

  /// `Switch`
  String get switchLabel {
    return Intl.message('Switch', name: 'switchLabel', desc: '', args: []);
  }

  /// `No Status`
  String get noStatusAvailable {
    return Intl.message(
      'No Status',
      name: 'noStatusAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Online Panel`
  String get onlinePanel {
    return Intl.message(
      'Online Panel',
      name: 'onlinePanel',
      desc: '',
      args: [],
    );
  }

  /// `Open Zashboard`
  String get openDashboard {
    return Intl.message(
      'Open Zashboard',
      name: 'openDashboard',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get custom {
    return Intl.message('Custom', name: 'custom', desc: '', args: []);
  }

  /// `Monet colours need Android 12 or newer; this device falls back to the system accent colour`
  String get colorSourceSystemUnavailable {
    return Intl.message(
      'Monet colours need Android 12 or newer; this device falls back to the system accent colour',
      name: 'colorSourceSystemUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Custom Rule Switch`
  String get customScriptOptions {
    return Intl.message(
      'Custom Rule Switch',
      name: 'customScriptOptions',
      desc: '',
      args: [],
    );
  }

  /// `Wakelock`
  String get wakelock {
    return Intl.message('Wakelock', name: 'wakelock', desc: '', args: []);
  }

  /// `Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.`
  String get wakelockDescription {
    return Intl.message(
      'Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.',
      name: 'wakelockDescription',
      desc: '',
      args: [],
    );
  }

  /// `Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.`
  String get tunEnableRequireAdmin {
    return Intl.message(
      'Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.',
      name: 'tunEnableRequireAdmin',
      desc: '',
      args: [],
    );
  }

  /// `Unable to authorize {coreName}. If macOS blocks the app, run: xattr -dr com.apple.quarantine /Applications/{appName}.app`
  String uiErrorMacCoreAuthorization(Object coreName, Object appName) {
    return Intl.message(
      'Unable to authorize $coreName. If macOS blocks the app, run: xattr -dr com.apple.quarantine /Applications/$appName.app',
      name: 'uiErrorMacCoreAuthorization',
      desc: 'Fluxora UI: macOS core authorization recovery hint',
      args: [coreName, appName],
    );
  }

  /// `The system returned an invalid launcher icon response.`
  String get uiErrorLauncherIconResponse {
    return Intl.message(
      'The system returned an invalid launcher icon response.',
      name: 'uiErrorLauncherIconResponse',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the icon settings.`
  String get uiErrorSaveIconSettings {
    return Intl.message(
      'Could not save the icon settings.',
      name: 'uiErrorSaveIconSettings',
      desc: '',
      args: [],
    );
  }

  /// `Could not restore the previous icon settings.`
  String get uiErrorRestoreIconSettings {
    return Intl.message(
      'Could not restore the previous icon settings.',
      name: 'uiErrorRestoreIconSettings',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the notification icon.`
  String get uiErrorUpdateNotificationIcon {
    return Intl.message(
      'Could not update the notification icon.',
      name: 'uiErrorUpdateNotificationIcon',
      desc: '',
      args: [],
    );
  }

  /// `Could not change the launcher icon.`
  String get uiErrorChangeLauncherIcon {
    return Intl.message(
      'Could not change the launcher icon.',
      name: 'uiErrorChangeLauncherIcon',
      desc: '',
      args: [],
    );
  }

  /// `Icon collections must be 2 MiB or smaller.`
  String get uiErrorIconCollectionTooLarge {
    return Intl.message(
      'Icon collections must be 2 MiB or smaller.',
      name: 'uiErrorIconCollectionTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Resolve the saved icon collection error before importing another collection.`
  String get uiErrorIconCollectionStorage {
    return Intl.message(
      'Resolve the saved icon collection error before importing another collection.',
      name: 'uiErrorIconCollectionStorage',
      desc: '',
      args: [],
    );
  }

  /// `Restart TUN for changes to take effect`
  String get restartTip {
    return Intl.message(
      'Restart TUN for changes to take effect',
      name: 'restartTip',
      desc: '',
      args: [],
    );
  }

  /// `Restart`
  String get restart {
    return Intl.message('Restart', name: 'restart', desc: '', args: []);
  }

  /// `Restart Core`
  String get restartCoreTitle {
    return Intl.message(
      'Restart Core',
      name: 'restartCoreTitle',
      desc: '',
      args: [],
    );
  }

  /// `Switch Subscription Failed`
  String get switchProfileFailed {
    return Intl.message(
      'Switch Subscription Failed',
      name: 'switchProfileFailed',
      desc: '',
      args: [],
    );
  }

  /// `Still using: {name}`
  String stillUsingProfile(Object name) {
    return Intl.message(
      'Still using: $name',
      name: 'stillUsingProfile',
      desc: '',
      args: [name],
    );
  }

  /// `No config in effect`
  String get noProfileInEffect {
    return Intl.message(
      'No config in effect',
      name: 'noProfileInEffect',
      desc: '',
      args: [],
    );
  }

  /// `The previous config could not be restored either`
  String get profileFallbackFailed {
    return Intl.message(
      'The previous config could not be restored either',
      name: 'profileFallbackFailed',
      desc: '',
      args: [],
    );
  }

  /// `Ignore rule-set load failures`
  String get tolerateRuleProviderErrors {
    return Intl.message(
      'Ignore rule-set load failures',
      name: 'tolerateRuleProviderErrors',
      desc: '',
      args: [],
    );
  }

  /// `Apply the config even if some rule-sets failed to download. When off, any rule-set failure rejects the whole config`
  String get tolerateRuleProviderErrorsDesc {
    return Intl.message(
      'Apply the config even if some rule-sets failed to download. When off, any rule-set failure rejects the whole config',
      name: 'tolerateRuleProviderErrorsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Some rule-sets were not loaded`
  String get ruleProviderWarningsTitle {
    return Intl.message(
      'Some rule-sets were not loaded',
      name: 'ruleProviderWarningsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Encrypt backup`
  String get encryptBackup {
    return Intl.message(
      'Encrypt backup',
      name: 'encryptBackup',
      desc: '',
      args: [],
    );
  }

  /// `Encrypt the backup content with AES-256-GCM. The password is not stored; if lost, the backup cannot be restored`
  String get encryptBackupDesc {
    return Intl.message(
      'Encrypt the backup content with AES-256-GCM. The password is not stored; if lost, the backup cannot be restored',
      name: 'encryptBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Backup password`
  String get backupPassword {
    return Intl.message(
      'Backup password',
      name: 'backupPassword',
      desc: '',
      args: [],
    );
  }

  /// `Confirm password`
  String get confirmPassword {
    return Intl.message(
      'Confirm password',
      name: 'confirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordMismatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Wrong password or the backup was tampered with`
  String get wrongBackupPassword {
    return Intl.message(
      'Wrong password or the backup was tampered with',
      name: 'wrongBackupPassword',
      desc: '',
      args: [],
    );
  }

  /// `Ensure phone and TV are on the same Wi-Fi network`
  String get tvScanStep1 {
    return Intl.message(
      'Ensure phone and TV are on the same Wi-Fi network',
      name: 'tvScanStep1',
      desc: '',
      args: [],
    );
  }

  /// `Scan the QR code with a supported camera or browser`
  String get tvScanStep2 {
    return Intl.message(
      'Scan the QR code with a supported camera or browser',
      name: 'tvScanStep2',
      desc: '',
      args: [],
    );
  }

  /// `Paste subscription URL or upload profile on the webpage and push`
  String get tvScanStep3 {
    return Intl.message(
      'Paste subscription URL or upload profile on the webpage and push',
      name: 'tvScanStep3',
      desc: '',
      args: [],
    );
  }

  /// `Or enter directly in phone browser:`
  String get tvScanManualUrl {
    return Intl.message(
      'Or enter directly in phone browser:',
      name: 'tvScanManualUrl',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for profile from phone...`
  String get tvScanWaiting {
    return Intl.message(
      'Waiting for profile from phone...',
      name: 'tvScanWaiting',
      desc: '',
      args: [],
    );
  }

  /// `Profile received, importing...`
  String get tvScanSuccess {
    return Intl.message(
      'Profile received, importing...',
      name: 'tvScanSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No available LAN detected, please check Wi-Fi`
  String get tvScanNoNetwork {
    return Intl.message(
      'No available LAN detected, please check Wi-Fi',
      name: 'tvScanNoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `High Refresh Rate`
  String get highRefreshRate {
    return Intl.message(
      'High Refresh Rate',
      name: 'highRefreshRate',
      desc: '',
      args: [],
    );
  }

  /// `Enable highest refresh rate support`
  String get highRefreshRateDesc {
    return Intl.message(
      'Enable highest refresh rate support',
      name: 'highRefreshRateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use Global Script Override`
  String get useGlobalScriptOverride {
    return Intl.message(
      'Use Global Script Override',
      name: 'useGlobalScriptOverride',
      desc: '',
      args: [],
    );
  }

  /// `Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: {statusCode} )`
  String profileImportFailed(Object statusCode) {
    return Intl.message(
      'Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: $statusCode )',
      name: 'profileImportFailed',
      desc: '',
      args: [statusCode],
    );
  }

  /// `Authorized`
  String get authorized {
    return Intl.message('Authorized', name: 'authorized', desc: '', args: []);
  }

  /// `Unauthorized`
  String get unauthorized {
    return Intl.message(
      'Unauthorized',
      name: 'unauthorized',
      desc: '',
      args: [],
    );
  }

  /// `Age Secret Key (Optional)`
  String get ageSecretKeyOptional {
    return Intl.message(
      'Age Secret Key (Optional)',
      name: 'ageSecretKeyOptional',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)`
  String get ageSecretKeyInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)',
      name: 'ageSecretKeyInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Age Key Generation`
  String get ageKeyGenerateTitle {
    return Intl.message(
      'Age Key Generation',
      name: 'ageKeyGenerateTitle',
      desc: '',
      args: [],
    );
  }

  /// `Age Private Key`
  String get agePrivateKeyLabel {
    return Intl.message(
      'Age Private Key',
      name: 'agePrivateKeyLabel',
      desc: '',
      args: [],
    );
  }

  /// `Age Public Key`
  String get agePublicKeyLabel {
    return Intl.message(
      'Age Public Key',
      name: 'agePublicKeyLabel',
      desc: '',
      args: [],
    );
  }

  /// `Generate from Age private key`
  String get generateFromPrivateKey {
    return Intl.message(
      'Generate from Age private key',
      name: 'generateFromPrivateKey',
      desc: '',
      args: [],
    );
  }

  /// `X25519 Key pair generated, please keep it safe`
  String get ageKeyPairGeneratedSuccess {
    return Intl.message(
      'X25519 Key pair generated, please keep it safe',
      name: 'ageKeyPairGeneratedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a correct Age private key first`
  String get agePrivateKeyRequired {
    return Intl.message(
      'Please enter a correct Age private key first',
      name: 'agePrivateKeyRequired',
      desc: '',
      args: [],
    );
  }

  /// `Wrap Lines`
  String get lineWrap {
    return Intl.message('Wrap Lines', name: 'lineWrap', desc: '', args: []);
  }

  /// `Show Hidden Items`
  String get showHiddenItems {
    return Intl.message(
      'Show Hidden Items',
      name: 'showHiddenItems',
      desc: '',
      args: [],
    );
  }

  /// `Comment`
  String get blockComment {
    return Intl.message('Comment', name: 'blockComment', desc: '', args: []);
  }

  /// `Locate`
  String get locate {
    return Intl.message('Locate', name: 'locate', desc: '', args: []);
  }

  /// `Minimize`
  String get minimize {
    return Intl.message('Minimize', name: 'minimize', desc: '', args: []);
  }

  /// `Maximize`
  String get maximize {
    return Intl.message('Maximize', name: 'maximize', desc: '', args: []);
  }

  /// `Restore`
  String get restore {
    return Intl.message('Restore', name: 'restore', desc: '', args: []);
  }

  /// `Pin`
  String get pin {
    return Intl.message('Pin', name: 'pin', desc: '', args: []);
  }

  /// `Unpin`
  String get unpin {
    return Intl.message('Unpin', name: 'unpin', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Auto Scroll`
  String get autoScroll {
    return Intl.message('Auto Scroll', name: 'autoScroll', desc: '', args: []);
  }

  /// `Export`
  String get export {
    return Intl.message('Export', name: 'export', desc: '', args: []);
  }

  /// `Clear`
  String get clear {
    return Intl.message('Clear', name: 'clear', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Close All`
  String get closeAll {
    return Intl.message('Close All', name: 'closeAll', desc: '', args: []);
  }

  /// `More IP Information`
  String get moreIpInfo {
    return Intl.message(
      'More IP Information',
      name: 'moreIpInfo',
      desc: '',
      args: [],
    );
  }

  /// `View Detailed IP Data`
  String get viewDetailedIpData {
    return Intl.message(
      'View Detailed IP Data',
      name: 'viewDetailedIpData',
      desc: '',
      args: [],
    );
  }

  /// `IP Address`
  String get ipAddress {
    return Intl.message('IP Address', name: 'ipAddress', desc: '', args: []);
  }

  /// `Country / Region`
  String get countryOrRegion {
    return Intl.message(
      'Country / Region',
      name: 'countryOrRegion',
      desc: '',
      args: [],
    );
  }

  /// `Province / City`
  String get provinceAndCity {
    return Intl.message(
      'Province / City',
      name: 'provinceAndCity',
      desc: '',
      args: [],
    );
  }

  /// `Organization / ASN`
  String get operatorOrAsn {
    return Intl.message(
      'Organization / ASN',
      name: 'operatorOrAsn',
      desc: '',
      args: [],
    );
  }

  /// `Continent`
  String get continent {
    return Intl.message('Continent', name: 'continent', desc: '', args: []);
  }

  /// `Organization / Domain`
  String get domain {
    return Intl.message(
      'Organization / Domain',
      name: 'domain',
      desc: '',
      args: [],
    );
  }

  /// `Copied to clipboard`
  String get copiedToClipboard {
    return Intl.message(
      'Copied to clipboard',
      name: 'copiedToClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Private / LAN IP Address`
  String get privateIp {
    return Intl.message(
      'Private / LAN IP Address',
      name: 'privateIp',
      desc: '',
      args: [],
    );
  }

  /// `ISP`
  String get isp {
    return Intl.message('ISP', name: 'isp', desc: '', args: []);
  }

  /// `Network error, please try again later`
  String get networkErrorRetryLater {
    return Intl.message(
      'Network error, please try again later',
      name: 'networkErrorRetryLater',
      desc: '',
      args: [],
    );
  }

  /// `TUN Virtual Network Adapter`
  String get tunVirtualAddress {
    return Intl.message(
      'TUN Virtual Network Adapter',
      name: 'tunVirtualAddress',
      desc: '',
      args: [],
    );
  }

  /// `Install Time`
  String get installTime {
    return Intl.message(
      'Install Time',
      name: 'installTime',
      desc: '',
      args: [],
    );
  }

  /// `Update Time`
  String get updateTime {
    return Intl.message('Update Time', name: 'updateTime', desc: '', args: []);
  }

  /// `Core Status`
  String get coreStatus {
    return Intl.message('Core Status', name: 'coreStatus', desc: '', args: []);
  }

  /// `Memory & Runtime`
  String get memoryAndRuntime {
    return Intl.message(
      'Memory & Runtime',
      name: 'memoryAndRuntime',
      desc: '',
      args: [],
    );
  }

  /// `Allocated`
  String get allocatedMemory {
    return Intl.message(
      'Allocated',
      name: 'allocatedMemory',
      desc: '',
      args: [],
    );
  }

  /// `Reclaimable`
  String get reclaimableMemory {
    return Intl.message(
      'Reclaimable',
      name: 'reclaimableMemory',
      desc: '',
      args: [],
    );
  }

  /// `Goroutines`
  String get activeGoroutines {
    return Intl.message(
      'Goroutines',
      name: 'activeGoroutines',
      desc: '',
      args: [],
    );
  }

  /// `Heap objects`
  String get heapObjects {
    return Intl.message(
      'Heap objects',
      name: 'heapObjects',
      desc: 'Fluxora UI: arb/intl_en.arb:758, arb/intl_zh_CN.arb:759, arb/intl_zh_TC.arb:755, arb/intl_ja.arb:754, arb/intl_ko.arb:754, arb/intl_ru.arb:754, arb/intl_fa.arb:754',
      args: [],
    );
  }

  /// `Profile & Rules`
  String get profileAndRules {
    return Intl.message(
      'Profile & Rules',
      name: 'profileAndRules',
      desc: '',
      args: [],
    );
  }

  /// `Rules`
  String get rulesCount {
    return Intl.message('Rules', name: 'rulesCount', desc: '', args: []);
  }

  /// `Proxies`
  String get proxiesCount {
    return Intl.message('Proxies', name: 'proxiesCount', desc: '', args: []);
  }

  /// `Proxy Groups`
  String get proxyGroupsCount {
    return Intl.message(
      'Proxy Groups',
      name: 'proxyGroupsCount',
      desc: '',
      args: [],
    );
  }

  /// `Rule Providers`
  String get ruleProvidersCount {
    return Intl.message(
      'Rule Providers',
      name: 'ruleProvidersCount',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Providers`
  String get proxyProvidersCount {
    return Intl.message(
      'Proxy Providers',
      name: 'proxyProvidersCount',
      desc: '',
      args: [],
    );
  }

  /// `GEO Load`
  String get geodataUse {
    return Intl.message('GEO Load', name: 'geodataUse', desc: '', args: []);
  }

  /// `{count}`
  String itemsCount(Object count) {
    return Intl.message('$count', name: 'itemsCount', desc: '', args: [count]);
  }

  /// `Connectivity Test`
  String get mediaUnlock {
    return Intl.message(
      'Connectivity Test',
      name: 'mediaUnlock',
      desc: '',
      args: [],
    );
  }

  /// `Connectivity Test Details`
  String get mediaUnlockDetails {
    return Intl.message(
      'Connectivity Test Details',
      name: 'mediaUnlockDetails',
      desc: '',
      args: [],
    );
  }

  /// `Display Settings`
  String get mediaUnlockDisplaySettings {
    return Intl.message(
      'Display Settings',
      name: 'mediaUnlockDisplaySettings',
      desc: '',
      args: [],
    );
  }

  /// `Misc Settings`
  String get mediaUnlockMiscSettings {
    return Intl.message(
      'Misc Settings',
      name: 'mediaUnlockMiscSettings',
      desc: '',
      args: [],
    );
  }

  /// `Show more IP details`
  String get mediaUnlockExtraDetails {
    return Intl.message(
      'Show more IP details',
      name: 'mediaUnlockExtraDetails',
      desc: '',
      args: [],
    );
  }

  /// `Auto refresh on node change`
  String get mediaUnlockRefreshOnNodeChange {
    return Intl.message(
      'Auto refresh on node change',
      name: 'mediaUnlockRefreshOnNodeChange',
      desc: '',
      args: [],
    );
  }

  /// `Show colored icons by default`
  String get mediaUnlockColorfulIcons {
    return Intl.message(
      'Show colored icons by default',
      name: 'mediaUnlockColorfulIcons',
      desc: '',
      args: [],
    );
  }

  /// `Select up to 4 items to pin on the widget`
  String get mediaUnlockPinnedSettingsDesc {
    return Intl.message(
      'Select up to 4 items to pin on the widget',
      name: 'mediaUnlockPinnedSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `You can select up to 4 items`
  String get mediaUnlockSelectLimit {
    return Intl.message(
      'You can select up to 4 items',
      name: 'mediaUnlockSelectLimit',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get categoryAll {
    return Intl.message('All', name: 'categoryAll', desc: '', args: []);
  }

  /// `AI`
  String get categoryAi {
    return Intl.message('AI', name: 'categoryAi', desc: '', args: []);
  }

  /// `Streaming`
  String get categoryStreaming {
    return Intl.message(
      'Streaming',
      name: 'categoryStreaming',
      desc: '',
      args: [],
    );
  }

  /// `China Direct`
  String get categoryChina {
    return Intl.message(
      'China Direct',
      name: 'categoryChina',
      desc: '',
      args: [],
    );
  }

  /// `Social Platforms`
  String get categorySocial {
    return Intl.message(
      'Social Platforms',
      name: 'categorySocial',
      desc: '',
      args: [],
    );
  }

  /// `Developer`
  String get categoryDeveloper {
    return Intl.message(
      'Developer',
      name: 'categoryDeveloper',
      desc: '',
      args: [],
    );
  }

  /// `Gaming Center`
  String get categoryGaming {
    return Intl.message(
      'Gaming Center',
      name: 'categoryGaming',
      desc: '',
      args: [],
    );
  }

  /// `Crypto`
  String get categoryCrypto {
    return Intl.message('Crypto', name: 'categoryCrypto', desc: '', args: []);
  }

  /// `Completed`
  String get unlocked {
    return Intl.message('Completed', name: 'unlocked', desc: '', args: []);
  }

  /// `Unlocked`
  String get mediaUnlocked {
    return Intl.message('Unlocked', name: 'mediaUnlocked', desc: '', args: []);
  }

  /// `Originals Only`
  String get limitedUnlock {
    return Intl.message(
      'Originals Only',
      name: 'limitedUnlock',
      desc: '',
      args: [],
    );
  }

  /// `Not Unlocked`
  String get notUnlocked {
    return Intl.message(
      'Not Unlocked',
      name: 'notUnlocked',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get checkFailed {
    return Intl.message(
      'Timeout',
      name: 'checkFailed',
      desc: 'Fluxora UI: arb/intl_zh_CN.arb:789, arb/intl_zh_TC.arb:785, arb/intl_ja.arb:784, arb/intl_ko.arb:784, arb/intl_ru.arb:784, arb/intl_fa.arb:784',
      args: [],
    );
  }

  /// `Testing`
  String get testing {
    return Intl.message('Testing', name: 'testing', desc: '', args: []);
  }

  /// `Flagged`
  String get flagged {
    return Intl.message('Flagged', name: 'flagged', desc: '', args: []);
  }

  /// `Add Landing Proxy`
  String get addLandingProxy {
    return Intl.message(
      'Add Landing Proxy',
      name: 'addLandingProxy',
      desc: '',
      args: [],
    );
  }

  /// `Add {role} candidate`
  String addRoleCandidate(Object role) {
    return Intl.message(
      'Add $role candidate',
      name: 'addRoleCandidate',
      desc: '',
      args: [role],
    );
  }

  /// `Add {role} backup candidate`
  String addRoleFallbackCandidate(Object role) {
    return Intl.message(
      'Add $role backup candidate',
      name: 'addRoleFallbackCandidate',
      desc: '',
      args: [role],
    );
  }

  /// `Ascending`
  String get ascending {
    return Intl.message('Ascending', name: 'ascending', desc: '', args: []);
  }

  /// `Add to policy groups`
  String get autoInjectGroups {
    return Intl.message(
      'Add to policy groups',
      name: 'autoInjectGroups',
      desc: '',
      args: [],
    );
  }

  /// `Add enabled landing proxies to policy groups`
  String get autoInjectGroupsDesc {
    return Intl.message(
      'Add enabled landing proxies to policy groups',
      name: 'autoInjectGroupsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Target groups`
  String get injectionGroups {
    return Intl.message(
      'Target groups',
      name: 'injectionGroups',
      desc: '',
      args: [],
    );
  }

  /// `Automatic`
  String get injectionAuto {
    return Intl.message('Automatic', name: 'injectionAuto', desc: '', args: []);
  }

  /// `Custom`
  String get injectionCustom {
    return Intl.message('Custom', name: 'injectionCustom', desc: '', args: []);
  }

  /// `None`
  String get injectionNone {
    return Intl.message('None', name: 'injectionNone', desc: '', args: []);
  }

  /// `Applies to this profile only. Clear the selection and confirm to skip adding proxies to policy groups.`
  String get injectionGroupsHint {
    return Intl.message(
      'Applies to this profile only. Clear the selection and confirm to skip adding proxies to policy groups.',
      name: 'injectionGroupsHint',
      desc: '',
      args: [],
    );
  }

  /// `Checking ({completed}/{total})…`
  String batchCheckingProgress(Object completed, Object total) {
    return Intl.message(
      'Checking ($completed/$total)…',
      name: 'batchCheckingProgress',
      desc: '',
      args: [completed, total],
    );
  }

  /// `Hop 3 (exit node)`
  String get chainHopExitNode {
    return Intl.message(
      'Hop 3 (exit node)',
      name: 'chainHopExitNode',
      desc: '',
      args: [],
    );
  }

  /// `Incomplete three-hop chain: select a relay node and an exit node`
  String get chainHopIncomplete {
    return Intl.message(
      'Incomplete three-hop chain: select a relay node and an exit node',
      name: 'chainHopIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `Chain Hops`
  String get chainHopMode {
    return Intl.message('Chain Hops', name: 'chainHopMode', desc: '', args: []);
  }

  /// `Two hops: entry hop → landing exit. Three hops inserts an additional relay node.`
  String get chainHopModeDesc {
    return Intl.message(
      'Two hops: entry hop → landing exit. Three hops inserts an additional relay node.',
      name: 'chainHopModeDesc',
      desc: 'Fluxora UI: arb/intl_ja.arb:800, arb/intl_ko.arb:800, arb/intl_fa.arb:800',
      args: [],
    );
  }

  /// `Not selected`
  String get chainHopNotSelected {
    return Intl.message(
      'Not selected',
      name: 'chainHopNotSelected',
      desc: '',
      args: [],
    );
  }

  /// `Hop 2 (relay node)`
  String get chainHopRelayNode {
    return Intl.message(
      'Hop 2 (relay node)',
      name: 'chainHopRelayNode',
      desc: '',
      args: [],
    );
  }

  /// `Could not read the list of available nodes, so node availability could not be verified`
  String get chainHopUnavailable {
    return Intl.message(
      'Could not read the list of available nodes, so node availability could not be verified',
      name: 'chainHopUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Chain Proxy`
  String get chainProxy {
    return Intl.message('Chain Proxy', name: 'chainProxy', desc: '', args: []);
  }

  /// `Configure an entry hop and a static residential landing IP`
  String get chainProxyDesc {
    return Intl.message(
      'Configure an entry hop and a static residential landing IP',
      name: 'chainProxyDesc',
      desc: 'Fluxora UI: arb/intl_ja.arb:805, arb/intl_ko.arb:805, arb/intl_fa.arb:805',
      args: [],
    );
  }

  /// `Cipher`
  String get cipher {
    return Intl.message('Cipher', name: 'cipher', desc: '', args: []);
  }

  /// `Remove unavailable nodes`
  String get clearInvalidProxies {
    return Intl.message(
      'Remove unavailable nodes',
      name: 'clearInvalidProxies',
      desc: '',
      args: [],
    );
  }

  /// `Cleared {count} invalid nodes`
  String clearedInvalidCount(Object count) {
    return Intl.message(
      'Cleared $count invalid nodes',
      name: 'clearedInvalidCount',
      desc: '',
      args: [count],
    );
  }

  /// `Remove every residential IP that failed the check?`
  String get confirmClearInvalid {
    return Intl.message(
      'Remove every residential IP that failed the check?',
      name: 'confirmClearInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Create a dedicated chain proxy group`
  String get dedicatedGroup {
    return Intl.message(
      'Create a dedicated chain proxy group',
      name: 'dedicatedGroup',
      desc: '',
      args: [],
    );
  }

  /// `Adds a standalone 「🔗 链式代理」 policy group card on the proxies page`
  String get dedicatedGroupDesc {
    return Intl.message(
      'Adds a standalone 「🔗 链式代理」 policy group card on the proxies page',
      name: 'dedicatedGroupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Create a dedicated WARP group`
  String get warpDedicatedGroup {
    return Intl.message(
      'Create a dedicated WARP group',
      name: 'warpDedicatedGroup',
      desc: '',
      args: [],
    );
  }

  /// `When off, WARP rules that target this group use the WARP node.`
  String get warpDedicatedGroupHint {
    return Intl.message(
      'When off, WARP rules that target this group use the WARP node.',
      name: 'warpDedicatedGroupHint',
      desc: '',
      args: [],
    );
  }

  /// `Default Entry Hop`
  String get defaultDialerProxy {
    return Intl.message(
      'Default Entry Hop',
      name: 'defaultDialerProxy',
      desc: 'Fluxora UI: arb/intl_ja.arb:812, arb/intl_ko.arb:812',
      args: [],
    );
  }

  /// `Entry node or policy group that landing proxies use by default (a selector group is recommended)`
  String get defaultDialerProxyDesc {
    return Intl.message(
      'Entry node or policy group that landing proxies use by default (a selector group is recommended)',
      name: 'defaultDialerProxyDesc',
      desc: 'Fluxora UI: arb/intl_ja.arb:813, arb/intl_ko.arb:813',
      args: [],
    );
  }

  /// `Descending`
  String get descending {
    return Intl.message('Descending', name: 'descending', desc: '', args: []);
  }

  /// `Diagnostic advice`
  String get diagnosticAdvice {
    return Intl.message(
      'Diagnostic advice',
      name: 'diagnosticAdvice',
      desc: '',
      args: [],
    );
  }

  /// `DIRECT (no hop)`
  String get directConnection {
    return Intl.message(
      'DIRECT (no hop)',
      name: 'directConnection',
      desc: 'Fluxora UI: arb/intl_ja.arb:816, arb/intl_ko.arb:816',
      args: [],
    );
  }

  /// `No residential landing nodes yet. Paste in the common formats used by major residential IP providers (IPRoyal, LunaProxy, Oxylabs and others) to import them in one click.`
  String get emptyLandingTip {
    return Intl.message(
      'No residential landing nodes yet. Paste in the common formats used by major residential IP providers (IPRoyal, LunaProxy, Oxylabs and others) to import them in one click.',
      name: 'emptyLandingTip',
      desc: '',
      args: [],
    );
  }

  /// `Enable Chain Proxy`
  String get enableChainProxy {
    return Intl.message(
      'Enable Chain Proxy',
      name: 'enableChainProxy',
      desc: '',
      args: [],
    );
  }

  /// `Relay through an entry node to reach the landing proxy, bypassing network restrictions while keeping a real residential exit`
  String get enableChainProxyDesc {
    return Intl.message(
      'Relay through an entry node to reach the landing proxy, bypassing network restrictions while keeping a real residential exit',
      name: 'enableChainProxyDesc',
      desc: 'Fluxora UI: arb/intl_ja.arb:819, arb/intl_ko.arb:819',
      args: [],
    );
  }

  /// `Failover`
  String get failover {
    return Intl.message('Failover', name: 'failover', desc: '', args: []);
  }

  /// `Enable chain proxy first`
  String get failoverEnableFirst {
    return Intl.message(
      'Enable chain proxy first',
      name: 'failoverEnableFirst',
      desc: '',
      args: [],
    );
  }

  /// `Failover failed: {reason}`
  String failoverFailed(Object reason) {
    return Intl.message(
      'Failover failed: $reason',
      name: 'failoverFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `Failing over…`
  String get failoverInProgress {
    return Intl.message(
      'Failing over…',
      name: 'failoverInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Switch to a backup candidate manually when the chain fails`
  String get failoverManualHint {
    return Intl.message(
      'Switch to a backup candidate manually when the chain fails',
      name: 'failoverManualHint',
      desc: '',
      args: [],
    );
  }

  /// `No backup candidates configured yet`
  String get failoverNoCandidates {
    return Intl.message(
      'No backup candidates configured yet',
      name: 'failoverNoCandidates',
      desc: '',
      args: [],
    );
  }

  /// `Add a backup candidate for at least one role above, then try again`
  String get failoverNoCandidatesAdvice {
    return Intl.message(
      'Add a backup candidate for at least one role above, then try again',
      name: 'failoverNoCandidatesAdvice',
      desc: '',
      args: [],
    );
  }

  /// `Failover succeeded, switched to [{node}]`
  String failoverSuccess(Object node) {
    return Intl.message(
      'Failover succeeded, switched to [$node]',
      name: 'failoverSuccess',
      desc: '',
      args: [node],
    );
  }

  /// `Fail over now`
  String get failoverTrigger {
    return Intl.message(
      'Fail over now',
      name: 'failoverTrigger',
      desc: '',
      args: [],
    );
  }

  /// `User triggered failover manually`
  String get failoverTriggerReason {
    return Intl.message(
      'User triggered failover manually',
      name: 'failoverTriggerReason',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get filterAll {
    return Intl.message('All', name: 'filterAll', desc: '', args: []);
  }

  /// `Unavailable / not checked`
  String get filterError {
    return Intl.message(
      'Unavailable / not checked',
      name: 'filterError',
      desc: '',
      args: [],
    );
  }

  /// `Working only`
  String get filterHealthy {
    return Intl.message(
      'Working only',
      name: 'filterHealthy',
      desc: '',
      args: [],
    );
  }

  /// `Follow the current selector group (recommended)`
  String get followMainSelector {
    return Intl.message(
      'Follow the current selector group (recommended)',
      name: 'followMainSelector',
      desc: '',
      args: [],
    );
  }

  /// `Connectivity Check`
  String get healthCheck {
    return Intl.message(
      'Connectivity Check',
      name: 'healthCheck',
      desc: '',
      args: [],
    );
  }

  /// `Full Check`
  String get healthCheckAll {
    return Intl.message(
      'Full Check',
      name: 'healthCheckAll',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get healthError {
    return Intl.message('Unavailable', name: 'healthError', desc: '', args: []);
  }

  /// `Working`
  String get healthHealthy {
    return Intl.message('Working', name: 'healthHealthy', desc: '', args: []);
  }

  /// `Residential IP Connectivity Report`
  String get healthReport {
    return Intl.message(
      'Residential IP Connectivity Report',
      name: 'healthReport',
      desc: '',
      args: [],
    );
  }

  /// `Not checked`
  String get healthUntested {
    return Intl.message(
      'Not checked',
      name: 'healthUntested',
      desc: '',
      args: [],
    );
  }

  /// `Partially limited`
  String get healthWarning {
    return Intl.message(
      'Partially limited',
      name: 'healthWarning',
      desc: '',
      args: [],
    );
  }

  /// `Hop`
  String get hop {
    return Intl.message(
      'Hop',
      name: 'hop',
      desc: 'Fluxora UI: arb/intl_ja.arb:841, arb/intl_ko.arb:841',
      args: [],
    );
  }

  /// `Imported {count} landing proxy nodes`
  String importSuccessCount(Object count) {
    return Intl.message(
      'Imported $count landing proxy nodes',
      name: 'importSuccessCount',
      desc: '',
      args: [count],
    );
  }

  /// `Skipped duplicate node names (landing proxies must be unique)`
  String get duplicateNodeSkipped {
    return Intl.message(
      'Skipped duplicate node names (landing proxies must be unique)',
      name: 'duplicateNodeSkipped',
      desc: '',
      args: [],
    );
  }

  /// `Inherit the global default hop`
  String get inheritDefaultDialer {
    return Intl.message(
      'Inherit the global default hop',
      name: 'inheritDefaultDialer',
      desc: 'Fluxora UI: arb/intl_ja.arb:844, arb/intl_ko.arb:844',
      args: [],
    );
  }

  /// `Paste residential IP details, e.g.\n198.51.100.1:8000:username:password\nor socks5://user:pass@198.51.100.1:8000\nSupports pasting multiple lines at once.`
  String get inputProxyTextHint {
    return Intl.message(
      'Paste residential IP details, e.g.\n198.51.100.1:8000:username:password\nor socks5://user:pass@198.51.100.1:8000\nSupports pasting multiple lines at once.',
      name: 'inputProxyTextHint',
      desc: '',
      args: [],
    );
  }

  /// `Residential Landing Nodes`
  String get landingProxies {
    return Intl.message(
      'Residential Landing Nodes',
      name: 'landingProxies',
      desc: '',
      args: [],
    );
  }

  /// `There are no unavailable nodes right now`
  String get noInvalidProxies {
    return Intl.message(
      'There are no unavailable nodes right now',
      name: 'noInvalidProxies',
      desc: '',
      args: [],
    );
  }

  /// `Node Name`
  String get nodeName {
    return Intl.message('Node Name', name: 'nodeName', desc: '', args: []);
  }

  /// `No valid proxy information found. Please check the format.`
  String get parseNoValidNode {
    return Intl.message(
      'No valid proxy information found. Please check the format.',
      name: 'parseNoValidNode',
      desc: '',
      args: [],
    );
  }

  /// `Paste from Clipboard`
  String get pasteFromClipboard {
    return Intl.message(
      'Paste from Clipboard',
      name: 'pasteFromClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Prevent WebRTC real IP leaks`
  String get preventWebRtcLeak {
    return Intl.message(
      'Prevent WebRTC real IP leaks',
      name: 'preventWebRtcLeak',
      desc: '',
      args: [],
    );
  }

  /// `Blocks STUN/TURN probes to stop real public IP exposure, keeping overseas accounts and cross-border e-commerce safe`
  String get preventWebRtcLeakDesc {
    return Intl.message(
      'Blocks STUN/TURN probes to stop real public IP exposure, keeping overseas accounts and cross-border e-commerce safe',
      name: 'preventWebRtcLeakDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Protocol`
  String get protocol {
    return Intl.message('Proxy Protocol', name: 'protocol', desc: '', args: []);
  }

  /// `Smart Quick Import`
  String get quickImport {
    return Intl.message(
      'Smart Quick Import',
      name: 'quickImport',
      desc: '',
      args: [],
    );
  }

  /// `One-click import from IP:port:user:password, links and other common formats`
  String get quickImportDesc {
    return Intl.message(
      'One-click import from IP:port:user:password, links and other common formats',
      name: 'quickImportDesc',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get retest {
    return Intl.message('Check again', name: 'retest', desc: '', args: []);
  }

  /// `Entry node`
  String get roleEntry {
    return Intl.message('Entry node', name: 'roleEntry', desc: '', args: []);
  }

  /// `Landing exit`
  String get roleExit {
    return Intl.message(
      'Landing exit',
      name: 'roleExit',
      desc: 'Fluxora UI: arb/intl_ja.arb:858, arb/intl_ko.arb:858, arb/intl_fa.arb:858',
      args: [],
    );
  }

  /// `Relay node`
  String get roleRelay {
    return Intl.message('Relay node', name: 'roleRelay', desc: '', args: []);
  }

  /// `Server Address`
  String get serverAddress {
    return Intl.message(
      'Server Address',
      name: 'serverAddress',
      desc: '',
      args: [],
    );
  }

  /// `Specify a dedicated hop`
  String get specificDialerProxy {
    return Intl.message(
      'Specify a dedicated hop',
      name: 'specificDialerProxy',
      desc: 'Fluxora UI: arb/intl_ja.arb:861, arb/intl_ko.arb:861',
      args: [],
    );
  }

  /// `The system proxy is actually off`
  String get systemProxyActualOff {
    return Intl.message(
      'The system proxy is actually off',
      name: 'systemProxyActualOff',
      desc: '',
      args: [],
    );
  }

  /// `The system proxy is actually on`
  String get systemProxyActualOn {
    return Intl.message(
      'The system proxy is actually on',
      name: 'systemProxyActualOn',
      desc: '',
      args: [],
    );
  }

  /// `Actual system status`
  String get systemProxyActualStatus {
    return Intl.message(
      'Actual system status',
      name: 'systemProxyActualStatus',
      desc: '',
      args: [],
    );
  }

  /// `Checking the actual system status…`
  String get systemProxyChecking {
    return Intl.message(
      'Checking the actual system status…',
      name: 'systemProxyChecking',
      desc: '',
      args: [],
    );
  }

  /// `The system proxy is still on`
  String get systemProxyMismatchOff {
    return Intl.message(
      'The system proxy is still on',
      name: 'systemProxyMismatchOff',
      desc: '',
      args: [],
    );
  }

  /// `The setting requests the proxy on, but the system proxy is not actually on`
  String get systemProxyMismatchOn {
    return Intl.message(
      'The setting requests the proxy on, but the system proxy is not actually on',
      name: 'systemProxyMismatchOn',
      desc: '',
      args: [],
    );
  }

  /// `Cannot determine the system proxy status`
  String get systemProxyUnknown {
    return Intl.message(
      'Cannot determine the system proxy status',
      name: 'systemProxyUnknown',
      desc: '',
      args: [],
    );
  }

  /// `This platform does not support system proxy status detection`
  String get systemProxyUnsupported {
    return Intl.message(
      'This platform does not support system proxy status detection',
      name: 'systemProxyUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Test All`
  String get testAll {
    return Intl.message('Test All', name: 'testAll', desc: '', args: []);
  }

  /// `Test connectivity`
  String get testCurrentProxy {
    return Intl.message(
      'Test connectivity',
      name: 'testCurrentProxy',
      desc: '',
      args: [],
    );
  }

  /// `Checking…`
  String get testingHealth {
    return Intl.message('Checking…', name: 'testingHealth', desc: '', args: []);
  }

  /// `This device`
  String get topologyClient {
    return Intl.message(
      'This device',
      name: 'topologyClient',
      desc: '',
      args: [],
    );
  }

  /// `Entry hop`
  String get topologyHop {
    return Intl.message(
      'Entry hop',
      name: 'topologyHop',
      desc: 'Fluxora UI: arb/intl_ja.arb:874, arb/intl_ko.arb:874',
      args: [],
    );
  }

  /// `Residential landing`
  String get topologyLanding {
    return Intl.message(
      'Residential landing',
      name: 'topologyLanding',
      desc: '',
      args: [],
    );
  }

  /// `Relay node`
  String get topologyRelay {
    return Intl.message(
      'Relay node',
      name: 'topologyRelay',
      desc: '',
      args: [],
    );
  }

  /// `Target service`
  String get topologyTarget {
    return Intl.message(
      'Target service',
      name: 'topologyTarget',
      desc: '',
      args: [],
    );
  }

  /// `The system TUN is actually disabled`
  String get tunActualOff {
    return Intl.message(
      'The system TUN is actually disabled',
      name: 'tunActualOff',
      desc: '',
      args: [],
    );
  }

  /// `The system TUN is actually enabled`
  String get tunActualOn {
    return Intl.message(
      'The system TUN is actually enabled',
      name: 'tunActualOn',
      desc: '',
      args: [],
    );
  }

  /// `Actual TUN status`
  String get tunActualStatus {
    return Intl.message(
      'Actual TUN status',
      name: 'tunActualStatus',
      desc: '',
      args: [],
    );
  }

  /// `Checking the actual TUN status…`
  String get tunChecking {
    return Intl.message(
      'Checking the actual TUN status…',
      name: 'tunChecking',
      desc: '',
      args: [],
    );
  }

  /// `TUN is still enabled`
  String get tunMismatchOff {
    return Intl.message(
      'TUN is still enabled',
      name: 'tunMismatchOff',
      desc: '',
      args: [],
    );
  }

  /// `The setting requests TUN on, but the system TUN is not actually enabled`
  String get tunMismatchOn {
    return Intl.message(
      'The setting requests TUN on, but the system TUN is not actually enabled',
      name: 'tunMismatchOn',
      desc: '',
      args: [],
    );
  }

  /// `Cannot determine the actual TUN status`
  String get tunUnknown {
    return Intl.message(
      'Cannot determine the actual TUN status',
      name: 'tunUnknown',
      desc: '',
      args: [],
    );
  }

  /// `This platform does not report the actual TUN status`
  String get tunUnsupported {
    return Intl.message(
      'This platform does not report the actual TUN status',
      name: 'tunUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `UDP Forwarding`
  String get udpForwarding {
    return Intl.message(
      'UDP Forwarding',
      name: 'udpForwarding',
      desc: '',
      args: [],
    );
  }

  /// `Turn this off if the residential IP does not support UDP and causes errors`
  String get udpForwardingDesc {
    return Intl.message(
      'Turn this off if the residential IP does not support UDP and causes errors',
      name: 'udpForwardingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get username {
    return Intl.message('Username', name: 'username', desc: '', args: []);
  }

  /// `Create Empty Group`
  String get createEmptyGroup {
    return Intl.message(
      'Create Empty Group',
      name: 'createEmptyGroup',
      desc: '',
      args: [],
    );
  }

  /// `Create a new blank configuration, supporting manual entry and management of self-hosted nodes across all protocols`
  String get createEmptyGroupDesc {
    return Intl.message(
      'Create a new blank configuration, supporting manual entry and management of self-hosted nodes across all protocols',
      name: 'createEmptyGroupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Custom Nodes`
  String get customNodesDefaultName {
    return Intl.message(
      'Custom Nodes',
      name: 'customNodesDefaultName',
      desc: '',
      args: [],
    );
  }

  /// `After creating a blank group, you can manually add nodes for each protocol or import share links in bulk with one click.`
  String get createEmptyGroupHint {
    return Intl.message(
      'After creating a blank group, you can manually add nodes for each protocol or import share links in bulk with one click.',
      name: 'createEmptyGroupHint',
      desc: '',
      args: [],
    );
  }

  /// `Group Name`
  String get groupName {
    return Intl.message('Group Name', name: 'groupName', desc: '', args: []);
  }

  /// `Blank group "{name}" created, please add nodes`
  String createGroupSuccess(Object name) {
    return Intl.message(
      'Blank group "$name" created, please add nodes',
      name: 'createGroupSuccess',
      desc: '',
      args: [name],
    );
  }

  /// `Failed to create group: {error}`
  String createGroupFailed(Object error) {
    return Intl.message(
      'Failed to create group: $error',
      name: 'createGroupFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Pre-proxy & Landing Proxy · {name}`
  String profileChainDialogTitle(Object name) {
    return Intl.message(
      'Pre-proxy & Landing Proxy · $name',
      name: 'profileChainDialogTitle',
      desc: '',
      args: [name],
    );
  }

  /// `Chain routing topology preview`
  String get chainTopologyPreview {
    return Intl.message(
      'Chain routing topology preview',
      name: 'chainTopologyPreview',
      desc: '',
      args: [],
    );
  }

  /// `Device app`
  String get chainNodeDeviceApp {
    return Intl.message(
      'Device app',
      name: 'chainNodeDeviceApp',
      desc: '',
      args: [],
    );
  }

  /// `Local`
  String get chainNodeLocal {
    return Intl.message('Local', name: 'chainNodeLocal', desc: '', args: []);
  }

  /// `Pre-proxy`
  String get chainNodePreProxy {
    return Intl.message(
      'Pre-proxy',
      name: 'chainNodePreProxy',
      desc: '',
      args: [],
    );
  }

  /// `Direct (none)`
  String get chainPreProxyNone {
    return Intl.message(
      'Direct (none)',
      name: 'chainPreProxyNone',
      desc: '',
      args: [],
    );
  }

  /// `Subscription node`
  String get chainNodeSubscription {
    return Intl.message(
      'Subscription node',
      name: 'chainNodeSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Group nodes`
  String get chainNodeGroupNodes {
    return Intl.message(
      'Group nodes',
      name: 'chainNodeGroupNodes',
      desc: '',
      args: [],
    );
  }

  /// `Default (none)`
  String get chainLandingProxyNone {
    return Intl.message(
      'Default (none)',
      name: 'chainLandingProxyNone',
      desc: '',
      args: [],
    );
  }

  /// `Enable chained proxy for this subscription group`
  String get enableProfileChain {
    return Intl.message(
      'Enable chained proxy for this subscription group',
      name: 'enableProfileChain',
      desc: '',
      args: [],
    );
  }

  /// `Supports pre-proxy relay hopping and final landing exit configuration`
  String get enableProfileChainDesc {
    return Intl.message(
      'Supports pre-proxy relay hopping and final landing exit configuration',
      name: 'enableProfileChainDesc',
      desc: '',
      args: [],
    );
  }

  /// `1. Pre-proxy`
  String get preProxySectionTitle {
    return Intl.message(
      '1. Pre-proxy',
      name: 'preProxySectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Before traffic enters the subscription node, it first tunnels through the pre-proxy node. Useful for rescuing blocked nodes.`
  String get preProxySectionDesc {
    return Intl.message(
      'Before traffic enters the subscription node, it first tunnels through the pre-proxy node. Useful for rescuing blocked nodes.',
      name: 'preProxySectionDesc',
      desc: '',
      args: [],
    );
  }

  /// `None (connect directly to subscription node)`
  String get preProxyOptionNone {
    return Intl.message(
      'None (connect directly to subscription node)',
      name: 'preProxyOptionNone',
      desc: '',
      args: [],
    );
  }

  /// `✏️ Manually enter pre-proxy node name...`
  String get preProxyOptionCustom {
    return Intl.message(
      '✏️ Manually enter pre-proxy node name...',
      name: 'preProxyOptionCustom',
      desc: '',
      args: [],
    );
  }

  /// `Custom pre-proxy node name`
  String get customPreProxyName {
    return Intl.message(
      'Custom pre-proxy node name',
      name: 'customPreProxyName',
      desc: '',
      args: [],
    );
  }

  /// `2. Landing proxy`
  String get landingProxySectionTitle {
    return Intl.message(
      '2. Landing proxy',
      name: 'landingProxySectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `The subscription node acts as the pre-proxy hop, and this node becomes the final exit. Useful for hiding airport IPs, chaining WARP to avoid blocking, and unlocking AI and streaming.`
  String get landingProxySectionDesc {
    return Intl.message(
      'The subscription node acts as the pre-proxy hop, and this node becomes the final exit. Useful for hiding airport IPs, chaining WARP to avoid blocking, and unlocking AI and streaming.',
      name: 'landingProxySectionDesc',
      desc: '',
      args: [],
    );
  }

  /// `None (use subscription node as final exit)`
  String get landingProxyOptionNone {
    return Intl.message(
      'None (use subscription node as final exit)',
      name: 'landingProxyOptionNone',
      desc: '',
      args: [],
    );
  }

  /// `✏️ Manually enter landing node name...`
  String get landingProxyOptionCustom {
    return Intl.message(
      '✏️ Manually enter landing node name...',
      name: 'landingProxyOptionCustom',
      desc: '',
      args: [],
    );
  }

  /// `Custom landing node name`
  String get customLandingProxyName {
    return Intl.message(
      'Custom landing node name',
      name: 'customLandingProxyName',
      desc: '',
      args: [],
    );
  }

  /// `Pre-proxy and landing proxy settings saved`
  String get profileChainSaved {
    return Intl.message(
      'Pre-proxy and landing proxy settings saved',
      name: 'profileChainSaved',
      desc: '',
      args: [],
    );
  }

  /// `Save and apply`
  String get saveAndApply {
    return Intl.message(
      'Save and apply',
      name: 'saveAndApply',
      desc: '',
      args: [],
    );
  }

  /// `Confirm deletion`
  String get confirmDelete {
    return Intl.message(
      'Confirm deletion',
      name: 'confirmDelete',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete node "{name}"?`
  String confirmDeleteNodeMsg(Object name) {
    return Intl.message(
      'Are you sure you want to delete node "$name"?',
      name: 'confirmDeleteNodeMsg',
      desc: '',
      args: [name],
    );
  }

  /// `Node deleted: {name}`
  String nodeDeleted(Object name) {
    return Intl.message(
      'Node deleted: $name',
      name: 'nodeDeleted',
      desc: '',
      args: [name],
    );
  }

  /// `Batch import share links`
  String get batchImportShareLinks {
    return Intl.message(
      'Batch import share links',
      name: 'batchImportShareLinks',
      desc: '',
      args: [],
    );
  }

  /// `Supports single/multi-line links or YAML/JSON node snippets:`
  String get batchImportSupportHint {
    return Intl.message(
      'Supports single/multi-line links or YAML/JSON node snippets:',
      name: 'batchImportSupportHint',
      desc: '',
      args: [],
    );
  }

  /// `Paste node share links or node config (YAML/JSON) here...`
  String get batchImportPasteHint {
    return Intl.message(
      'Paste node share links or node config (YAML/JSON) here...',
      name: 'batchImportPasteHint',
      desc: '',
      args: [],
    );
  }

  /// `No valid node link could be parsed. Please check the format.`
  String get batchImportParseFailed {
    return Intl.message(
      'No valid node link could be parsed. Please check the format.',
      name: 'batchImportParseFailed',
      desc: '',
      args: [],
    );
  }

  /// `Successfully imported {count} node(s)`
  String batchImportSuccess(Object count) {
    return Intl.message(
      'Successfully imported $count node(s)',
      name: 'batchImportSuccess',
      desc: '',
      args: [count],
    );
  }

  /// `Confirm import`
  String get confirmImport {
    return Intl.message(
      'Confirm import',
      name: 'confirmImport',
      desc: '',
      args: [],
    );
  }

  /// `Node management · {name}`
  String nodeManagement(Object name) {
    return Intl.message(
      'Node management · $name',
      name: 'nodeManagement',
      desc: '',
      args: [name],
    );
  }

  /// `Delete duplicate servers`
  String get nodeDeleteDuplicates {
    return Intl.message(
      'Delete duplicate servers',
      name: 'nodeDeleteDuplicates',
      desc: '',
      args: [],
    );
  }

  /// `{count} duplicate groups found`
  String nodeDuplicatesFound(Object count) {
    return Intl.message(
      '$count duplicate groups found',
      name: 'nodeDuplicatesFound',
      desc: '',
      args: [count],
    );
  }

  /// `Delete {count} duplicate nodes`
  String nodeDuplicatesDelete(Object count) {
    return Intl.message(
      'Delete $count duplicate nodes',
      name: 'nodeDuplicatesDelete',
      desc: '',
      args: [count],
    );
  }

  /// `No duplicate servers`
  String get nodeDuplicatesNone {
    return Intl.message(
      'No duplicate servers',
      name: 'nodeDuplicatesNone',
      desc: '',
      args: [],
    );
  }

  /// `Clean unavailable configs`
  String get nodeCleanUnavailable {
    return Intl.message(
      'Clean unavailable configs',
      name: 'nodeCleanUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Delete {count} nodes that failed the last test`
  String nodeCleanUnavailableConfirm(Object count) {
    return Intl.message(
      'Delete $count nodes that failed the last test',
      name: 'nodeCleanUnavailableConfirm',
      desc: '',
      args: [count],
    );
  }

  /// `No failed nodes to clean`
  String get nodeCleanUnavailableNone {
    return Intl.message(
      'No failed nodes to clean',
      name: 'nodeCleanUnavailableNone',
      desc: '',
      args: [],
    );
  }

  /// `Update current subscription`
  String get nodeUpdateSubscription {
    return Intl.message(
      'Update current subscription',
      name: 'nodeUpdateSubscription',
      desc: '',
      args: [],
    );
  }

  /// `No matching nodes`
  String get nodeNoMatches {
    return Intl.message(
      'No matching nodes',
      name: 'nodeNoMatches',
      desc: '',
      args: [],
    );
  }

  /// `{count} nodes deleted`
  String nodeDeletedCount(Object count) {
    return Intl.message(
      '$count nodes deleted',
      name: 'nodeDeletedCount',
      desc: '',
      args: [count],
    );
  }

  /// `No nodes were removed (the profile file did not change)`
  String get nodeDeleteNoChange {
    return Intl.message(
      'No nodes were removed (the profile file did not change)',
      name: 'nodeDeleteNoChange',
      desc: '',
      args: [],
    );
  }

  /// `Search name or server`
  String get nodeSearchHint {
    return Intl.message(
      'Search name or server',
      name: 'nodeSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Failed only`
  String get nodeOnlyFailed {
    return Intl.message(
      'Failed only',
      name: 'nodeOnlyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Clear test results`
  String get nodeClearResults {
    return Intl.message(
      'Clear test results',
      name: 'nodeClearResults',
      desc: '',
      args: [],
    );
  }

  /// `All protocols`
  String get nodeAllProtocols {
    return Intl.message(
      'All protocols',
      name: 'nodeAllProtocols',
      desc: '',
      args: [],
    );
  }

  /// `Test all`
  String get nodeTestAll {
    return Intl.message('Test all', name: 'nodeTestAll', desc: '', args: []);
  }

  /// `Cancel test`
  String get nodeTestCancel {
    return Intl.message(
      'Cancel test',
      name: 'nodeTestCancel',
      desc: '',
      args: [],
    );
  }

  /// `Testing {done}/{total}`
  String nodeTestingProgress(Object done, Object total) {
    return Intl.message(
      'Testing $done/$total',
      name: 'nodeTestingProgress',
      desc: '',
      args: [done, total],
    );
  }

  /// `Default order`
  String get nodeSortDefault {
    return Intl.message(
      'Default order',
      name: 'nodeSortDefault',
      desc: '',
      args: [],
    );
  }

  /// `By name`
  String get nodeSortName {
    return Intl.message('By name', name: 'nodeSortName', desc: '', args: []);
  }

  /// `By protocol`
  String get nodeSortProtocol {
    return Intl.message(
      'By protocol',
      name: 'nodeSortProtocol',
      desc: '',
      args: [],
    );
  }

  /// `By latency`
  String get nodeSortDelay {
    return Intl.message(
      'By latency',
      name: 'nodeSortDelay',
      desc: '',
      args: [],
    );
  }

  /// `Apply this profile before running URL tests`
  String get nodeTestUnavailable {
    return Intl.message(
      'Apply this profile before running URL tests',
      name: 'nodeTestUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Batch import links`
  String get batchImportLinks {
    return Intl.message(
      'Batch import links',
      name: 'batchImportLinks',
      desc: '',
      args: [],
    );
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Manually add node`
  String get manualAddNode {
    return Intl.message(
      'Manually add node',
      name: 'manualAddNode',
      desc: '',
      args: [],
    );
  }

  /// `No nodes in this group yet`
  String get noNodesInGroup {
    return Intl.message(
      'No nodes in this group yet',
      name: 'noNodesInGroup',
      desc: '',
      args: [],
    );
  }

  /// `Tap "Manually add node" at the bottom right or "Batch import links" at the top right`
  String get noNodesInGroupHint {
    return Intl.message(
      'Tap "Manually add node" at the bottom right or "Batch import links" at the top right',
      name: 'noNodesInGroupHint',
      desc: '',
      args: [],
    );
  }

  /// `Import share links`
  String get importShareLinks {
    return Intl.message(
      'Import share links',
      name: 'importShareLinks',
      desc: '',
      args: [],
    );
  }

  /// `Manual entry`
  String get manualEntry {
    return Intl.message(
      'Manual entry',
      name: 'manualEntry',
      desc: '',
      args: [],
    );
  }

  /// `Unnamed node`
  String get unnamedNode {
    return Intl.message(
      'Unnamed node',
      name: 'unnamedNode',
      desc: '',
      args: [],
    );
  }

  /// `Custom config node`
  String get customConfigNode {
    return Intl.message(
      'Custom config node',
      name: 'customConfigNode',
      desc: '',
      args: [],
    );
  }

  /// `Delete node`
  String get deleteNode {
    return Intl.message('Delete node', name: 'deleteNode', desc: '', args: []);
  }

  /// `Node protocol`
  String get nodeProtocol {
    return Intl.message(
      'Node protocol',
      name: 'nodeProtocol',
      desc: '',
      args: [],
    );
  }

  /// `Enter or paste a complete node YAML or JSON config snippet here:`
  String get customConfigHintText {
    return Intl.message(
      'Enter or paste a complete node YAML or JSON config snippet here:',
      name: 'customConfigHintText',
      desc: '',
      args: [],
    );
  }

  /// `Custom config (YAML / JSON)`
  String get customConfigLabel {
    return Intl.message(
      'Custom config (YAML / JSON)',
      name: 'customConfigLabel',
      desc: '',
      args: [],
    );
  }

  /// `Node name`
  String get nodeNameLabel {
    return Intl.message('Node name', name: 'nodeNameLabel', desc: '', args: []);
  }

  /// `e.g. Hong Kong 01 - {proto}`
  String nodeNameHint(Object proto) {
    return Intl.message(
      'e.g. Hong Kong 01 - $proto',
      name: 'nodeNameHint',
      desc: '',
      args: [proto],
    );
  }

  /// `Server address`
  String get serverAddressLabel {
    return Intl.message(
      'Server address',
      name: 'serverAddressLabel',
      desc: '',
      args: [],
    );
  }

  /// `IP or domain`
  String get serverAddressHint {
    return Intl.message(
      'IP or domain',
      name: 'serverAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get portLabel {
    return Intl.message('Port', name: 'portLabel', desc: '', args: []);
  }

  /// `Private key`
  String get privateKey {
    return Intl.message('Private key', name: 'privateKey', desc: '', args: []);
  }

  /// `PSK pre-shared key`
  String get pskKey {
    return Intl.message(
      'PSK pre-shared key',
      name: 'pskKey',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get passwordAuth {
    return Intl.message('Password', name: 'passwordAuth', desc: '', args: []);
  }

  /// `Juicity password (fill UUID above)`
  String get juicityPassword {
    return Intl.message(
      'Juicity password (fill UUID above)',
      name: 'juicityPassword',
      desc: '',
      args: [],
    );
  }

  /// `Username (optional)`
  String get usernameOptional {
    return Intl.message(
      'Username (optional)',
      name: 'usernameOptional',
      desc: '',
      args: [],
    );
  }

  /// `Network`
  String get networkLabel {
    return Intl.message('Network', name: 'networkLabel', desc: '', args: []);
  }

  /// `Security/TLS`
  String get securityLabel {
    return Intl.message(
      'Security/TLS',
      name: 'securityLabel',
      desc: '',
      args: [],
    );
  }

  /// `None (plaintext)`
  String get securityNonePlain {
    return Intl.message(
      'None (plaintext)',
      name: 'securityNonePlain',
      desc: '',
      args: [],
    );
  }

  /// `Obfs mode`
  String get obfsModeLabel {
    return Intl.message('Obfs mode', name: 'obfsModeLabel', desc: '', args: []);
  }

  /// `None (off)`
  String get obfsNoneOff {
    return Intl.message('None (off)', name: 'obfsNoneOff', desc: '', args: []);
  }

  /// `Snell version`
  String get snellVersion {
    return Intl.message(
      'Snell version',
      name: 'snellVersion',
      desc: '',
      args: [],
    );
  }

  /// `REALITY public key`
  String get realityPublicKey {
    return Intl.message(
      'REALITY public key',
      name: 'realityPublicKey',
      desc: '',
      args: [],
    );
  }

  /// `SNI (ServerName / camouflage domain)`
  String get sniLabel {
    return Intl.message(
      'SNI (ServerName / camouflage domain)',
      name: 'sniLabel',
      desc: '',
      args: [],
    );
  }

  /// `Leave blank to default to the server address`
  String get sniHint {
    return Intl.message(
      'Leave blank to default to the server address',
      name: 'sniHint',
      desc: '',
      args: [],
    );
  }

  /// `Cipher`
  String get cipherLabel {
    return Intl.message('Cipher', name: 'cipherLabel', desc: '', args: []);
  }

  /// `Up`
  String get upLabel {
    return Intl.message('Up', name: 'upLabel', desc: '', args: []);
  }

  /// `Down`
  String get downLabel {
    return Intl.message('Down', name: 'downLabel', desc: '', args: []);
  }

  /// `Peer public key`
  String get peerPublicKey {
    return Intl.message(
      'Peer public key',
      name: 'peerPublicKey',
      desc: '',
      args: [],
    );
  }

  /// `Local IP`
  String get localIpLabel {
    return Intl.message('Local IP', name: 'localIpLabel', desc: '', args: []);
  }

  /// `AmneziaWG 2/3 obfuscation parameters (Jc / Jmin / Jmax / S1 / S2 / H1-H4)`
  String get amneziaObfsParams {
    return Intl.message(
      'AmneziaWG 2/3 obfuscation parameters (Jc / Jmin / Jmax / S1 / S2 / H1-H4)',
      name: 'amneziaObfsParams',
      desc: '',
      args: [],
    );
  }

  /// `Jc (junk packet count)`
  String get jcLabel {
    return Intl.message(
      'Jc (junk packet count)',
      name: 'jcLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enable UDP forwarding`
  String get enableUdpForwarding {
    return Intl.message(
      'Enable UDP forwarding',
      name: 'enableUdpForwarding',
      desc: '',
      args: [],
    );
  }

  /// `UDP over TCP (UoT)`
  String get enableUdpOverTcp {
    return Intl.message(
      'UDP over TCP (UoT)',
      name: 'enableUdpOverTcp',
      desc: '',
      args: [],
    );
  }

  /// `Skip certificate verification`
  String get skipCertVerify {
    return Intl.message(
      'Skip certificate verification',
      name: 'skipCertVerify',
      desc: '',
      args: [],
    );
  }

  /// `Fixes self-signed certificate or TLS handshake errors`
  String get skipCertVerifyDesc {
    return Intl.message(
      'Fixes self-signed certificate or TLS handshake errors',
      name: 'skipCertVerifyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the server address`
  String get serverAddressRequired {
    return Intl.message(
      'Please enter the server address',
      name: 'serverAddressRequired',
      desc: '',
      args: [],
    );
  }

  /// `Node added: {name}`
  String nodeAdded(Object name) {
    return Intl.message(
      'Node added: $name',
      name: 'nodeAdded',
      desc: '',
      args: [name],
    );
  }

  /// `Save node`
  String get saveNode {
    return Intl.message('Save node', name: 'saveNode', desc: '', args: []);
  }

  /// `Network Detection URL`
  String get networkDetectionUrl {
    return Intl.message(
      'Network Detection URL',
      name: 'networkDetectionUrl',
      desc: '',
      args: [],
    );
  }

  /// `IP Risk Intel`
  String get ipRiskIntel {
    return Intl.message(
      'IP Risk Intel',
      name: 'ipRiskIntel',
      desc: '',
      args: [],
    );
  }

  /// `Your IP is sent to IPure / IPQuery for this lookup.`
  String get ipRiskPrivacyNote {
    return Intl.message(
      'Your IP is sent to IPure / IPQuery for this lookup.',
      name: 'ipRiskPrivacyNote',
      desc: '',
      args: [],
    );
  }

  /// `Enable lookup`
  String get ipRiskEnable {
    return Intl.message(
      'Enable lookup',
      name: 'ipRiskEnable',
      desc: '',
      args: [],
    );
  }

  /// `Not flagged`
  String get ipRiskNotFlagged {
    return Intl.message(
      'Not flagged',
      name: 'ipRiskNotFlagged',
      desc: '',
      args: [],
    );
  }

  /// `Stale — not real-time`
  String get ipRiskStale {
    return Intl.message(
      'Stale — not real-time',
      name: 'ipRiskStale',
      desc: 'Fluxora UI: arb/intl_fa.arb:1002',
      args: [],
    );
  }

  /// `Native IP`
  String get ipRiskNativeType {
    return Intl.message(
      'Native IP',
      name: 'ipRiskNativeType',
      desc: '',
      args: [],
    );
  }

  /// `Unknown Limits`
  String get ipRiskUnknownNotes {
    return Intl.message(
      'Unknown Limits',
      name: 'ipRiskUnknownNotes',
      desc: '',
      args: [],
    );
  }

  /// `Customise Fields`
  String get ipRiskFieldsTitle {
    return Intl.message(
      'Customise Fields',
      name: 'ipRiskFieldsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Risk Markers`
  String get fieldMarkers {
    return Intl.message(
      'Risk Markers',
      name: 'fieldMarkers',
      desc: '',
      args: [],
    );
  }

  /// `Purity Score`
  String get fieldScore {
    return Intl.message('Purity Score', name: 'fieldScore', desc: '', args: []);
  }

  /// `Scenario Scores`
  String get fieldScenarios {
    return Intl.message(
      'Scenario Scores',
      name: 'fieldScenarios',
      desc: '',
      args: [],
    );
  }

  /// `Native IP`
  String get fieldNativeType {
    return Intl.message(
      'Native IP',
      name: 'fieldNativeType',
      desc: '',
      args: [],
    );
  }

  /// `Usage Type`
  String get fieldUsageType {
    return Intl.message(
      'Usage Type',
      name: 'fieldUsageType',
      desc: '',
      args: [],
    );
  }

  /// `ASN`
  String get fieldAsn {
    return Intl.message('ASN', name: 'fieldAsn', desc: '', args: []);
  }

  /// `Abuse Reports`
  String get fieldAbuse {
    return Intl.message(
      'Abuse Reports',
      name: 'fieldAbuse',
      desc: '',
      args: [],
    );
  }

  /// `Blocklists`
  String get fieldBlocklists {
    return Intl.message(
      'Blocklists',
      name: 'fieldBlocklists',
      desc: '',
      args: [],
    );
  }

  /// `Unknowns`
  String get fieldUnknownNotes {
    return Intl.message(
      'Unknowns',
      name: 'fieldUnknownNotes',
      desc: '',
      args: [],
    );
  }

  /// `VPN`
  String get ipRiskVpn {
    return Intl.message('VPN', name: 'ipRiskVpn', desc: '', args: []);
  }

  /// `Proxy`
  String get ipRiskProxy {
    return Intl.message('Proxy', name: 'ipRiskProxy', desc: '', args: []);
  }

  /// `Tor`
  String get ipRiskTor {
    return Intl.message('Tor', name: 'ipRiskTor', desc: '', args: []);
  }

  /// `Hosting/DC`
  String get ipRiskHosting {
    return Intl.message(
      'Hosting/DC',
      name: 'ipRiskHosting',
      desc: '',
      args: [],
    );
  }

  /// `Relay`
  String get ipRiskRelay {
    return Intl.message('Relay', name: 'ipRiskRelay', desc: '', args: []);
  }

  /// `Mobile`
  String get ipRiskMobile {
    return Intl.message('Mobile', name: 'ipRiskMobile', desc: '', args: []);
  }

  /// `Bogon`
  String get ipRiskBogon {
    return Intl.message('Bogon', name: 'ipRiskBogon', desc: '', args: []);
  }

  /// `Search bot`
  String get ipRiskSearchEngineBot {
    return Intl.message(
      'Search bot',
      name: 'ipRiskSearchEngineBot',
      desc: '',
      args: [],
    );
  }

  /// `Abuse reports`
  String get ipRiskAbuse {
    return Intl.message(
      'Abuse reports',
      name: 'ipRiskAbuse',
      desc: '',
      args: [],
    );
  }

  /// `Blocklists`
  String get ipRiskBlocklists {
    return Intl.message(
      'Blocklists',
      name: 'ipRiskBlocklists',
      desc: '',
      args: [],
    );
  }

  /// `What this data cannot tell`
  String get ipRiskLimits {
    return Intl.message(
      'What this data cannot tell',
      name: 'ipRiskLimits',
      desc: '',
      args: [],
    );
  }

  /// `Open full report`
  String get ipRiskOpenReport {
    return Intl.message(
      'Open full report',
      name: 'ipRiskOpenReport',
      desc: '',
      args: [],
    );
  }

  /// `IPure has no report available without authorization for this address.`
  String get ipRiskNoPublicReport {
    return Intl.message(
      'IPure has no report available without authorization for this address.',
      name: 'ipRiskNoPublicReport',
      desc: '',
      args: [],
    );
  }

  /// `Query limit reached. Try again later.`
  String get ipRiskRateLimited {
    return Intl.message(
      'Query limit reached. Try again later.',
      name: 'ipRiskRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `Lookup failed`
  String get ipRiskFailed {
    return Intl.message(
      'Lookup failed',
      name: 'ipRiskFailed',
      desc: '',
      args: [],
    );
  }

  /// `Source Purity Score`
  String get ipRiskScore {
    return Intl.message(
      'Source Purity Score',
      name: 'ipRiskScore',
      desc: '',
      args: [],
    );
  }

  /// `Assessment`
  String get ipRiskVerdict {
    return Intl.message(
      'Assessment',
      name: 'ipRiskVerdict',
      desc: '',
      args: [],
    );
  }

  /// `Score Factors`
  String get ipRiskFactors {
    return Intl.message(
      'Score Factors',
      name: 'ipRiskFactors',
      desc: '',
      args: [],
    );
  }

  /// `Scenario Scores`
  String get ipRiskScenarios {
    return Intl.message(
      'Scenario Scores',
      name: 'ipRiskScenarios',
      desc: '',
      args: [],
    );
  }

  /// `AI Services`
  String get scenarioAi {
    return Intl.message('AI Services', name: 'scenarioAi', desc: '', args: []);
  }

  /// `Social Sign-up`
  String get scenarioSocial {
    return Intl.message(
      'Social Sign-up',
      name: 'scenarioSocial',
      desc: '',
      args: [],
    );
  }

  /// `Streaming`
  String get scenarioStreaming {
    return Intl.message(
      'Streaming',
      name: 'scenarioStreaming',
      desc: '',
      args: [],
    );
  }

  /// `Gaming`
  String get scenarioGaming {
    return Intl.message('Gaming', name: 'scenarioGaming', desc: '', args: []);
  }

  /// `E-commerce`
  String get scenarioEcommerce {
    return Intl.message(
      'E-commerce',
      name: 'scenarioEcommerce',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get scenarioEmail {
    return Intl.message('Email', name: 'scenarioEmail', desc: '', args: []);
  }

  /// `Intelligence Analytics`
  String get chainIntelAnalytics {
    return Intl.message(
      'Intelligence Analytics',
      name: 'chainIntelAnalytics',
      desc: '',
      args: [],
    );
  }

  /// `Avg Latency`
  String get chainAvgLatency {
    return Intl.message(
      'Avg Latency',
      name: 'chainAvgLatency',
      desc: '',
      args: [],
    );
  }

  /// `Top Failure Reason`
  String get chainTopFailureReason {
    return Intl.message(
      'Top Failure Reason',
      name: 'chainTopFailureReason',
      desc: '',
      args: [],
    );
  }

  /// `Node Reliability`
  String get chainNodeReliability {
    return Intl.message(
      'Node Reliability',
      name: 'chainNodeReliability',
      desc: '',
      args: [],
    );
  }

  /// `Health Score`
  String get chainHealthScore {
    return Intl.message(
      'Health Score',
      name: 'chainHealthScore',
      desc: '',
      args: [],
    );
  }

  /// `Decision Support`
  String get chainDecisionSupport {
    return Intl.message(
      'Decision Support',
      name: 'chainDecisionSupport',
      desc: '',
      args: [],
    );
  }

  /// `Chain Diagnostic`
  String get chainDiagnosticTitle {
    return Intl.message(
      'Chain Diagnostic',
      name: 'chainDiagnosticTitle',
      desc: '',
      args: [],
    );
  }

  /// `Health`
  String get chainHealthLabel {
    return Intl.message('Health', name: 'chainHealthLabel', desc: '', args: []);
  }

  /// `Events`
  String get chainEventsLabel {
    return Intl.message('Events', name: 'chainEventsLabel', desc: '', args: []);
  }

  /// `Failures`
  String get chainFailuresLabel {
    return Intl.message(
      'Failures',
      name: 'chainFailuresLabel',
      desc: '',
      args: [],
    );
  }

  /// `Export Report`
  String get chainExportReport {
    return Intl.message(
      'Export Report',
      name: 'chainExportReport',
      desc: '',
      args: [],
    );
  }

  /// `Exporting...`
  String get chainExporting {
    return Intl.message(
      'Exporting...',
      name: 'chainExporting',
      desc: '',
      args: [],
    );
  }

  /// `Chain Support`
  String get chainSupportTitle {
    return Intl.message(
      'Chain Support',
      name: 'chainSupportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Package Ready`
  String get chainPackageReady {
    return Intl.message(
      'Package Ready',
      name: 'chainPackageReady',
      desc: '',
      args: [],
    );
  }

  /// `Generated on`
  String get chainGeneratedOn {
    return Intl.message(
      'Generated on',
      name: 'chainGeneratedOn',
      desc: '',
      args: [],
    );
  }

  /// `Open Folder`
  String get chainOpenFolder {
    return Intl.message(
      'Open Folder',
      name: 'chainOpenFolder',
      desc: '',
      args: [],
    );
  }

  /// `Share`
  String get chainShareLabel {
    return Intl.message('Share', name: 'chainShareLabel', desc: '', args: []);
  }

  /// `Diagnostic Package`
  String get chainDiagnosticPackage {
    return Intl.message(
      'Diagnostic Package',
      name: 'chainDiagnosticPackage',
      desc: '',
      args: [],
    );
  }

  /// `Create Support Package`
  String get chainCreateSupportPackage {
    return Intl.message(
      'Create Support Package',
      name: 'chainCreateSupportPackage',
      desc: '',
      args: [],
    );
  }

  /// `Creating...`
  String get chainCreatingPackage {
    return Intl.message(
      'Creating...',
      name: 'chainCreatingPackage',
      desc: '',
      args: [],
    );
  }

  /// `Network Type`
  String get networkType {
    return Intl.message(
      'Network Type',
      name: 'networkType',
      desc: '',
      args: [],
    );
  }

  /// `Intranet & Gateway`
  String get intranetAndGateway {
    return Intl.message(
      'Intranet & Gateway',
      name: 'intranetAndGateway',
      desc: '',
      args: [],
    );
  }

  /// `Interface`
  String get networkInterface {
    return Intl.message(
      'Interface',
      name: 'networkInterface',
      desc: '',
      args: [],
    );
  }

  /// `Default Gateway`
  String get defaultGateway {
    return Intl.message(
      'Default Gateway',
      name: 'defaultGateway',
      desc: '',
      args: [],
    );
  }

  /// `System DNS`
  String get systemDns {
    return Intl.message('System DNS', name: 'systemDns', desc: '', args: []);
  }

  /// `Open Gateway`
  String get openGateway {
    return Intl.message(
      'Open Gateway',
      name: 'openGateway',
      desc: '',
      args: [],
    );
  }

  /// `LAN Share Address`
  String get lanShareAddress {
    return Intl.message(
      'LAN Share Address',
      name: 'lanShareAddress',
      desc: '',
      args: [],
    );
  }

  /// `Prevent DNS leak`
  String get preventDnsLeak {
    return Intl.message(
      'Prevent DNS leak',
      name: 'preventDnsLeak',
      desc: '',
      args: [],
    );
  }

  /// `Keeps DNS inside the tunnel and replaces router or ISP resolvers with public DoH, so the local network never sees your domains.`
  String get preventDnsLeakDesc {
    return Intl.message(
      'Keeps DNS inside the tunnel and replaces router or ISP resolvers with public DoH, so the local network never sees your domains.',
      name: 'preventDnsLeakDesc',
      desc: '',
      args: [],
    );
  }

  /// `0 (default 2408)`
  String get warpStr0 {
    return Intl.message(
      '0 (default 2408)',
      name: 'warpStr0',
      desc: '0 (默认 2408)',
      args: [],
    );
  }

  /// `1280 (recommended, best for UDP)`
  String get warpStr1 {
    return Intl.message(
      '1280 (recommended, best for UDP)',
      name: 'warpStr1',
      desc: '1280 (推荐，UDP代理最优)',
      args: [],
    );
  }

  /// `1360 (balanced)`
  String get warpStr2 {
    return Intl.message(
      '1360 (balanced)',
      name: 'warpStr2',
      desc: '1360 (适中)',
      args: [],
    );
  }

  /// `1420 (standard)`
  String get warpStr3 {
    return Intl.message(
      '1420 (standard)',
      name: 'warpStr3',
      desc: '1420 (标准)',
      args: [],
    );
  }

  /// `AI and streaming unlock`
  String get warpStr4 {
    return Intl.message(
      'AI and streaming unlock',
      name: 'warpStr4',
      desc: 'AI 与流媒体解锁',
      args: [],
    );
  }

  /// `Cloudflare peer public key`
  String get warpStr5 {
    return Intl.message(
      'Cloudflare peer public key',
      name: 'warpStr5',
      desc: 'Cloudflare 对端公钥',
      args: [],
    );
  }

  /// `DIRECT (connect to Cloudflare directly)`
  String get warpStr6 {
    return Intl.message(
      'DIRECT (connect to Cloudflare directly)',
      name: 'warpStr6',
      desc: 'DIRECT (直连 Cloudflare)',
      args: [],
    );
  }

  /// `Google region-leak check`
  String get warpStr7 {
    return Intl.message(
      'Google region-leak check',
      name: 'warpStr7',
      desc: 'Google 防送中评定',
      args: [],
    );
  }

  /// `MTU set to 1280 (recommended)`
  String get warpStr8 {
    return Intl.message(
      'MTU set to 1280 (recommended)',
      name: 'warpStr8',
      desc: 'MTU 已设为 1280 (推荐)',
      args: [],
    );
  }

  /// `MTU set to 1360`
  String get warpStr9 {
    return Intl.message(
      'MTU set to 1360',
      name: 'warpStr9',
      desc: 'MTU 已设为 1360',
      args: [],
    );
  }

  /// `MTU set to 1420 (standard)`
  String get warpStr10 {
    return Intl.message(
      'MTU set to 1420 (standard)',
      name: 'warpStr10',
      desc: 'MTU 已设为 1420 (标准)',
      args: [],
    );
  }

  /// `WARP credentials and details`
  String get warpStr11 {
    return Intl.message(
      'WARP credentials and details',
      name: 'warpStr11',
      desc: 'WARP 凭据与高级详情',
      args: [],
    );
  }

  /// `WARP reset to its default configuration`
  String get warpStr12 {
    return Intl.message(
      'WARP reset to its default configuration',
      name: 'warpStr12',
      desc: 'WARP 已重置为初始默认配置',
      args: [],
    );
  }

  /// `WARP routing mode`
  String get warpStr13 {
    return Intl.message(
      'WARP routing mode',
      name: 'warpStr13',
      desc: 'WARP 路由模式',
      args: [],
    );
  }

  /// `WARP+ activation (warp=plus)`
  String get warpStr14 {
    return Intl.message(
      'WARP+ activation (warp=plus)',
      name: 'warpStr14',
      desc: 'WARP+ 极速加速激活 (warp=plus)',
      args: [],
    );
  }

  /// `WireGuard keys`
  String get warpStr15 {
    return Intl.message(
      'WireGuard keys',
      name: 'warpStr15',
      desc: 'WireGuard 密钥信息',
      args: [],
    );
  }

  /// `auto (default)`
  String get warpStr16 {
    return Intl.message(
      'auto (default)',
      name: 'warpStr16',
      desc: 'auto (默认)',
      args: [],
    );
  }

  /// `auto, or e.g. 162.159.193.1`
  String get warpStr17 {
    return Intl.message(
      'auto, or e.g. 162.159.193.1',
      name: 'warpStr17',
      desc: 'auto 或例如 162.159.193.1',
      args: [],
    );
  }

  /// `⚠️ Region may be exposed`
  String get warpStr18 {
    return Intl.message(
      '⚠️ Region may be exposed',
      name: 'warpStr18',
      desc: '⚠️ 可能送中',
      args: [],
    );
  }

  /// `Check WARP status`
  String get warpStr19 {
    return Intl.message(
      'Check WARP status',
      name: 'warpStr19',
      desc: '一键检测 WARP 真实状态',
      args: [],
    );
  }

  /// `⚡ Follow main selector (recommended)`
  String get warpStr20 {
    return Intl.message(
      '⚡ Follow main selector (recommended)',
      name: 'warpStr20',
      desc: '⚡ 跟随后台主选择 (推荐)',
      args: [],
    );
  }

  /// `⚡ Follow main selector (uses the active provider node)`
  String get warpStr21 {
    return Intl.message(
      '⚡ Follow main selector (uses the active provider node)',
      name: 'warpStr21',
      desc: '⚡ 跟随后台主选择 (自动匹配当前机场节点)',
      args: [],
    );
  }

  /// `⚪ Local key pair`
  String get warpStr22 {
    return Intl.message(
      '⚪ Local key pair',
      name: 'warpStr22',
      desc: '⚪ 本地密钥对',
      args: [],
    );
  }

  /// `✈️ WARP dialer`
  String get warpStr23 {
    return Intl.message(
      '✈️ WARP dialer',
      name: 'warpStr23',
      desc: '✈️ WARP跳板',
      args: [],
    );
  }

  /// `Optimize`
  String get warpStr24 {
    return Intl.message('Optimize', name: 'warpStr24', desc: '一键优选', args: []);
  }

  /// `Generate an X25519 key pair and register with Cloudflare`
  String get warpStr25 {
    return Intl.message(
      'Generate an X25519 key pair and register with Cloudflare',
      name: 'warpStr25',
      desc: '一键生成 X25519 密钥对并向 Cloudflare 注册设备',
      args: [],
    );
  }

  /// `Run diagnostics`
  String get warpStr26 {
    return Intl.message(
      'Run diagnostics',
      name: 'warpStr26',
      desc: '一键诊断检测',
      args: [],
    );
  }

  /// `Same view as the switch card, with live latency`
  String get warpStr27 {
    return Intl.message(
      'Same view as the switch card, with live latency',
      name: 'warpStr27',
      desc: '与切换卡片相同的界面，可看到实时延迟',
      args: [],
    );
  }

  /// `Choose from node list…`
  String get warpStr28 {
    return Intl.message(
      'Choose from node list…',
      name: 'warpStr28',
      desc: '从节点列表选择…',
      args: [],
    );
  }

  /// `Preferred IP`
  String get warpStr29 {
    return Intl.message(
      'Preferred IP',
      name: 'warpStr29',
      desc: '优选 IP',
      args: [],
    );
  }

  /// `Preferred IP / hostname`
  String get warpStr30 {
    return Intl.message(
      'Preferred IP / hostname',
      name: 'warpStr30',
      desc: '优选 IP / 域名',
      args: [],
    );
  }

  /// `Preferred IP saved`
  String get warpStr31 {
    return Intl.message(
      'Preferred IP saved',
      name: 'warpStr31',
      desc: '优选 IP 已保存',
      args: [],
    );
  }

  /// `Preferred IP reset to auto`
  String get warpStr32 {
    return Intl.message(
      'Preferred IP reset to auto',
      name: 'warpStr32',
      desc: '优选 IP 已重置为 auto',
      args: [],
    );
  }

  /// `Preferred IP scan`
  String get warpStr33 {
    return Intl.message(
      'Preferred IP scan',
      name: 'warpStr33',
      desc: '优选 IP 扫描',
      args: [],
    );
  }

  /// `The preferred IP is the entry address; it affects speed and stability.`
  String get warpStr34 {
    return Intl.message(
      'The preferred IP is the entry address; it affects speed and stability.',
      name: 'warpStr34',
      desc: '优选 IP 改变的是「入口地址」，影响速度与稳定性；',
      args: [],
    );
  }

  /// `How it works`
  String get warpStr35 {
    return Intl.message(
      'How it works',
      name: 'warpStr35',
      desc: '使用指南与原理解释',
      args: [],
    );
  }

  /// `Use the fastest`
  String get warpStr36 {
    return Intl.message(
      'Use the fastest',
      name: 'warpStr36',
      desc: '使用最快',
      args: [],
    );
  }

  /// `Save`
  String get warpStr37 {
    return Intl.message('Save', name: 'warpStr37', desc: '保存', args: []);
  }

  /// `Close`
  String get warpStr38 {
    return Intl.message('Close', name: 'warpStr38', desc: '关闭', args: []);
  }

  /// `The exit IP is chosen by Cloudflare's nearest routing and does not change.`
  String get warpStr39 {
    return Intl.message(
      'The exit IP is chosen by Cloudflare\'s nearest routing and does not change.',
      name: 'warpStr39',
      desc: '出口 IP 由 Cloudflare 就近调度决定，不会因此变化。',
      args: [],
    );
  }

  /// `Real exit IP`
  String get warpStr40 {
    return Intl.message(
      'Real exit IP',
      name: 'warpStr40',
      desc: '出口真实 IP',
      args: [],
    );
  }

  /// `Dialer proxy`
  String get warpStr41 {
    return Intl.message(
      'Dialer proxy',
      name: 'warpStr41',
      desc: '前置跳板代理 (Dialer-Proxy)',
      args: [],
    );
  }

  /// `Cancel`
  String get warpStr42 {
    return Intl.message('Cancel', name: 'warpStr42', desc: '取消', args: []);
  }

  /// `Enable WARP`
  String get warpStr43 {
    return Intl.message(
      'Enable WARP',
      name: 'warpStr43',
      desc: '启用 WARP',
      args: [],
    );
  }

  /// `Client public key`
  String get warpStr44 {
    return Intl.message(
      'Client public key',
      name: 'warpStr44',
      desc: '客户端公钥 (PublicKey)',
      args: [],
    );
  }

  /// `Client private key`
  String get warpStr45 {
    return Intl.message(
      'Client private key',
      name: 'warpStr45',
      desc: '客户端私钥 (PrivateKey)',
      args: [],
    );
  }

  /// `Client reserved bytes`
  String get warpStr46 {
    return Intl.message(
      'Client reserved bytes',
      name: 'warpStr46',
      desc: '客户端预留字段 (Reserved)',
      args: [],
    );
  }

  /// `No rules yet - with no rules nothing is routed in this mode`
  String get warpStr47 {
    return Intl.message(
      'No rules yet - with no rules nothing is routed in this mode',
      name: 'warpStr47',
      desc: '尚未添加规则 —— 此模式下规则为空则不分流',
      args: [],
    );
  }

  /// `Not verified yet`
  String get warpStr48 {
    return Intl.message(
      'Not verified yet',
      name: 'warpStr48',
      desc: '尚未进行真实有效性检测',
      args: [],
    );
  }

  /// `Key saved; it applies on the next handshake or registration`
  String get warpStr49 {
    return Intl.message(
      'Key saved; it applies on the next handshake or registration',
      name: 'warpStr49',
      desc: '已保存密钥，将在下次握手或注册时生效',
      args: [],
    );
  }

  /// `WARP disabled`
  String get warpStr50 {
    return Intl.message(
      'WARP disabled',
      name: 'warpStr50',
      desc: '已关闭 WARP',
      args: [],
    );
  }

  /// `Cloudflare WARP enabled`
  String get warpStr51 {
    return Intl.message(
      'Cloudflare WARP enabled',
      name: 'warpStr51',
      desc: '已启用 Cloudflare WARP',
      args: [],
    );
  }

  /// `WARP enabled`
  String get warpStr52 {
    return Intl.message(
      'WARP enabled',
      name: 'warpStr52',
      desc: '已开启 WARP',
      args: [],
    );
  }

  /// `License key cleared`
  String get warpStr53 {
    return Intl.message(
      'License key cleared',
      name: 'warpStr53',
      desc: '已清除许可证密钥',
      args: [],
    );
  }

  /// `Set to follow the main selector`
  String get warpStr54 {
    return Intl.message(
      'Set to follow the main selector',
      name: 'warpStr54',
      desc: '已设为跟随后台主选择',
      args: [],
    );
  }

  /// `Curve25519 key pair regenerated`
  String get warpStr55 {
    return Intl.message(
      'Curve25519 key pair regenerated',
      name: 'warpStr55',
      desc: '已重新生成 Curve25519 密钥对',
      args: [],
    );
  }

  /// `Reset to the default: route WARP through the proxy`
  String get warpStr56 {
    return Intl.message(
      'Reset to the default: route WARP through the proxy',
      name: 'warpStr56',
      desc: '已重置为默认「通过代理路由 WARP」',
      args: [],
    );
  }

  /// `Mode: route the proxy through WARP. Every provider node is chained through the WARP tunnel, which rescues nodes blocked by the GFW. No dialer needs to be chosen.`
  String get warpStr57 {
    return Intl.message(
      'Mode: route the proxy through WARP. Every provider node is chained through the WARP tunnel, which rescues nodes blocked by the GFW. No dialer needs to be chosen.',
      name: 'warpStr57',
      desc: '当前为「通过 WARP 路由代理」模式：所有机场代理节点均自动级联经由 WARP 隧道出境连接，能有效拯救被 GFW 阻断的节点，无需额外选择前置跳板。',
      args: [],
    );
  }

  /// `Not checked`
  String get warpStr58 {
    return Intl.message(
      'Not checked',
      name: 'warpStr58',
      desc: '待检测',
      args: [],
    );
  }

  /// `For the cleanest result, turn the proxy off before scanning.`
  String get warpStr59 {
    return Intl.message(
      'For the cleanest result, turn the proxy off before scanning.',
      name: 'warpStr59',
      desc: '想拿到最干净的数值，可先关闭代理再扫描。',
      args: [],
    );
  }

  /// `Note: latency measured with the proxy on includes tunnel overhead.`
  String get warpStr60 {
    return Intl.message(
      'Note: latency measured with the proxy on includes tunnel overhead.',
      name: 'warpStr60',
      desc: '提示：开启代理时测得的延迟包含隧道开销。',
      args: [],
    );
  }

  /// `Not enabled`
  String get warpStr61 {
    return Intl.message(
      'Not enabled',
      name: 'warpStr61',
      desc: '未启用',
      args: [],
    );
  }

  /// `Not set`
  String get warpStr62 {
    return Intl.message('Not set', name: 'warpStr62', desc: '未设置', args: []);
  }

  /// `Provider nodes`
  String get warpStr63 {
    return Intl.message(
      'Provider nodes',
      name: 'warpStr63',
      desc: '机场代理节点',
      args: [],
    );
  }

  /// `Show full WireGuard keys`
  String get warpStr64 {
    return Intl.message(
      'Show full WireGuard keys',
      name: 'warpStr64',
      desc: '查看完整 WireGuard 密钥',
      args: [],
    );
  }

  /// `Checking…`
  String get warpStr65 {
    return Intl.message(
      'Checking…',
      name: 'warpStr65',
      desc: '检测中...',
      args: [],
    );
  }

  /// `Registering the device with Cloudflare and generating keys…`
  String get warpStr66 {
    return Intl.message(
      'Registering the device with Cloudflare and generating keys…',
      name: 'warpStr66',
      desc: '正在向 Cloudflare 官方注册设备并生成密钥...',
      args: [],
    );
  }

  /// `Running diagnostics…`
  String get warpStr67 {
    return Intl.message(
      'Running diagnostics…',
      name: 'warpStr67',
      desc: '正在深度诊断...',
      args: [],
    );
  }

  /// `Generating an X25519 key and registering the device…`
  String get warpStr68 {
    return Intl.message(
      'Generating an X25519 key and registering the device…',
      name: 'warpStr68',
      desc: '正在生成 X25519 密钥并向 Cloudflare 注册设备...',
      args: [],
    );
  }

  /// `Binding the key through the official API…`
  String get warpStr69 {
    return Intl.message(
      'Binding the key through the official API…',
      name: 'warpStr69',
      desc: '正在通过官方接口绑定密钥...',
      args: [],
    );
  }

  /// `No reachable nodes. Check the network, or turn the proxy off and retry.`
  String get warpStr70 {
    return Intl.message(
      'No reachable nodes. Check the network, or turn the proxy off and retry.',
      name: 'warpStr70',
      desc: '没有探测到可用节点。请检查网络，或关闭代理后重试。',
      args: [],
    );
  }

  /// `Connect to the proxy through WARP; the proxy remains the final exit`
  String get warpStr71 {
    return Intl.message(
      'Connect to the proxy through WARP; the proxy remains the final exit',
      name: 'warpStr71',
      desc: '先经 WARP 连接代理，最终出口仍是代理节点',
      args: [],
    );
  }

  /// `Connect to WARP through a proxy that supports UDP forwarding`
  String get warpStr72 {
    return Intl.message(
      'Connect to WARP through a proxy that supports UDP forwarding',
      name: 'warpStr72',
      desc: '先经支持 UDP 转发的代理，再通过 WARP 访问目标',
      args: [],
    );
  }

  /// `Activate and bind`
  String get warpStr73 {
    return Intl.message(
      'Activate and bind',
      name: 'warpStr73',
      desc: '激活绑定',
      args: [],
    );
  }

  /// `Tap to enable WARP`
  String get warpStr74 {
    return Intl.message(
      'Tap to enable WARP',
      name: 'warpStr74',
      desc: '点击开启 WARP 功能',
      args: [],
    );
  }

  /// `Generate WARP configuration`
  String get warpStr75 {
    return Intl.message(
      'Generate WARP configuration',
      name: 'warpStr75',
      desc: '生成 WARP 配置',
      args: [],
    );
  }

  /// `Generated (a built-in valid key pair was loaded)`
  String get warpStr76 {
    return Intl.message(
      'Generated (a built-in valid key pair was loaded)',
      name: 'warpStr76',
      desc: '生成完成（已载入内置合法密钥对）',
      args: [],
    );
  }

  /// `Direct or normal proxy (warp=off)`
  String get warpStr77 {
    return Intl.message(
      'Direct or normal proxy (warp=off)',
      name: 'warpStr77',
      desc: '直连或普通代理 (warp=off)',
      args: [],
    );
  }

  /// `OK`
  String get warpStr78 {
    return Intl.message('OK', name: 'warpStr78', desc: '确定', args: []);
  }

  /// `Port`
  String get warpStr79 {
    return Intl.message('Port', name: 'warpStr79', desc: '端口', args: []);
  }

  /// `Port`
  String get warpStr80 {
    return Intl.message('Port', name: 'warpStr80', desc: '端口 (Port)', args: []);
  }

  /// `Port number`
  String get warpStr81 {
    return Intl.message(
      'Port number',
      name: 'warpStr81',
      desc: '端口号',
      args: [],
    );
  }

  /// `Port updated`
  String get warpStr82 {
    return Intl.message(
      'Port updated',
      name: 'warpStr82',
      desc: '端口已更新',
      args: [],
    );
  }

  /// `Port reset to 0 (default 2408)`
  String get warpStr83 {
    return Intl.message(
      'Port reset to 0 (default 2408)',
      name: 'warpStr83',
      desc: '端口已重置为 0 (默认 2408)',
      args: [],
    );
  }

  /// `Policy groups`
  String get warpStr84 {
    return Intl.message(
      'Policy groups',
      name: 'warpStr84',
      desc: '策略组',
      args: [],
    );
  }

  /// `Bind a WARP+ license key`
  String get warpStr85 {
    return Intl.message(
      'Bind a WARP+ license key',
      name: 'warpStr85',
      desc: '绑定 WARP+ 许可证密钥',
      args: [],
    );
  }

  /// `Uses the provider node currently selected in the panel`
  String get warpStr86 {
    return Intl.message(
      'Uses the provider node currently selected in the panel',
      name: 'warpStr86',
      desc: '自动匹配您在控制面板中选中的当前机场节点',
      args: [],
    );
  }

  /// `Custom rules`
  String get warpStr87 {
    return Intl.message(
      'Custom rules',
      name: 'warpStr87',
      desc: '自定义规则',
      args: [],
    );
  }

  /// `Virtual IPv4`
  String get warpStr88 {
    return Intl.message(
      'Virtual IPv4',
      name: 'warpStr88',
      desc: '虚拟 IPv4',
      args: [],
    );
  }

  /// `Virtual IPv6`
  String get warpStr89 {
    return Intl.message(
      'Virtual IPv6',
      name: 'warpStr89',
      desc: '虚拟 IPv6',
      args: [],
    );
  }

  /// `Avoids captchas and region locks`
  String get warpStr90 {
    return Intl.message(
      'Avoids captchas and region locks',
      name: 'warpStr90',
      desc: '规避验证码/区域锁定',
      args: [],
    );
  }

  /// `Unbind`
  String get warpStr91 {
    return Intl.message('Unbind', name: 'warpStr91', desc: '解绑', args: []);
  }

  /// `License key`
  String get warpStr92 {
    return Intl.message(
      'License key',
      name: 'warpStr92',
      desc: '许可证密钥',
      args: [],
    );
  }

  /// `Set the WireGuard port (0 means the default 2408):`
  String get warpStr93 {
    return Intl.message(
      'Set the WireGuard port (0 means the default 2408):',
      name: 'warpStr93',
      desc: '设置 WireGuard 端口（0 为默认 2408 端口）：',
      args: [],
    );
  }

  /// `Set the preferred IP for Cloudflare WARP; enter auto to use the official best IP:`
  String get warpStr94 {
    return Intl.message(
      'Set the preferred IP for Cloudflare WARP; enter auto to use the official best IP:',
      name: 'warpStr94',
      desc: '设置连接 Cloudflare WARP 的优选 IP，输入 auto 则自动使用官方最优 IP：',
      args: [],
    );
  }

  /// `Follow dialer`
  String get warpStr95 {
    return Intl.message(
      'Follow dialer',
      name: 'warpStr95',
      desc: '跟随跳板',
      args: [],
    );
  }

  /// `Edge colo`
  String get warpStr96 {
    return Intl.message(
      'Edge colo',
      name: 'warpStr96',
      desc: '边缘机房 (Colo)',
      args: [],
    );
  }

  /// `Connection incomplete or check timed out`
  String get warpStr97 {
    return Intl.message(
      'Connection incomplete or check timed out',
      name: 'warpStr97',
      desc: '连接未完成或检测超时',
      args: [],
    );
  }

  /// `Choose the WARP dialer`
  String get warpStr98 {
    return Intl.message(
      'Choose the WARP dialer',
      name: 'warpStr98',
      desc: '选择 WARP 前置跳板',
      args: [],
    );
  }

  /// `Choose the WireGuard MTU`
  String get warpStr99 {
    return Intl.message(
      'Choose the WireGuard MTU',
      name: 'warpStr99',
      desc: '选择 WireGuard MTU',
      args: [],
    );
  }

  /// `Route the proxy through WARP`
  String get warpStr100 {
    return Intl.message(
      'Route the proxy through WARP',
      name: 'warpStr100',
      desc: '通过 WARP 路由代理',
      args: [],
    );
  }

  /// `Route WARP through the proxy`
  String get warpStr101 {
    return Intl.message(
      'Route WARP through the proxy',
      name: 'warpStr101',
      desc: '通过代理路由 WARP',
      args: [],
    );
  }

  /// `Regenerate keys`
  String get warpStr102 {
    return Intl.message(
      'Regenerate keys',
      name: 'warpStr102',
      desc: '重新生成密钥',
      args: [],
    );
  }

  /// `Reset`
  String get warpStr103 {
    return Intl.message('Reset', name: 'warpStr103', desc: '重置', args: []);
  }

  /// `Reset to defaults`
  String get warpStr104 {
    return Intl.message(
      'Reset to defaults',
      name: 'warpStr104',
      desc: '重置为默认配置',
      args: [],
    );
  }

  /// `🎉 WARP+ license activated`
  String get warpStr105 {
    return Intl.message(
      '🎉 WARP+ license activated',
      name: 'warpStr105',
      desc: '🎉 WARP+ 许可证激活成功！',
      args: [],
    );
  }

  /// `🎉 Device and keys generated`
  String get warpStr106 {
    return Intl.message(
      '🎉 Device and keys generated',
      name: 'warpStr106',
      desc: '🎉 官方设备与密钥生成成功！',
      args: [],
    );
  }

  /// `👑 WARP+ device`
  String get warpStr107 {
    return Intl.message(
      '👑 WARP+ device',
      name: 'warpStr107',
      desc: '👑 WARP+ 极速会员设备',
      args: [],
    );
  }

  /// `💡 When to use each mode`
  String get warpStr108 {
    return Intl.message(
      '💡 When to use each mode',
      name: 'warpStr108',
      desc: '💡 使用场景与路由模式原理',
      args: [],
    );
  }

  /// `🛡️ Native search (excellent)`
  String get warpStr109 {
    return Intl.message(
      '🛡️ Native search (excellent)',
      name: 'warpStr109',
      desc: '🛡️ 原生搜索 (极佳)',
      args: [],
    );
  }

  /// `🟢 Official free device`
  String get warpStr110 {
    return Intl.message(
      '🟢 Official free device',
      name: 'warpStr110',
      desc: '🟢 官方免费设备',
      args: [],
    );
  }

  /// `🟢 Unrestricted`
  String get warpStr111 {
    return Intl.message(
      '🟢 Unrestricted',
      name: 'warpStr111',
      desc: '🟢 畅通无阻',
      args: [],
    );
  }

  /// `Switched to {label}`
  String warpSwitchedTo(String label) {
    return Intl.message(
      'Switched to $label',
      name: 'warpSwitchedTo',
      desc: '',
      args: [label],
    );
  }

  /// `Copied {label}`
  String warpCopied(String label) {
    return Intl.message(
      'Copied $label',
      name: 'warpCopied',
      desc: '',
      args: [label],
    );
  }

  /// `Using {ip}`
  String warpIpChosen(String ip) {
    return Intl.message(
      'Using $ip',
      name: 'warpIpChosen',
      desc: '',
      args: [ip],
    );
  }

  /// `Using the fastest node: {ip}`
  String warpFastestChosen(String ip) {
    return Intl.message(
      'Using the fastest node: $ip',
      name: 'warpFastestChosen',
      desc: '',
      args: [ip],
    );
  }

  /// `Region: {loc}`
  String warpRegion(String loc) {
    return Intl.message(
      'Region: $loc',
      name: 'warpRegion',
      desc: '',
      args: [loc],
    );
  }

  /// `🎉 Diagnostics passed. WARP is active (colo: {colo}, exit: {ip})`
  String warpDiagOk(String colo, String ip) {
    return Intl.message(
      '🎉 Diagnostics passed. WARP is active (colo: $colo, exit: $ip)',
      name: 'warpDiagOk',
      desc: '',
      args: [colo, ip],
    );
  }

  /// `Note: connected to exit {ip} but no WARP signature was found - check the dialer`
  String warpNoSignature(String ip) {
    return Intl.message(
      'Note: connected to exit $ip but no WARP signature was found - check the dialer',
      name: 'warpNoSignature',
      desc: '',
      args: [ip],
    );
  }

  /// `Dialer set to {name}`
  String warpDialerSet(String name) {
    return Intl.message(
      'Dialer set to $name',
      name: 'warpDialerSet',
      desc: '',
      args: [name],
    );
  }

  /// `Manage / add nodes`
  String get profileManageNodes {
    return Intl.message(
      'Manage / add nodes',
      name: 'profileManageNodes',
      desc: '',
      args: [],
    );
  }

  /// `Pre and landing proxies`
  String get profileChainProxies {
    return Intl.message(
      'Pre and landing proxies',
      name: 'profileChainProxies',
      desc: '',
      args: [],
    );
  }

  /// `Routing mode`
  String get warpModeTitle {
    return Intl.message(
      'Routing mode',
      name: 'warpModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Smart: AI unlock (recommended)`
  String get warpModeSmart {
    return Intl.message(
      'Smart: AI unlock (recommended)',
      name: 'warpModeSmart',
      desc: '',
      args: [],
    );
  }

  /// `Routes Google, OpenAI, Claude and Gemini through WARP; everything else keeps the provider's native speed`
  String get warpModeSmartDesc {
    return Intl.message(
      'Routes Google, OpenAI, Claude and Gemini through WARP; everything else keeps the provider\'s native speed',
      name: 'warpModeSmartDesc',
      desc: '',
      args: [],
    );
  }

  /// `Route everything through WARP`
  String get warpModeAll {
    return Intl.message(
      'Route everything through WARP',
      name: 'warpModeAll',
      desc: '',
      args: [],
    );
  }

  /// `All proxy traffic is encapsulated through WARP, hiding the provider's real exit IP`
  String get warpModeAllDesc {
    return Intl.message(
      'All proxy traffic is encapsulated through WARP, hiding the provider\'s real exit IP',
      name: 'warpModeAllDesc',
      desc: '',
      args: [],
    );
  }

  /// `Custom rule-based routing`
  String get warpModeCustom {
    return Intl.message(
      'Custom rule-based routing',
      name: 'warpModeCustom',
      desc: '',
      args: [],
    );
  }

  /// `Decides per rule whether traffic goes out through WARP`
  String get warpModeCustomDesc {
    return Intl.message(
      'Decides per rule whether traffic goes out through WARP',
      name: 'warpModeCustomDesc',
      desc: '',
      args: [],
    );
  }

  /// `Join the aggregate group`
  String get aggregateJoin {
    return Intl.message(
      'Join the aggregate group',
      name: 'aggregateJoin',
      desc: '',
      args: [],
    );
  }

  /// `Merges this profile's nodes into the aggregate group`
  String get aggregateJoinDesc {
    return Intl.message(
      'Merges this profile\'s nodes into the aggregate group',
      name: 'aggregateJoinDesc',
      desc: '',
      args: [],
    );
  }

  /// `Aggregate prefix (empty uses the profile name)`
  String get aggregatePrefix {
    return Intl.message(
      'Aggregate prefix (empty uses the profile name)',
      name: 'aggregatePrefix',
      desc: '',
      args: [],
    );
  }

  /// `IP or domain`
  String get chainIpOrDomain {
    return Intl.message(
      'IP or domain',
      name: 'chainIpOrDomain',
      desc: '',
      args: [],
    );
  }

  /// `Connectivity to common services`
  String get chainMainTargets {
    return Intl.message(
      'Connectivity to common services',
      name: 'chainMainTargets',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get chainDelete {
    return Intl.message('Delete', name: 'chainDelete', desc: '', args: []);
  }

  /// `Remove this hop`
  String get chainDeleteHop {
    return Intl.message(
      'Remove this hop',
      name: 'chainDeleteHop',
      desc: '',
      args: [],
    );
  }

  /// `Live topology`
  String get chainTopology {
    return Intl.message(
      'Live topology',
      name: 'chainTopology',
      desc: '',
      args: [],
    );
  }

  /// `Optional`
  String get chainOptional {
    return Intl.message('Optional', name: 'chainOptional', desc: '', args: []);
  }

  /// `Failed`
  String get chainFailed {
    return Intl.message('Failed', name: 'chainFailed', desc: '', args: []);
  }

  /// `No landing residential node yet`
  String get chainNoResidential {
    return Intl.message(
      'No landing residential node yet',
      name: 'chainNoResidential',
      desc: '',
      args: [],
    );
  }

  /// `Ready`
  String get chainReady {
    return Intl.message('Ready', name: 'chainReady', desc: '', args: []);
  }

  /// `Chain proxy enabled`
  String get chainEnabled {
    return Intl.message(
      'Chain proxy enabled',
      name: 'chainEnabled',
      desc: '',
      args: [],
    );
  }

  /// `No nodes match the filter`
  String get chainNoMatch {
    return Intl.message(
      'No nodes match the filter',
      name: 'chainNoMatch',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get chainDisabled {
    return Intl.message('Off', name: 'chainDisabled', desc: '', args: []);
  }

  /// `Test`
  String get chainSpeedTest {
    return Intl.message('Test', name: 'chainSpeedTest', desc: '', args: []);
  }

  /// `Add relay server`
  String get chainAddRelay {
    return Intl.message(
      'Add relay server',
      name: 'chainAddRelay',
      desc: '',
      args: [],
    );
  }

  /// `Empty uses the global default dialer`
  String get chainInheritDefault {
    return Intl.message(
      'Empty uses the global default dialer',
      name: 'chainInheritDefault',
      desc: '',
      args: [],
    );
  }

  /// `Target network`
  String get chainTargetNet {
    return Intl.message(
      'Target network',
      name: 'chainTargetNet',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get chainEdit {
    return Intl.message('Edit', name: 'chainEdit', desc: '', args: []);
  }

  /// `Edit landing proxy`
  String get chainEditLanding {
    return Intl.message(
      'Edit landing proxy',
      name: 'chainEditLanding',
      desc: '',
      args: [],
    );
  }

  /// `On device`
  String get chainDeviceSide {
    return Intl.message(
      'On device',
      name: 'chainDeviceSide',
      desc: '',
      args: [],
    );
  }

  /// `Enter the server address first`
  String get chainEnterServer {
    return Intl.message(
      'Enter the server address first',
      name: 'chainEnterServer',
      desc: '',
      args: [],
    );
  }

  /// `Enter the server address`
  String get chainEnterServerHint {
    return Intl.message(
      'Enter the server address',
      name: 'chainEnterServerHint',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get chainTimeout {
    return Intl.message('Timeout', name: 'chainTimeout', desc: '', args: []);
  }

  /// `Follow main selector`
  String get chainFollowMain {
    return Intl.message(
      'Follow main selector',
      name: 'chainFollowMain',
      desc: '',
      args: [],
    );
  }

  /// `Reset filter`
  String get chainResetFilter {
    return Intl.message(
      'Reset filter',
      name: 'chainResetFilter',
      desc: '',
      args: [],
    );
  }

  /// `Probing the chain…`
  String get chainProbing {
    return Intl.message(
      'Probing the chain…',
      name: 'chainProbing',
      desc: '',
      args: [],
    );
  }

  /// `• Dialer (hop): the first relay the device connects to, carrying the first leg of the route.`
  String get chainHelpHop {
    return Intl.message(
      '• Dialer (hop): the first relay the device connects to, carrying the first leg of the route.',
      name: 'chainHelpHop',
      desc: '',
      args: [],
    );
  }

  /// `• Multi-hop: traffic is routed in stages through the dialer and the landing node, so the topology stays decoupled.`
  String get chainHelpMultiHop {
    return Intl.message(
      '• Multi-hop: traffic is routed in stages through the dialer and the landing node, so the topology stays decoupled.',
      name: 'chainHelpMultiHop',
      desc: '',
      args: [],
    );
  }

  /// `What are the dialer and the landing node?`
  String get chainHelpTitle {
    return Intl.message(
      'What are the dialer and the landing node?',
      name: 'chainHelpTitle',
      desc: '',
      args: [],
    );
  }

  /// `e.g. US residential 01`
  String get chainResidentialExample {
    return Intl.message(
      'e.g. US residential 01',
      name: 'chainResidentialExample',
      desc: '',
      args: [],
    );
  }

  /// `Inserts a relay at the end of the chain, before the exit`
  String get chainAddRelayDesc {
    return Intl.message(
      'Inserts a relay at the end of the chain, before the exit',
      name: 'chainAddRelayDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not probed yet: the colour reflects configuration, not health`
  String get chainNotProbed {
    return Intl.message(
      'Not probed yet: the colour reflects configuration, not health',
      name: 'chainNotProbed',
      desc: '',
      args: [],
    );
  }

  /// `Add and enable at least one landing proxy first`
  String get chainNeedLanding {
    return Intl.message(
      'Add and enable at least one landing proxy first',
      name: 'chainNeedLanding',
      desc: '',
      args: [],
    );
  }

  /// `Every hop probed cleanly; end-to-end reachability depends on the real request`
  String get chainProbePassed {
    return Intl.message(
      'Every hop probed cleanly; end-to-end reachability depends on the real request',
      name: 'chainProbePassed',
      desc: '',
      args: [],
    );
  }

  /// `Some hops have no result; unprobed nodes stay neutral`
  String get chainPartialProbe {
    return Intl.message(
      'Some hops have no result; unprobed nodes stay neutral',
      name: 'chainPartialProbe',
      desc: '',
      args: [],
    );
  }

  /// `Relay {index}`
  String chainRelayIndex(String index) {
    return Intl.message(
      'Relay $index',
      name: 'chainRelayIndex',
      desc: '',
      args: [index],
    );
  }

  /// `Residential {server}:{port}`
  String chainResidentialIp(String server, String port) {
    return Intl.message(
      'Residential $server:$port',
      name: 'chainResidentialIp',
      desc: '',
      args: [server, port],
    );
  }

  /// `Dialer: {name}`
  String chainDialerValue(String name) {
    return Intl.message(
      'Dialer: $name',
      name: 'chainDialerValue',
      desc: '',
      args: [name],
    );
  }

  /// `Route WARP through the proxy`
  String get warpRouteWarpOverProxy {
    return Intl.message(
      'Route WARP through the proxy',
      name: 'warpRouteWarpOverProxy',
      desc: '',
      args: [],
    );
  }

  /// `Route WARP through the proxy (recommended: provider plus WARP exit, avoids region leaks and unlocks streaming and AI)`
  String get warpRouteWarpOverProxyDesc {
    return Intl.message(
      'Route WARP through the proxy (recommended: provider plus WARP exit, avoids region leaks and unlocks streaming and AI)',
      name: 'warpRouteWarpOverProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Route the proxy through WARP`
  String get warpRouteProxyOverWarp {
    return Intl.message(
      'Route the proxy through WARP',
      name: 'warpRouteProxyOverWarp',
      desc: '',
      args: [],
    );
  }

  /// `Route the proxy through WARP (WARP as the dialer that reaches blocked nodes)`
  String get warpRouteProxyOverWarpDesc {
    return Intl.message(
      'Route the proxy through WARP (WARP as the dialer that reaches blocked nodes)',
      name: 'warpRouteProxyOverWarpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edge node {code}`
  String warpEdgeNode(String code) {
    return Intl.message(
      'Edge node $code',
      name: 'warpEdgeNode',
      desc: '',
      args: [code],
    );
  }

  /// `Unknown edge node`
  String get warpUnknownColo {
    return Intl.message(
      'Unknown edge node',
      name: 'warpUnknownColo',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get nodeDetailSave {
    return Intl.message('Save', name: 'nodeDetailSave', desc: '', args: []);
  }

  /// `Close`
  String get nodeDetailClose {
    return Intl.message('Close', name: 'nodeDetailClose', desc: '', args: []);
  }

  /// `Cancel`
  String get nodeDetailCancel {
    return Intl.message('Cancel', name: 'nodeDetailCancel', desc: '', args: []);
  }

  /// `Copy config`
  String get nodeDetailCopyConfig {
    return Intl.message(
      'Copy config',
      name: 'nodeDetailCopyConfig',
      desc: '',
      args: [],
    );
  }

  /// `Copied`
  String get nodeDetailCopied {
    return Intl.message('Copied', name: 'nodeDetailCopied', desc: '', args: []);
  }

  /// `Saved; restart the core to apply`
  String get nodeDetailSaved {
    return Intl.message(
      'Saved; restart the core to apply',
      name: 'nodeDetailSaved',
      desc: '',
      args: [],
    );
  }

  /// `Modified`
  String get nodeDetailModified {
    return Intl.message(
      'Modified',
      name: 'nodeDetailModified',
      desc: '',
      args: [],
    );
  }

  /// `Restored the original config; restart the core to apply`
  String get nodeDetailRestored {
    return Intl.message(
      'Restored the original config; restart the core to apply',
      name: 'nodeDetailRestored',
      desc: '',
      args: [],
    );
  }

  /// `Restore original`
  String get nodeDetailRestore {
    return Intl.message(
      'Restore original',
      name: 'nodeDetailRestore',
      desc: '',
      args: [],
    );
  }

  /// `No original config for this node - it may come from a group or have been replaced by a subscription update`
  String get nodeDetailMissing {
    return Intl.message(
      'No original config for this node - it may come from a group or have been replaced by a subscription update',
      name: 'nodeDetailMissing',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get nodeDetailEdit {
    return Intl.message('Edit', name: 'nodeDetailEdit', desc: '', args: []);
  }

  /// `Edit {name}`
  String nodeDetailEditTitle(String name) {
    return Intl.message(
      'Edit $name',
      name: 'nodeDetailEditTitle',
      desc: '',
      args: [name],
    );
  }

  /// `Keep the local controller on`
  String get generalCardCoreTitle {
    return Intl.message(
      'Keep the local controller on',
      name: 'generalCardCoreTitle',
      desc: '',
      args: [],
    );
  }

  /// `Keep the core listening on the loopback address when external control is off.`
  String get generalCardCoreDesc {
    return Intl.message(
      'Keep the core listening on the loopback address when external control is off.',
      name: 'generalCardCoreDesc',
      desc: '',
      args: [],
    );
  }

  /// `Keep the service up when restarting the core`
  String get generalKeepService {
    return Intl.message(
      'Keep the service up when restarting the core',
      name: 'generalKeepService',
      desc: '',
      args: [],
    );
  }

  /// `Off: the service follows the core and the notification briefly shows disconnected`
  String get generalKeepServiceDesc {
    return Intl.message(
      'Off: the service follows the core and the notification briefly shows disconnected',
      name: 'generalKeepServiceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Choose a node`
  String get cardNodeSelect {
    return Intl.message(
      'Choose a node',
      name: 'cardNodeSelect',
      desc: '',
      args: [],
    );
  }

  /// `Follow main selector`
  String get cardFollowMain {
    return Intl.message(
      'Follow main selector',
      name: 'cardFollowMain',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get cardSelect {
    return Intl.message('Select', name: 'cardSelect', desc: '', args: []);
  }

  /// `🔗 Dialer: {hop}`
  String cardHopValue(String hop) {
    return Intl.message(
      '🔗 Dialer: $hop',
      name: 'cardHopValue',
      desc: '',
      args: [hop],
    );
  }

  /// `Checking…`
  String get smartChecking {
    return Intl.message('Checking…', name: 'smartChecking', desc: '', args: []);
  }

  /// `Check failed: {error}`
  String smartCheckFailed(String error) {
    return Intl.message(
      'Check failed: $error',
      name: 'smartCheckFailed',
      desc: '',
      args: [error],
    );
  }

  /// `No data`
  String get smartNoData {
    return Intl.message('No data', name: 'smartNoData', desc: '', args: []);
  }

  /// `No score`
  String get smartNoScore {
    return Intl.message('No score', name: 'smartNoScore', desc: '', args: []);
  }

  /// `Possibly unavailable`
  String get smartSuspect {
    return Intl.message(
      'Possibly unavailable',
      name: 'smartSuspect',
      desc: '',
      args: [],
    );
  }

  /// `Check now`
  String get smartCheckNow {
    return Intl.message('Check now', name: 'smartCheckNow', desc: '', args: []);
  }

  /// `Set as current route, then check`
  String get smartSetAsCurrent {
    return Intl.message(
      'Set as current route, then check',
      name: 'smartSetAsCurrent',
      desc: '',
      args: [],
    );
  }

  /// `Set this node as the current route before checking`
  String get smartNeedCurrent {
    return Intl.message(
      'Set this node as the current route before checking',
      name: 'smartNeedCurrent',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get smartRecheck {
    return Intl.message(
      'Check again',
      name: 'smartRecheck',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get pickerName {
    return Intl.message('Name', name: 'pickerName', desc: '', args: []);
  }

  /// `Latency`
  String get pickerLatency {
    return Intl.message('Latency', name: 'pickerLatency', desc: '', args: []);
  }

  /// `Smart`
  String get pickerSmart {
    return Intl.message('Smart', name: 'pickerSmart', desc: '', args: []);
  }

  /// `No latency yet - sorting by name until a node is tested`
  String get pickerNoDelay {
    return Intl.message(
      'No latency yet - sorting by name until a node is tested',
      name: 'pickerNoDelay',
      desc: '',
      args: [],
    );
  }

  /// `Probing latency…`
  String get pickerProbing {
    return Intl.message(
      'Probing latency…',
      name: 'pickerProbing',
      desc: '',
      args: [],
    );
  }

  /// `Fluxora config push`
  String get tvPushTitle {
    return Intl.message(
      'Fluxora config push',
      name: 'tvPushTitle',
      desc: '',
      args: [],
    );
  }

  /// `✅ Sent to the TV. It is importing the config now…`
  String get tvPushDoneAuto {
    return Intl.message(
      '✅ Sent to the TV. It is importing the config now…',
      name: 'tvPushDoneAuto',
      desc: '',
      args: [],
    );
  }

  /// `✅ Config file sent to the TV`
  String get tvPushDoneFile {
    return Intl.message(
      '✅ Config file sent to the TV',
      name: 'tvPushDoneFile',
      desc: '',
      args: [],
    );
  }

  /// `❌ Failed - cannot reach the TV:`
  String get tvPushConnectFailed {
    return Intl.message(
      '❌ Failed - cannot reach the TV:',
      name: 'tvPushConnectFailed',
      desc: '',
      args: [],
    );
  }

  /// `❌ Failed:`
  String get tvPushFailed {
    return Intl.message('❌ Failed:', name: 'tvPushFailed', desc: '', args: []);
  }

  /// `❌ Could not read the file`
  String get tvReadFailed {
    return Intl.message(
      '❌ Could not read the file',
      name: 'tvReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Paste a Clash Meta subscription link (https://…)`
  String get tvUrlHint {
    return Intl.message(
      'Paste a Clash Meta subscription link (https://…)',
      name: 'tvUrlHint',
      desc: '',
      args: [],
    );
  }

  /// `Left empty, it is detected automatically`
  String get tvNameHint {
    return Intl.message(
      'Left empty, it is detected automatically',
      name: 'tvNameHint',
      desc: '',
      args: [],
    );
  }

  /// `Local config file`
  String get tvLocalFile {
    return Intl.message(
      'Local config file',
      name: 'tvLocalFile',
      desc: '',
      args: [],
    );
  }

  /// `Sending…`
  String get tvPushing {
    return Intl.message('Sending…', name: 'tvPushing', desc: '', args: []);
  }

  /// `Reading and sending…`
  String get tvReadingPushing {
    return Intl.message(
      'Reading and sending…',
      name: 'tvReadingPushing',
      desc: '',
      args: [],
    );
  }

  /// `Choose a .yaml / .yml config`
  String get tvPickFile {
    return Intl.message(
      'Choose a .yaml / .yml config',
      name: 'tvPickFile',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link`
  String get tvSubscriptionUrl {
    return Intl.message(
      'Subscription link',
      name: 'tvSubscriptionUrl',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link (URL)`
  String get tvSubscriptionUrlLabel {
    return Intl.message(
      'Subscription link (URL)',
      name: 'tvSubscriptionUrlLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter the subscription link first`
  String get tvNeedUrl {
    return Intl.message(
      'Enter the subscription link first',
      name: 'tvNeedUrl',
      desc: '',
      args: [],
    );
  }

  /// `Config name (optional)`
  String get tvConfigName {
    return Intl.message(
      'Config name (optional)',
      name: 'tvConfigName',
      desc: '',
      args: [],
    );
  }

  /// `🚀 Send to TV`
  String get tvPushToTv {
    return Intl.message(
      '🚀 Send to TV',
      name: 'tvPushToTv',
      desc: '',
      args: [],
    );
  }

  /// `🚀 Send config file`
  String get tvPushConfig {
    return Intl.message(
      '🚀 Send config file',
      name: 'tvPushConfig',
      desc: '',
      args: [],
    );
  }

  /// `Search nodes`
  String get chainSearchNode {
    return Intl.message(
      'Search nodes',
      name: 'chainSearchNode',
      desc: '',
      args: [],
    );
  }

  /// `None (use the subscription node directly)`
  String get chainNoneDirect {
    return Intl.message(
      'None (use the subscription node directly)',
      name: 'chainNoneDirect',
      desc: '',
      args: [],
    );
  }

  /// `IP lookup timed out. Try again.`
  String get ipCheckTimeout {
    return Intl.message(
      'IP lookup timed out. Try again.',
      name: 'ipCheckTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Could not reach the IP lookup service`
  String get ipCheckCoreNotReady {
    return Intl.message(
      'Could not reach the IP lookup service',
      name: 'ipCheckCoreNotReady',
      desc: '',
      args: [],
    );
  }

  /// `This link returned a web page, not a script file. On GitHub, use the Raw link.`
  String get scriptUrlNotAScript {
    return Intl.message(
      'This link returned a web page, not a script file. On GitHub, use the Raw link.',
      name: 'scriptUrlNotAScript',
      desc: '',
      args: [],
    );
  }

  /// `Controller port fallback`
  String get controllerPortFallback {
    return Intl.message(
      'Controller port fallback',
      name: 'controllerPortFallback',
      desc: '',
      args: [],
    );
  }

  /// `When 9090 is taken at start-up, this session uses the next free port instead of leaving the switch card unable to reach the core.`
  String get controllerPortFallbackDesc {
    return Intl.message(
      'When 9090 is taken at start-up, this session uses the next free port instead of leaving the switch card unable to reach the core.',
      name: 'controllerPortFallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics`
  String get chainDiagnostics {
    return Intl.message(
      'Diagnostics',
      name: 'chainDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `A probe ran; open for the topology it used.`
  String get chainDiagnosticsOk {
    return Intl.message(
      'A probe ran; open for the topology it used.',
      name: 'chainDiagnosticsOk',
      desc: '',
      args: [],
    );
  }

  /// `The last probe failed; open for what it actually tested.`
  String get chainDiagnosticsFailed {
    return Intl.message(
      'The last probe failed; open for what it actually tested.',
      name: 'chainDiagnosticsFailed',
      desc: '',
      args: [],
    );
  }

  /// `System DNS mode`
  String get tunDnsMode {
    return Intl.message(
      'System DNS mode',
      name: 'tunDnsMode',
      desc: '',
      args: [],
    );
  }

  /// `How the core configures system DNS under TUN.`
  String get tunDnsModeDesc {
    return Intl.message(
      'How the core configures system DNS under TUN.',
      name: 'tunDnsModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Follow core default`
  String get tunDnsModeDefault {
    return Intl.message(
      'Follow core default',
      name: 'tunDnsModeDefault',
      desc: '',
      args: [],
    );
  }

  /// `Do not touch system DNS`
  String get tunDnsModeDisabled {
    return Intl.message(
      'Do not touch system DNS',
      name: 'tunDnsModeDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Set TUN address as system DNS`
  String get tunDnsModeNative {
    return Intl.message(
      'Set TUN address as system DNS',
      name: 'tunDnsModeNative',
      desc: '',
      args: [],
    );
  }

  /// `Also intercept DNS sent to other interfaces`
  String get tunDnsModeHijack {
    return Intl.message(
      'Also intercept DNS sent to other interfaces',
      name: 'tunDnsModeHijack',
      desc: '',
      args: [],
    );
  }

  /// `The core stopped unexpectedly. Restarting it.`
  String get coreAutoRestart {
    return Intl.message(
      'The core stopped unexpectedly. Restarting it.',
      name: 'coreAutoRestart',
      desc: '',
      args: [],
    );
  }

  /// `The core keeps stopping. Automatic restart has given up.`
  String get coreAutoRestartFailed {
    return Intl.message(
      'The core keeps stopping. Automatic restart has given up.',
      name: 'coreAutoRestartFailed',
      desc: '',
      args: [],
    );
  }

  /// `Automatic DNS needs systemd-resolved (resolvectl), which this system does not provide.`
  String get autoSetSystemDnsUnsupported {
    return Intl.message(
      'Automatic DNS needs systemd-resolved (resolvectl), which this system does not provide.',
      name: 'autoSetSystemDnsUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `via proxy`
  String get viaProxy {
    return Intl.message('via proxy', name: 'viaProxy', desc: '', args: []);
  }

  /// `direct`
  String get viaDirect {
    return Intl.message('direct', name: 'viaDirect', desc: '', args: []);
  }

  /// `Measuring latency...`
  String get stPhaseLatency {
    return Intl.message(
      'Measuring latency...',
      name: 'stPhaseLatency',
      desc: '',
      args: [],
    );
  }

  /// `Testing download...`
  String get stPhaseDownload {
    return Intl.message(
      'Testing download...',
      name: 'stPhaseDownload',
      desc: '',
      args: [],
    );
  }

  /// `Testing upload...`
  String get stPhaseUpload {
    return Intl.message(
      'Testing upload...',
      name: 'stPhaseUpload',
      desc: '',
      args: [],
    );
  }

  /// `Test complete`
  String get stPhaseDone {
    return Intl.message(
      'Test complete',
      name: 'stPhaseDone',
      desc: '',
      args: [],
    );
  }

  /// `Test failed`
  String get stPhaseFailed {
    return Intl.message(
      'Test failed',
      name: 'stPhaseFailed',
      desc: '',
      args: [],
    );
  }

  /// `Copy`
  String get stCopy {
    return Intl.message('Copy', name: 'stCopy', desc: '', args: []);
  }

  /// `Copied`
  String get stCopied {
    return Intl.message('Copied', name: 'stCopied', desc: '', args: []);
  }

  /// `Latency`
  String get stLatency {
    return Intl.message('Latency', name: 'stLatency', desc: '', args: []);
  }

  /// `jitter`
  String get stJitter {
    return Intl.message('jitter', name: 'stJitter', desc: '', args: []);
  }

  /// `Probe results`
  String get chainProbeResult {
    return Intl.message(
      'Probe results',
      name: 'chainProbeResult',
      desc: '',
      args: [],
    );
  }

  /// `Protocol limit: reality / shadowtls / hy2 / tuic often cannot be relayed, and their latency cannot be measured. Use ss / vmess / socks5 for relay exits.`
  String get chainProtocolWarning {
    return Intl.message(
      'Protocol limit: reality / shadowtls / hy2 / tuic often cannot be relayed, and their latency cannot be measured. Use ss / vmess / socks5 for relay exits.',
      name: 'chainProtocolWarning',
      desc: '',
      args: [],
    );
  }

  /// `Export nodes`
  String get nodeExport {
    return Intl.message('Export nodes', name: 'nodeExport', desc: '', args: []);
  }

  /// `Select all`
  String get nodeSelectAll {
    return Intl.message(
      'Select all',
      name: 'nodeSelectAll',
      desc: '',
      args: [],
    );
  }

  /// `Nothing selected`
  String get nodeExportEmpty {
    return Intl.message(
      'Nothing selected',
      name: 'nodeExportEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Copied to clipboard`
  String get nodeExportDone {
    return Intl.message(
      'Copied to clipboard',
      name: 'nodeExportDone',
      desc: '',
      args: [],
    );
  }

  /// `Exported links`
  String get nodeExportTitle {
    return Intl.message(
      'Exported links',
      name: 'nodeExportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription website`
  String get subscriptionWebsite {
    return Intl.message(
      'Subscription website',
      name: 'subscriptionWebsite',
      desc: '',
      args: [],
    );
  }

  /// `Open subscription website`
  String get openSubscriptionWebsite {
    return Intl.message(
      'Open subscription website',
      name: 'openSubscriptionWebsite',
      desc: '',
      args: [],
    );
  }

  /// `Set quick link`
  String get setSubscriptionWebsite {
    return Intl.message(
      'Set quick link',
      name: 'setSubscriptionWebsite',
      desc: '',
      args: [],
    );
  }

  /// `Quick link`
  String get subscriptionWebsiteUrl {
    return Intl.message(
      'Quick link',
      name: 'subscriptionWebsiteUrl',
      desc: '',
      args: [],
    );
  }

  /// `Display name (optional)`
  String get subscriptionWebsiteLabel {
    return Intl.message(
      'Display name (optional)',
      name: 'subscriptionWebsiteLabel',
      desc: '',
      args: [],
    );
  }

  /// `Website / Renew`
  String get subscriptionWebsiteLabelHint {
    return Intl.message(
      'Website / Renew',
      name: 'subscriptionWebsiteLabelHint',
      desc: '',
      args: [],
    );
  }

  /// `Opens in your system browser. Fluxora does not read the page.`
  String get subscriptionWebsiteHelp {
    return Intl.message(
      'Opens in your system browser. Fluxora does not read the page.',
      name: 'subscriptionWebsiteHelp',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid http/https URL`
  String get subscriptionWebsiteInvalid {
    return Intl.message(
      'Enter a valid http/https URL',
      name: 'subscriptionWebsiteInvalid',
      desc: '',
      args: [],
    );
  }

  /// `From subscription`
  String get subscriptionWebsiteFromSubscription {
    return Intl.message(
      'From subscription',
      name: 'subscriptionWebsiteFromSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Manual`
  String get subscriptionWebsiteManual {
    return Intl.message(
      'Manual',
      name: 'subscriptionWebsiteManual',
      desc: '',
      args: [],
    );
  }

  /// `Use subscription domain`
  String get subscriptionWebsiteSuggested {
    return Intl.message(
      'Use subscription domain',
      name: 'subscriptionWebsiteSuggested',
      desc: '',
      args: [],
    );
  }

  /// `Open subscription website?`
  String get subscriptionWebsiteTrustTitle {
    return Intl.message(
      'Open subscription website?',
      name: 'subscriptionWebsiteTrustTitle',
      desc: '',
      args: [],
    );
  }

  /// `This link comes from your subscription. Confirm the domain before opening.`
  String get subscriptionWebsiteTrustDesc {
    return Intl.message(
      'This link comes from your subscription. Confirm the domain before opening.',
      name: 'subscriptionWebsiteTrustDesc',
      desc: '',
      args: [],
    );
  }

  /// `Don't ask again for this site`
  String get subscriptionWebsiteTrustRemember {
    return Intl.message(
      'Don\'t ask again for this site',
      name: 'subscriptionWebsiteTrustRemember',
      desc: '',
      args: [],
    );
  }

  /// `Could not open browser`
  String get subscriptionWebsiteOpenFailed {
    return Intl.message(
      'Could not open browser',
      name: 'subscriptionWebsiteOpenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get open {
    return Intl.message('Open', name: 'open', desc: '', args: []);
  }

  /// `Aggregate profiles`
  String get aggregateTitle {
    return Intl.message(
      'Aggregate profiles',
      name: 'aggregateTitle',
      desc: '',
      args: [],
    );
  }

  /// `Merge nodes from multiple subscriptions into one aggregate group`
  String get aggregateDesc {
    return Intl.message(
      'Merge nodes from multiple subscriptions into one aggregate group',
      name: 'aggregateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Base subscription`
  String get aggregateBaseProfile {
    return Intl.message(
      'Base subscription',
      name: 'aggregateBaseProfile',
      desc: '',
      args: [],
    );
  }

  /// `Node pool`
  String get aggregateNodePool {
    return Intl.message(
      'Node pool',
      name: 'aggregateNodePool',
      desc: '',
      args: [],
    );
  }

  /// `Add member nodes to the base subscription's groups and keep its rules`
  String get aggregateNodePoolDesc {
    return Intl.message(
      'Add member nodes to the base subscription\'s groups and keep its rules',
      name: 'aggregateNodePoolDesc',
      desc: '',
      args: [],
    );
  }

  /// `Merge mode`
  String get aggregateMode {
    return Intl.message(
      'Merge mode',
      name: 'aggregateMode',
      desc: '',
      args: [],
    );
  }

  /// `Full merge`
  String get aggregateFullMerge {
    return Intl.message(
      'Full merge',
      name: 'aggregateFullMerge',
      desc: '',
      args: [],
    );
  }

  /// `Merge nodes, groups, rules and scripts; rename conflicts with the member prefix`
  String get aggregateFullMergeDesc {
    return Intl.message(
      'Merge nodes, groups, rules and scripts; rename conflicts with the member prefix',
      name: 'aggregateFullMergeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Custom merge`
  String get aggregateCustom {
    return Intl.message(
      'Custom merge',
      name: 'aggregateCustom',
      desc: '',
      args: [],
    );
  }

  /// `Always merge nodes; choose whether to merge groups, rules and rule providers`
  String get aggregateCustomDesc {
    return Intl.message(
      'Always merge nodes; choose whether to merge groups, rules and rule providers',
      name: 'aggregateCustomDesc',
      desc: '',
      args: [],
    );
  }

  /// `Single aggregate group (including current subscription)`
  String get aggregateMergeNodes {
    return Intl.message(
      'Single aggregate group (including current subscription)',
      name: 'aggregateMergeNodes',
      desc: '',
      args: [],
    );
  }

  /// `Merge member groups`
  String get aggregateMergeGroups {
    return Intl.message(
      'Merge member groups',
      name: 'aggregateMergeGroups',
      desc: '',
      args: [],
    );
  }

  /// `Merge member rules`
  String get aggregateMergeRules {
    return Intl.message(
      'Merge member rules',
      name: 'aggregateMergeRules',
      desc: '',
      args: [],
    );
  }

  /// `Merge member rule providers`
  String get aggregateMergeRuleProviders {
    return Intl.message(
      'Merge member rule providers',
      name: 'aggregateMergeRuleProviders',
      desc: '',
      args: [],
    );
  }

  /// `Apply member scripts`
  String get aggregateMergeMemberScripts {
    return Intl.message(
      'Apply member scripts',
      name: 'aggregateMergeMemberScripts',
      desc: '',
      args: [],
    );
  }

  /// `Apply member node edits`
  String get aggregateApplyNodeOverrides {
    return Intl.message(
      'Apply member node edits',
      name: 'aggregateApplyNodeOverrides',
      desc: '',
      args: [],
    );
  }

  /// `Member script`
  String get aggregateMemberScript {
    return Intl.message(
      'Member script',
      name: 'aggregateMemberScript',
      desc: '',
      args: [],
    );
  }

  /// `Follow global script`
  String get aggregateFollowGlobalScript {
    return Intl.message(
      'Follow global script',
      name: 'aggregateFollowGlobalScript',
      desc: '',
      args: [],
    );
  }

  /// `Off shows separate node selection and automatic selection groups`
  String get aggregateNodesOffHint {
    return Intl.message(
      'Off shows separate node selection and automatic selection groups',
      name: 'aggregateNodesOffHint',
      desc: '',
      args: [],
    );
  }

  /// `Aggregate override`
  String get aggregateOverride {
    return Intl.message(
      'Aggregate override',
      name: 'aggregateOverride',
      desc: '',
      args: [],
    );
  }

  /// `Applied after merge and script`
  String get aggregateOverrideHint {
    return Intl.message(
      'Applied after merge and script',
      name: 'aggregateOverrideHint',
      desc: '',
      args: [],
    );
  }

  /// `Merge conflicts`
  String get aggregateConflicts {
    return Intl.message(
      'Merge conflicts',
      name: 'aggregateConflicts',
      desc: '',
      args: [],
    );
  }

  /// `No conflicts`
  String get aggregateNoConflicts {
    return Intl.message(
      'No conflicts',
      name: 'aggregateNoConflicts',
      desc: '',
      args: [],
    );
  }

  /// `{from} → {to}`
  String aggregateGroupRenamed(Object from, Object to) {
    return Intl.message(
      '$from → $to',
      name: 'aggregateGroupRenamed',
      desc: '',
      args: [from, to],
    );
  }

  /// `{count} rules dropped`
  String aggregateDroppedRules(Object count) {
    return Intl.message(
      '$count rules dropped',
      name: 'aggregateDroppedRules',
      desc: '',
      args: [count],
    );
  }

  /// `{count} group references dropped`
  String aggregateDroppedProxies(Object count) {
    return Intl.message(
      '$count group references dropped',
      name: 'aggregateDroppedProxies',
      desc: '',
      args: [count],
    );
  }

  /// `{count} rule providers skipped`
  String aggregateSkippedProviders(Object count) {
    return Intl.message(
      '$count rule providers skipped',
      name: 'aggregateSkippedProviders',
      desc: '',
      args: [count],
    );
  }

  /// `Changes since last apply`
  String get aggregateDiff {
    return Intl.message(
      'Changes since last apply',
      name: 'aggregateDiff',
      desc: '',
      args: [],
    );
  }

  /// `No changes`
  String get aggregateNoDiff {
    return Intl.message(
      'No changes',
      name: 'aggregateNoDiff',
      desc: '',
      args: [],
    );
  }

  /// `Nodes +{added} / -{removed}`
  String aggregateDiffNodes(Object added, Object removed) {
    return Intl.message(
      'Nodes +$added / -$removed',
      name: 'aggregateDiffNodes',
      desc: '',
      args: [added, removed],
    );
  }

  /// `Groups +{added} / -{removed}`
  String aggregateDiffGroups(Object added, Object removed) {
    return Intl.message(
      'Groups +$added / -$removed',
      name: 'aggregateDiffGroups',
      desc: '',
      args: [added, removed],
    );
  }

  /// `Rules +{added} / -{removed}`
  String aggregateDiffRules(Object added, Object removed) {
    return Intl.message(
      'Rules +$added / -$removed',
      name: 'aggregateDiffRules',
      desc: '',
      args: [added, removed],
    );
  }

  /// `Fix duplicate aliases`
  String get aggregateFixAliases {
    return Intl.message(
      'Fix duplicate aliases',
      name: 'aggregateFixAliases',
      desc: '',
      args: [],
    );
  }

  /// `Aliases updated`
  String get aggregateFixAliasesDone {
    return Intl.message(
      'Aliases updated',
      name: 'aggregateFixAliasesDone',
      desc: '',
      args: [],
    );
  }

  /// `Defaults for new aggregates`
  String get aggregateDefault {
    return Intl.message(
      'Defaults for new aggregates',
      name: 'aggregateDefault',
      desc: '',
      args: [],
    );
  }

  /// `Aggregates`
  String get aggregateProfiles {
    return Intl.message(
      'Aggregates',
      name: 'aggregateProfiles',
      desc: '',
      args: [],
    );
  }

  /// `New aggregate`
  String get aggregateNew {
    return Intl.message(
      'New aggregate',
      name: 'aggregateNew',
      desc: '',
      args: [],
    );
  }

  /// `Rename aggregate`
  String get aggregateRename {
    return Intl.message(
      'Rename aggregate',
      name: 'aggregateRename',
      desc: '',
      args: [],
    );
  }

  /// `Delete aggregate`
  String get aggregateDelete {
    return Intl.message(
      'Delete aggregate',
      name: 'aggregateDelete',
      desc: '',
      args: [],
    );
  }

  /// `Aggregate name`
  String get aggregateName {
    return Intl.message(
      'Aggregate name',
      name: 'aggregateName',
      desc: '',
      args: [],
    );
  }

  /// `Aggregates currently share the same merge settings`
  String get aggregateSharedSettings {
    return Intl.message(
      'Aggregates currently share the same merge settings',
      name: 'aggregateSharedSettings',
      desc: '',
      args: [],
    );
  }

  /// `Script timing`
  String get aggregateScriptTiming {
    return Intl.message(
      'Script timing',
      name: 'aggregateScriptTiming',
      desc: '',
      args: [],
    );
  }

  /// `Before merge`
  String get aggregateScriptBefore {
    return Intl.message(
      'Before merge',
      name: 'aggregateScriptBefore',
      desc: '',
      args: [],
    );
  }

  /// `After merge (recommended)`
  String get aggregateScriptAfter {
    return Intl.message(
      'After merge (recommended)',
      name: 'aggregateScriptAfter',
      desc: '',
      args: [],
    );
  }

  /// `Merge all nodes first, then run the override script once over the combined config`
  String get aggregateScriptAfterDesc {
    return Intl.message(
      'Merge all nodes first, then run the override script once over the combined config',
      name: 'aggregateScriptAfterDesc',
      desc: '',
      args: [],
    );
  }

  /// `{nodes} nodes · {groups} groups · {rules} rules`
  String aggregateStats(Object nodes, Object groups, Object rules) {
    return Intl.message(
      '$nodes nodes · $groups groups · $rules rules',
      name: 'aggregateStats',
      desc: '',
      args: [nodes, groups, rules],
    );
  }

  /// `Could not read this profile`
  String get aggregateStatsFailed {
    return Intl.message(
      'Could not read this profile',
      name: 'aggregateStatsFailed',
      desc: '',
      args: [],
    );
  }

  /// `The override script will see {count} nodes`
  String aggregateScriptSees(Object count) {
    return Intl.message(
      'The override script will see $count nodes',
      name: 'aggregateScriptSees',
      desc: '',
      args: [count],
    );
  }

  /// `The override script is not enabled`
  String get aggregateScriptOff {
    return Intl.message(
      'The override script is not enabled',
      name: 'aggregateScriptOff',
      desc: '',
      args: [],
    );
  }

  /// `Effective preview`
  String get aggregatePreviewTitle {
    return Intl.message(
      'Effective preview',
      name: 'aggregatePreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Overview`
  String get aggregatePreviewOverview {
    return Intl.message(
      'Overview',
      name: 'aggregatePreviewOverview',
      desc: '',
      args: [],
    );
  }

  /// `Nodes`
  String get aggregatePreviewNodes {
    return Intl.message(
      'Nodes',
      name: 'aggregatePreviewNodes',
      desc: '',
      args: [],
    );
  }

  /// `Groups`
  String get aggregatePreviewGroups {
    return Intl.message(
      'Groups',
      name: 'aggregatePreviewGroups',
      desc: '',
      args: [],
    );
  }

  /// `Rules`
  String get aggregatePreviewRules {
    return Intl.message(
      'Rules',
      name: 'aggregatePreviewRules',
      desc: '',
      args: [],
    );
  }

  /// `YAML`
  String get aggregatePreviewYaml {
    return Intl.message(
      'YAML',
      name: 'aggregatePreviewYaml',
      desc: '',
      args: [],
    );
  }

  /// `Source YAML`
  String get aggregatePreviewSourceYaml {
    return Intl.message(
      'Source YAML',
      name: 'aggregatePreviewSourceYaml',
      desc: '',
      args: [],
    );
  }

  /// `Could not build the effective config`
  String get aggregatePreviewFailed {
    return Intl.message(
      'Could not build the effective config',
      name: 'aggregatePreviewFailed',
      desc: '',
      args: [],
    );
  }

  /// `This is the final config handed to the kernel`
  String get aggregatePreviewHint {
    return Intl.message(
      'This is the final config handed to the kernel',
      name: 'aggregatePreviewHint',
      desc: '',
      args: [],
    );
  }

  /// `This YAML contains passwords and keys. Be careful when copying or sharing.`
  String get aggregatePreviewSensitive {
    return Intl.message(
      'This YAML contains passwords and keys. Be careful when copying or sharing.',
      name: 'aggregatePreviewSensitive',
      desc: '',
      args: [],
    );
  }

  /// `Updated {date}`
  String aggregateLastUpdated(Object date) {
    return Intl.message(
      'Updated $date',
      name: 'aggregateLastUpdated',
      desc: '',
      args: [date],
    );
  }

  /// `Members`
  String get aggregateMembers {
    return Intl.message(
      'Members',
      name: 'aggregateMembers',
      desc: '',
      args: [],
    );
  }

  /// `Group sources in the subscription list`
  String get aggregateHideSources {
    return Intl.message(
      'Group sources in the subscription list',
      name: 'aggregateHideSources',
      desc: '',
      args: [],
    );
  }

  /// `Sources stay available and can be managed under the aggregate card.`
  String get aggregateHideSourcesDesc {
    return Intl.message(
      'Sources stay available and can be managed under the aggregate card.',
      name: 'aggregateHideSourcesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Expand source subscriptions`
  String get aggregateExpandSources {
    return Intl.message(
      'Expand source subscriptions',
      name: 'aggregateExpandSources',
      desc: '',
      args: [],
    );
  }

  /// `Collapse source subscriptions`
  String get aggregateCollapseSources {
    return Intl.message(
      'Collapse source subscriptions',
      name: 'aggregateCollapseSources',
      desc: '',
      args: [],
    );
  }

  /// `No subscription has joined the aggregate yet`
  String get aggregateNoMembers {
    return Intl.message(
      'No subscription has joined the aggregate yet',
      name: 'aggregateNoMembers',
      desc: '',
      args: [],
    );
  }

  /// `{alias} nodes`
  String aggregateMemberGroup(Object alias) {
    return Intl.message(
      '$alias nodes',
      name: 'aggregateMemberGroup',
      desc: '',
      args: [alias],
    );
  }

  /// `{alias} auto`
  String aggregateMemberAuto(Object alias) {
    return Intl.message(
      '$alias auto',
      name: 'aggregateMemberAuto',
      desc: '',
      args: [alias],
    );
  }

  /// `Aggregate nodes`
  String get aggregateGroupNodes {
    return Intl.message(
      'Aggregate nodes',
      name: 'aggregateGroupNodes',
      desc: '',
      args: [],
    );
  }

  /// `Aggregate auto`
  String get aggregateGroupAuto {
    return Intl.message(
      'Aggregate auto',
      name: 'aggregateGroupAuto',
      desc: '',
      args: [],
    );
  }

  /// `Ports, TUN and DNS always come from the current app settings.`
  String get aggregatePreviewNote {
    return Intl.message(
      'Ports, TUN and DNS always come from the current app settings.',
      name: 'aggregatePreviewNote',
      desc: '',
      args: [],
    );
  }

  /// `Current`
  String get aggregateCurrent {
    return Intl.message(
      'Current',
      name: 'aggregateCurrent',
      desc: '',
      args: [],
    );
  }

  /// `Member`
  String get aggregateNotCurrent {
    return Intl.message(
      'Member',
      name: 'aggregateNotCurrent',
      desc: '',
      args: [],
    );
  }

  /// `Manage aggregate`
  String get aggregateManage {
    return Intl.message(
      'Manage aggregate',
      name: 'aggregateManage',
      desc: '',
      args: [],
    );
  }

  /// `Member scripts run only when that profile has script override enabled; node-pool mode does not merge member rules or groups.`
  String get aggregateMemberScriptNote {
    return Intl.message(
      'Member scripts run only when that profile has script override enabled; node-pool mode does not merge member rules or groups.',
      name: 'aggregateMemberScriptNote',
      desc: '',
      args: [],
    );
  }

  /// `Source subscription missing`
  String get aggregateSourceMissing {
    return Intl.message(
      'Source subscription missing',
      name: 'aggregateSourceMissing',
      desc: '',
      args: [],
    );
  }

  /// `Remove this subscription from these aggregates before deleting it: {names}`
  String aggregateSourceInUse(Object names) {
    return Intl.message(
      'Remove this subscription from these aggregates before deleting it: $names',
      name: 'aggregateSourceInUse',
      desc: '',
      args: [names],
    );
  }

  /// `Public risk indicators are available. Purity and scenario scores are not provided.`
  String get ipRiskPublicReportNote {
    return Intl.message(
      'Public risk indicators are available. Purity and scenario scores are not provided.',
      name: 'ipRiskPublicReportNote',
      desc: '',
      args: [],
    );
  }

  /// `Information shown`
  String get ipInfoFieldsTitle {
    return Intl.message(
      'Information shown',
      name: 'ipInfoFieldsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Download and install`
  String get downloadAndInstall {
    return Intl.message(
      'Download and install',
      name: 'downloadAndInstall',
      desc: '',
      args: [],
    );
  }

  /// `Preparing the installer`
  String get preparingInstall {
    return Intl.message(
      'Preparing the installer',
      name: 'preparingInstall',
      desc: '',
      args: [],
    );
  }

  /// `Update download failed`
  String get updateDownloadFailed {
    return Intl.message(
      'Update download failed',
      name: 'updateDownloadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Allow Fluxora to install apps in system settings, then try again`
  String get installPermissionRequired {
    return Intl.message(
      'Allow Fluxora to install apps in system settings, then try again',
      name: 'installPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `Quick switch`
  String get quickSwitch {
    return Intl.message(
      'Quick switch',
      name: 'quickSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Switch card`
  String get switchCard {
    return Intl.message('Switch card', name: 'switchCard', desc: '', args: []);
  }

  /// `Combine a base profile with nodes from other subscriptions`
  String get aggregateAddDescription {
    return Intl.message(
      'Combine a base profile with nodes from other subscriptions',
      name: 'aggregateAddDescription',
      desc: '',
      args: [],
    );
  }

  /// `Drag cards to sort`
  String get profileDragSort {
    return Intl.message(
      'Drag cards to sort',
      name: 'profileDragSort',
      desc: '',
      args: [],
    );
  }

  /// `Hold and drag a card. Changes are saved automatically.`
  String get profileDragSortHint {
    return Intl.message(
      'Hold and drag a card. Changes are saved automatically.',
      name: 'profileDragSortHint',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get profileSortDone {
    return Intl.message('Done', name: 'profileSortDone', desc: '', args: []);
  }

  /// `Subscription User-Agent`
  String get profileUserAgent {
    return Intl.message(
      'Subscription User-Agent',
      name: 'profileUserAgent',
      desc: '',
      args: [],
    );
  }

  /// `Default (Fluxora)`
  String get profileUserAgentHint {
    return Intl.message(
      'Default (Fluxora)',
      name: 'profileUserAgentHint',
      desc: '',
      args: [],
    );
  }

  /// `Use a single line of printable ASCII characters.`
  String get profileUserAgentInvalid {
    return Intl.message(
      'Use a single line of printable ASCII characters.',
      name: 'profileUserAgentInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Only for this subscription download. The connection may be insecure.`
  String get profileSkipCertVerifyHint {
    return Intl.message(
      'Only for this subscription download. The connection may be insecure.',
      name: 'profileSkipCertVerifyHint',
      desc: '',
      args: [],
    );
  }

  /// `Connection status`
  String get connectionStatus {
    return Intl.message(
      'Connection status',
      name: 'connectionStatus',
      desc: '',
      args: [],
    );
  }

  /// `Disconnected`
  String get connectionDisconnected {
    return Intl.message(
      'Disconnected',
      name: 'connectionDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get connectionConnected {
    return Intl.message(
      'Connected',
      name: 'connectionConnected',
      desc: '',
      args: [],
    );
  }

  /// `Network not verified yet`
  String get connectionAwaitingCheck {
    return Intl.message(
      'Network not verified yet',
      name: 'connectionAwaitingCheck',
      desc: '',
      args: [],
    );
  }

  /// `Tested path is reachable`
  String get connectionPathVerified {
    return Intl.message(
      'Tested path is reachable',
      name: 'connectionPathVerified',
      desc: '',
      args: [],
    );
  }

  /// `Connection limited`
  String get connectionLimited {
    return Intl.message(
      'Connection limited',
      name: 'connectionLimited',
      desc: '',
      args: [],
    );
  }

  /// `No node selected`
  String get connectionNoSelection {
    return Intl.message(
      'No node selected',
      name: 'connectionNoSelection',
      desc: '',
      args: [],
    );
  }

  /// `Operation failed`
  String get connectionOperationFailed {
    return Intl.message(
      'Operation failed',
      name: 'connectionOperationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Open details to review the error`
  String get connectionOpenDetails {
    return Intl.message(
      'Open details to review the error',
      name: 'connectionOpenDetails',
      desc: '',
      args: [],
    );
  }

  /// `Resolved node`
  String get connectionResolvedNode {
    return Intl.message(
      'Resolved node',
      name: 'connectionResolvedNode',
      desc: '',
      args: [],
    );
  }

  /// `Last network detection IP`
  String get connectionLastIp {
    return Intl.message(
      'Last network detection IP',
      name: 'connectionLastIp',
      desc: '',
      args: [],
    );
  }

  /// `Latency and network checks describe the tested path only. The last IP result may precede a node change.`
  String get connectionCheckScope {
    return Intl.message(
      'Latency and network checks describe the tested path only. The last IP result may precede a node change.',
      name: 'connectionCheckScope',
      desc: '',
      args: [],
    );
  }

  /// `Enabled`
  String get connectionEnabled {
    return Intl.message(
      'Enabled',
      name: 'connectionEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Disabled`
  String get connectionDisabled {
    return Intl.message(
      'Disabled',
      name: 'connectionDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Connection details`
  String get connectionDetails {
    return Intl.message(
      'Connection details',
      name: 'connectionDetails',
      desc: '',
      args: [],
    );
  }

  /// `Network exit`
  String get connectionExit {
    return Intl.message(
      'Network exit',
      name: 'connectionExit',
      desc: '',
      args: [],
    );
  }

  /// `Network environment`
  String get connectionEnvironment {
    return Intl.message(
      'Network environment',
      name: 'connectionEnvironment',
      desc: '',
      args: [],
    );
  }

  /// `Connection health`
  String get connectionHealth {
    return Intl.message(
      'Connection health',
      name: 'connectionHealth',
      desc: '',
      args: [],
    );
  }

  /// `Advanced connection info`
  String get connectionAdvanced {
    return Intl.message(
      'Advanced connection info',
      name: 'connectionAdvanced',
      desc: '',
      args: [],
    );
  }

  /// `Device timezone`
  String get connectionDeviceZone {
    return Intl.message(
      'Device timezone',
      name: 'connectionDeviceZone',
      desc: '',
      args: [],
    );
  }

  /// `Estimated exit timezone`
  String get connectionExitZone {
    return Intl.message(
      'Estimated exit timezone',
      name: 'connectionExitZone',
      desc: '',
      args: [],
    );
  }

  /// `Timezone difference`
  String get connectionZoneDifference {
    return Intl.message(
      'Timezone difference',
      name: 'connectionZoneDifference',
      desc: '',
      args: [],
    );
  }

  /// `Estimated from IP location. Different timezones do not imply a leak.`
  String get connectionZoneNote {
    return Intl.message(
      'Estimated from IP location. Different timezones do not imply a leak.',
      name: 'connectionZoneNote',
      desc: '',
      args: [],
    );
  }

  /// `Estimated from the offset at detection`
  String get connectionOffsetEstimate {
    return Intl.message(
      'Estimated from the offset at detection',
      name: 'connectionOffsetEstimate',
      desc: '',
      args: [],
    );
  }

  /// `Undetermined`
  String get connectionZoneUnknown {
    return Intl.message(
      'Undetermined',
      name: 'connectionZoneUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Not checked`
  String get connectionUntested {
    return Intl.message(
      'Not checked',
      name: 'connectionUntested',
      desc: '',
      args: [],
    );
  }

  /// `Previous check · stale`
  String get connectionStale {
    return Intl.message(
      'Previous check · stale',
      name: 'connectionStale',
      desc: '',
      args: [],
    );
  }

  /// `Observed result`
  String get connectionObserved {
    return Intl.message(
      'Observed result',
      name: 'connectionObserved',
      desc: '',
      args: [],
    );
  }

  /// `This is the exit of the lookup request. Other traffic may take different routes in rule mode.`
  String get connectionExitScope {
    return Intl.message(
      'This is the exit of the lookup request. Other traffic may take different routes in rule mode.',
      name: 'connectionExitScope',
      desc: '',
      args: [],
    );
  }

  /// `This lookup used the device network directly, not the proxy exit.`
  String get connectionDirectScope {
    return Intl.message(
      'This lookup used the device network directly, not the proxy exit.',
      name: 'connectionDirectScope',
      desc: '',
      args: [],
    );
  }

  /// `Domestic lookup result, using the current network rules.`
  String get connectionDomesticScope {
    return Intl.message(
      'Domestic lookup result, using the current network rules.',
      name: 'connectionDomesticScope',
      desc: '',
      args: [],
    );
  }

  /// `Browser environment`
  String get connectionBrowser {
    return Intl.message(
      'Browser environment',
      name: 'connectionBrowser',
      desc: '',
      args: [],
    );
  }

  /// `Requires a browser · not checked`
  String get connectionBrowserRequired {
    return Intl.message(
      'Requires a browser · not checked',
      name: 'connectionBrowserRequired',
      desc: '',
      args: [],
    );
  }

  /// `System network takeover`
  String get connectionTakeover {
    return Intl.message(
      'System network takeover',
      name: 'connectionTakeover',
      desc: '',
      args: [],
    );
  }

  /// `Proxy path`
  String get connectionProxyPath {
    return Intl.message(
      'Proxy path',
      name: 'connectionProxyPath',
      desc: '',
      args: [],
    );
  }

  /// `DNS resolution`
  String get connectionDns {
    return Intl.message(
      'DNS resolution',
      name: 'connectionDns',
      desc: '',
      args: [],
    );
  }

  /// `Look up DNS`
  String get connectionDnsLookup {
    return Intl.message(
      'Look up DNS',
      name: 'connectionDnsLookup',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get connectionRefresh {
    return Intl.message(
      'Check again',
      name: 'connectionRefresh',
      desc: '',
      args: [],
    );
  }

  /// `Exit location`
  String get connectionRegion {
    return Intl.message(
      'Exit location',
      name: 'connectionRegion',
      desc: '',
      args: [],
    );
  }

  /// `Checked at`
  String get connectionDetectedAt {
    return Intl.message(
      'Checked at',
      name: 'connectionDetectedAt',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get connectionSource {
    return Intl.message('Source', name: 'connectionSource', desc: '', args: []);
  }

  /// `Download speed`
  String get connectionDownload {
    return Intl.message(
      'Download speed',
      name: 'connectionDownload',
      desc: '',
      args: [],
    );
  }

  /// `Upload speed`
  String get connectionUpload {
    return Intl.message(
      'Upload speed',
      name: 'connectionUpload',
      desc: '',
      args: [],
    );
  }

  /// `DNS override summary`
  String get connectionDnsConfig {
    return Intl.message(
      'DNS override summary',
      name: 'connectionDnsConfig',
      desc: '',
      args: [],
    );
  }

  /// `From profile and scripts; runtime DNS not inspected`
  String get connectionProfileDns {
    return Intl.message(
      'From profile and scripts; runtime DNS not inspected',
      name: 'connectionProfileDns',
      desc: '',
      args: [],
    );
  }

  /// `Configured topology · not a path verification`
  String get connectionKnownTopology {
    return Intl.message(
      'Configured topology · not a path verification',
      name: 'connectionKnownTopology',
      desc: '',
      args: [],
    );
  }

  /// `No runtime snapshot`
  String get connectionNoSnapshot {
    return Intl.message(
      'No runtime snapshot',
      name: 'connectionNoSnapshot',
      desc: '',
      args: [],
    );
  }

  /// `Only this name, record type and resolver were checked. This is not a DNS leak test.`
  String get connectionDnsScope {
    return Intl.message(
      'Only this name, record type and resolver were checked. This is not a DNS leak test.',
      name: 'connectionDnsScope',
      desc: '',
      args: [],
    );
  }

  /// `Same current offset`
  String get connectionSameZone {
    return Intl.message(
      'Same current offset',
      name: 'connectionSameZone',
      desc: '',
      args: [],
    );
  }

  /// `Current node`
  String get connectionCurrentNode {
    return Intl.message(
      'Current node',
      name: 'connectionCurrentNode',
      desc: '',
      args: [],
    );
  }

  /// `Connection duration`
  String get connectionDuration {
    return Intl.message(
      'Connection duration',
      name: 'connectionDuration',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid server and port (1–65535).`
  String get proxyCheckInvalidAddress {
    return Intl.message(
      'Enter a valid server and port (1–65535).',
      name: 'proxyCheckInvalidAddress',
      desc: '',
      args: [],
    );
  }

  /// `Start the service before testing through the current connection.`
  String get proxyCheckStartService {
    return Intl.message(
      'Start the service before testing through the current connection.',
      name: 'proxyCheckStartService',
      desc: '',
      args: [],
    );
  }

  /// `Direct connection`
  String get proxyCheckDirect {
    return Intl.message(
      'Direct connection',
      name: 'proxyCheckDirect',
      desc: '',
      args: [],
    );
  }

  /// `Current connection`
  String get proxyCheckCurrentRoute {
    return Intl.message(
      'Current connection',
      name: 'proxyCheckCurrentRoute',
      desc: '',
      args: [],
    );
  }

  /// `Tests these credentials and the HTTPS exit directly, without using the entry hop.`
  String get proxyCheckDirectHint {
    return Intl.message(
      'Tests these credentials and the HTTPS exit directly, without using the entry hop.',
      name: 'proxyCheckDirectHint',
      desc: '',
      args: [],
    );
  }

  /// `Reaches this proxy through the running rules, then verifies its credentials and HTTPS exit. This does not test each configured hop.`
  String get proxyCheckCurrentRouteHint {
    return Intl.message(
      'Reaches this proxy through the running rules, then verifies its credentials and HTTPS exit. This does not test each configured hop.',
      name: 'proxyCheckCurrentRouteHint',
      desc: '',
      args: [],
    );
  }

  /// `Authentication: credentials accepted`
  String get proxyCheckAuthVerified {
    return Intl.message(
      'Authentication: credentials accepted',
      name: 'proxyCheckAuthVerified',
      desc: '',
      args: [],
    );
  }

  /// `Authentication: not required; password was not verified`
  String get proxyCheckAuthNotRequired {
    return Intl.message(
      'Authentication: not required; password was not verified',
      name: 'proxyCheckAuthNotRequired',
      desc: '',
      args: [],
    );
  }

  /// `Authentication: rejected`
  String get proxyCheckAuthRejected {
    return Intl.message(
      'Authentication: rejected',
      name: 'proxyCheckAuthRejected',
      desc: '',
      args: [],
    );
  }

  /// `Authentication: not verified`
  String get proxyCheckAuthUnknown {
    return Intl.message(
      'Authentication: not verified',
      name: 'proxyCheckAuthUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Exit IP`
  String get proxyCheckExit {
    return Intl.message('Exit IP', name: 'proxyCheckExit', desc: '', args: []);
  }

  /// `Residential classification: not verified by the IP data source`
  String get proxyCheckResidentialUnknown {
    return Intl.message(
      'Residential classification: not verified by the IP data source',
      name: 'proxyCheckResidentialUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Optional offline rules. Download in advance to use bundle-backed rules without a network connection.`
  String get optionalMrsDescription {
    return Intl.message(
      'Optional offline rules. Download in advance to use bundle-backed rules without a network connection.',
      name: 'optionalMrsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded the first time you open the web dashboard. A saved copy remains available offline.`
  String get optionalDashboardDescription {
    return Intl.message(
      'Downloaded the first time you open the web dashboard. A saved copy remains available offline.',
      name: 'optionalDashboardDescription',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded · available offline`
  String get optionalResourceReady {
    return Intl.message(
      'Downloaded · available offline',
      name: 'optionalResourceReady',
      desc: '',
      args: [],
    );
  }

  /// `Download failed. Check your connection and retry.`
  String get optionalResourceFailed {
    return Intl.message(
      'Download failed. Check your connection and retry.',
      name: 'optionalResourceFailed',
      desc: '',
      args: [],
    );
  }

  /// `One package or process name per line`
  String get processNamesHint {
    return Intl.message(
      'One package or process name per line',
      name: 'processNamesHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a package or process name on each line, without commas or control characters.`
  String get processNamesInvalid {
    return Intl.message(
      'Enter a package or process name on each line, without commas or control characters.',
      name: 'processNamesInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Quick control`
  String get quickControlTitle {
    return Intl.message(
      'Quick control',
      name: 'quickControlTitle',
      desc: '',
      args: [],
    );
  }

  /// `Quick control settings`
  String get quickControlSettings {
    return Intl.message(
      'Quick control settings',
      name: 'quickControlSettings',
      desc: '',
      args: [],
    );
  }

  /// `Show proxy mode`
  String get quickControlShowMode {
    return Intl.message(
      'Show proxy mode',
      name: 'quickControlShowMode',
      desc: '',
      args: [],
    );
  }

  /// `Show node switching`
  String get quickControlShowNode {
    return Intl.message(
      'Show node switching',
      name: 'quickControlShowNode',
      desc: '',
      args: [],
    );
  }

  /// `Show system proxy`
  String get quickControlShowProxy {
    return Intl.message(
      'Show system proxy',
      name: 'quickControlShowProxy',
      desc: '',
      args: [],
    );
  }

  /// `Show TUN switch`
  String get quickControlShowTun {
    return Intl.message(
      'Show TUN switch',
      name: 'quickControlShowTun',
      desc: '',
      args: [],
    );
  }

  /// `Show connection diagnostics`
  String get quickControlShowDiagnostics {
    return Intl.message(
      'Show connection diagnostics',
      name: 'quickControlShowDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Show live traffic`
  String get quickControlShowSpeed {
    return Intl.message(
      'Show live traffic',
      name: 'quickControlShowSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Open quick control on tile long press`
  String get quickControlTileLongPress {
    return Intl.message(
      'Open quick control on tile long press',
      name: 'quickControlTileLongPress',
      desc: '',
      args: [],
    );
  }

  /// `Off opens the Fluxora app instead.`
  String get quickControlTileLongPressDescription {
    return Intl.message(
      'Off opens the Fluxora app instead.',
      name: 'quickControlTileLongPressDescription',
      desc: '',
      args: [],
    );
  }

  /// `Confirm before stopping`
  String get quickControlConfirmStop {
    return Intl.message(
      'Confirm before stopping',
      name: 'quickControlConfirmStop',
      desc: '',
      args: [],
    );
  }

  /// `Stop the current connection?`
  String get quickControlStopQuestion {
    return Intl.message(
      'Stop the current connection?',
      name: 'quickControlStopQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Keep existing behaviour`
  String get quickControlLegacyClick {
    return Intl.message(
      'Keep existing behaviour',
      name: 'quickControlLegacyClick',
      desc: '',
      args: [],
    );
  }

  /// `Open Fluxora`
  String get quickControlApplication {
    return Intl.message(
      'Open Fluxora',
      name: 'quickControlApplication',
      desc: '',
      args: [],
    );
  }

  /// `Native menu`
  String get quickControlMenu {
    return Intl.message(
      'Native menu',
      name: 'quickControlMenu',
      desc: '',
      args: [],
    );
  }

  /// `Restore quick control defaults`
  String get quickControlRestore {
    return Intl.message(
      'Restore quick control defaults',
      name: 'quickControlRestore',
      desc: '',
      args: [],
    );
  }

  /// `The system has not confirmed the change. Check connection details.`
  String get quickControlUnconfirmed {
    return Intl.message(
      'The system has not confirmed the change. Check connection details.',
      name: 'quickControlUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Opens inside Fluxora on this platform.`
  String get quickControlInApp {
    return Intl.message(
      'Opens inside Fluxora on this platform.',
      name: 'quickControlInApp',
      desc: '',
      args: [],
    );
  }

  /// `Your desktop environment controls tray clicks. Use the menu or this page to open quick control.`
  String get quickControlLinuxMenu {
    return Intl.message(
      'Your desktop environment controls tray clicks. Use the menu or this page to open quick control.',
      name: 'quickControlLinuxMenu',
      desc: '',
      args: [],
    );
  }

  /// `More nodes…`
  String get quickControlMoreNodes {
    return Intl.message(
      'More nodes…',
      name: 'quickControlMoreNodes',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics`
  String get quickControlDiagnostics {
    return Intl.message(
      'Diagnostics',
      name: 'quickControlDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Not confirmed`
  String get quickControlUnknown {
    return Intl.message(
      'Not confirmed',
      name: 'quickControlUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Cancel connection`
  String get quickControlCancelStart {
    return Intl.message(
      'Cancel connection',
      name: 'quickControlCancelStart',
      desc: '',
      args: [],
    );
  }

  /// `System proxy switching is unavailable in this platform backend.`
  String get quickControlProxyUnavailable {
    return Intl.message(
      'System proxy switching is unavailable in this platform backend.',
      name: 'quickControlProxyUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Proxy chain settings`
  String get profileChainEditorTitle {
    return Intl.message(
      'Proxy chain settings',
      name: 'profileChainEditorTitle',
      desc: '',
      args: [],
    );
  }

  /// `Draft route`
  String get profileChainDraftPreview {
    return Intl.message(
      'Draft route',
      name: 'profileChainDraftPreview',
      desc: '',
      args: [],
    );
  }

  /// `Unsaved`
  String get profileChainUnsaved {
    return Intl.message(
      'Unsaved',
      name: 'profileChainUnsaved',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get profileChainInactive {
    return Intl.message(
      'Off',
      name: 'profileChainInactive',
      desc: '',
      args: [],
    );
  }

  /// `Enable this profile’s chain`
  String get profileChainEnableTitle {
    return Intl.message(
      'Enable this profile’s chain',
      name: 'profileChainEnableTitle',
      desc: '',
      args: [],
    );
  }

  /// `Use the selected entry and exit`
  String get profileChainEnableHint {
    return Intl.message(
      'Use the selected entry and exit',
      name: 'profileChainEnableHint',
      desc: '',
      args: [],
    );
  }

  /// `Selections are kept; the chain will not be enabled`
  String get profileChainDisabledHint {
    return Intl.message(
      'Selections are kept; the chain will not be enabled',
      name: 'profileChainDisabledHint',
      desc: '',
      args: [],
    );
  }

  /// `Entry proxy`
  String get profileChainPreRole {
    return Intl.message(
      'Entry proxy',
      name: 'profileChainPreRole',
      desc: '',
      args: [],
    );
  }

  /// `Exit proxy`
  String get profileChainLandingRole {
    return Intl.message(
      'Exit proxy',
      name: 'profileChainLandingRole',
      desc: '',
      args: [],
    );
  }

  /// `Choose a node`
  String get profileChainChoose {
    return Intl.message(
      'Choose a node',
      name: 'profileChainChoose',
      desc: '',
      args: [],
    );
  }

  /// `This node is no longer in the profile. Select another.`
  String get profileChainMissingNode {
    return Intl.message(
      'This node is no longer in the profile. Select another.',
      name: 'profileChainMissingNode',
      desc: '',
      args: [],
    );
  }

  /// `Dynamic configuration; checked when applied`
  String get profileChainDeferredNode {
    return Intl.message(
      'Dynamic configuration; checked when applied',
      name: 'profileChainDeferredNode',
      desc: '',
      args: [],
    );
  }

  /// `No nodes in this profile. Check its configuration first.`
  String get profileChainEmpty {
    return Intl.message(
      'No nodes in this profile. Check its configuration first.',
      name: 'profileChainEmpty',
      desc: '',
      args: [],
    );
  }

  /// `The route has conflicting references. Check the selected nodes.`
  String get profileChainInvalidPath {
    return Intl.message(
      'The route has conflicting references. Check the selected nodes.',
      name: 'profileChainInvalidPath',
      desc: '',
      args: [],
    );
  }

  /// `Set up a WARP key first`
  String get profileChainWarpMissing {
    return Intl.message(
      'Set up a WARP key first',
      name: 'profileChainWarpMissing',
      desc: '',
      args: [],
    );
  }

  /// `Reading profile nodes…`
  String get profileChainLoading {
    return Intl.message(
      'Reading profile nodes…',
      name: 'profileChainLoading',
      desc: '',
      args: [],
    );
  }

  /// `Saving and applying…`
  String get profileChainSaving {
    return Intl.message(
      'Saving and applying…',
      name: 'profileChainSaving',
      desc: '',
      args: [],
    );
  }

  /// `Policy group`
  String get profileChainPolicy {
    return Intl.message(
      'Policy group',
      name: 'profileChainPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Global chain is enabled; these profile settings will be retained`
  String get profileChainGlobalOverride {
    return Intl.message(
      'Global chain is enabled; these profile settings will be retained',
      name: 'profileChainGlobalOverride',
      desc: '',
      args: [],
    );
  }

  /// `WARP entry`
  String get profileChainWarpEntry {
    return Intl.message(
      'WARP entry',
      name: 'profileChainWarpEntry',
      desc: '',
      args: [],
    );
  }

  /// `WARP exit`
  String get profileChainWarpExit {
    return Intl.message(
      'WARP exit',
      name: 'profileChainWarpExit',
      desc: '',
      args: [],
    );
  }

  /// `Widen the window to expand navigation`
  String get uiWidenTheWindowToExpandNavigation {
    return Intl.message(
      'Widen the window to expand navigation',
      name: 'uiWidenTheWindowToExpandNavigation',
      desc: 'Fluxora UI: lib/manager/app_manager.dart',
      args: [],
    );
  }

  /// `Collapse navigation`
  String get uiCollapseNavigation {
    return Intl.message(
      'Collapse navigation',
      name: 'uiCollapseNavigation',
      desc: 'Fluxora UI: lib/manager/app_manager.dart',
      args: [],
    );
  }

  /// `Expand navigation`
  String get uiExpandNavigation {
    return Intl.message(
      'Expand navigation',
      name: 'uiExpandNavigation',
      desc: 'Fluxora UI: lib/manager/app_manager.dart',
      args: [],
    );
  }

  /// `Could not import the icon`
  String get uiCouldNotImportTheIcon {
    return Intl.message(
      'Could not import the icon',
      name: 'uiCouldNotImportTheIcon',
      desc: 'Fluxora UI: lib/manager/window_manager.dart',
      args: [],
    );
  }

  /// `Font size`
  String get uiFontSize {
    return Intl.message(
      'Font size',
      name: 'uiFontSize',
      desc: 'Fluxora UI: lib/pages/editor.dart',
      args: [],
    );
  }

  /// `The launcher declined the shortcut request`
  String get uiTheLauncherDeclinedTheShortcutRequest {
    return Intl.message(
      'The launcher declined the shortcut request',
      name: 'uiTheLauncherDeclinedTheShortcutRequest',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Custom icon`
  String get uiCustomIcon {
    return Intl.message(
      'Custom icon',
      name: 'uiCustomIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Shown in the app and available as a home screen shortcut.`
  String get uiShownInTheAppAndAvailableAsA {
    return Intl.message(
      'Shown in the app and available as a home screen shortcut.',
      name: 'uiShownInTheAppAndAvailableAsA',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Shown in About, theme previews and the desktop sidebar.`
  String get uiShownInAboutThemePreviewsAndTheDesktop {
    return Intl.message(
      'Shown in About, theme previews and the desktop sidebar.',
      name: 'uiShownInAboutThemePreviewsAndTheDesktop',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Replace image`
  String get uiReplaceImage {
    return Intl.message(
      'Replace image',
      name: 'uiReplaceImage',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Import image`
  String get uiImportImage {
    return Intl.message(
      'Import image',
      name: 'uiImportImage',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Use preset`
  String get uiUsePreset {
    return Intl.message(
      'Use preset',
      name: 'uiUsePreset',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Add home screen shortcut`
  String get uiAddHomeScreenShortcut {
    return Intl.message(
      'Add home screen shortcut',
      name: 'uiAddHomeScreenShortcut',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Last saved`
  String get uiLastSaved {
    return Intl.message(
      'Last saved',
      name: 'uiLastSaved',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Light icon`
  String get uiLightIcon {
    return Intl.message(
      'Light icon',
      name: 'uiLightIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Apply changes the launcher icon. Your launcher may refresh later.`
  String get uiApplyChangesTheLauncherIconYourLauncherMay {
    return Intl.message(
      'Apply changes the launcher icon. Your launcher may refresh later.',
      name: 'uiApplyChangesTheLauncherIconYourLauncherMay',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Saves the in-app icon. Dynamic installed app icons are unavailable on this platform.`
  String get uiSavesTheInAppIconDynamicInstalledApp {
    return Intl.message(
      'Saves the in-app icon. Dynamic installed app icons are unavailable on this platform.',
      name: 'uiSavesTheInAppIconDynamicInstalledApp',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Apply icon`
  String get uiApplyIcon {
    return Intl.message(
      'Apply icon',
      name: 'uiApplyIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Save in-app icon`
  String get uiSaveInAppIcon {
    return Intl.message(
      'Save in-app icon',
      name: 'uiSaveInAppIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Icon setting failed`
  String get uiIconSettingFailed {
    return Intl.message(
      'Icon setting failed',
      name: 'uiIconSettingFailed',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Retry reading system icon`
  String get uiRetryReadingSystemIcon {
    return Intl.message(
      'Retry reading system icon',
      name: 'uiRetryReadingSystemIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Quick Settings`
  String get uiQuickSettings {
    return Intl.message(
      'Quick Settings',
      name: 'uiQuickSettings',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Tray icon`
  String get uiTrayIcon {
    return Intl.message(
      'Tray icon',
      name: 'uiTrayIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Monochrome F, tinted by the system.`
  String get uiMonochromeFTintedByTheSystem {
    return Intl.message(
      'Monochrome F, tinted by the system.',
      name: 'uiMonochromeFTintedByTheSystem',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Dedicated monochrome F, controlled by tray settings.`
  String get uiDedicatedMonochromeFControlledByTraySettings {
    return Intl.message(
      'Dedicated monochrome F, controlled by tray settings.',
      name: 'uiDedicatedMonochromeFControlledByTraySettings',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Notification small icon`
  String get uiNotificationSmallIcon {
    return Intl.message(
      'Notification small icon',
      name: 'uiNotificationSmallIcon',
      desc: 'Fluxora UI: lib/views/app_icons.dart',
      args: [],
    );
  }

  /// `Could not use the image or save settings. Choose an image under 20 MB and check available storage.`
  String get uiCouldNotUseTheImageOrSaveSettings {
    return Intl.message(
      'Could not use the image or save settings. Choose an image under 20 MB and check available storage.',
      name: 'uiCouldNotUseTheImageOrSaveSettings',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Shared across Home, Proxies, Profiles and Settings`
  String get uiSharedAcrossHomeProxiesProfilesAndSettings {
    return Intl.message(
      'Shared across Home, Proxies, Profiles and Settings',
      name: 'uiSharedAcrossHomeProxiesProfilesAndSettings',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Page preview`
  String get uiPagePreview {
    return Intl.message(
      'Page preview',
      name: 'uiPagePreview',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Change image`
  String get uiChangeImage {
    return Intl.message(
      'Change image',
      name: 'uiChangeImage',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Choose image`
  String get uiChooseImage {
    return Intl.message(
      'Choose image',
      name: 'uiChooseImage',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Reset background`
  String get uiResetBackground {
    return Intl.message(
      'Reset background',
      name: 'uiResetBackground',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Background blur`
  String get uiBackgroundBlur {
    return Intl.message(
      'Background blur',
      name: 'uiBackgroundBlur',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Background shade`
  String get uiBackgroundShade {
    return Intl.message(
      'Background shade',
      name: 'uiBackgroundShade',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `Card opacity`
  String get uiCardOpacity {
    return Intl.message(
      'Card opacity',
      name: 'uiCardOpacity',
      desc: 'Fluxora UI: lib/views/background_settings.dart',
      args: [],
    );
  }

  /// `The operation did not finish. Check the file and storage permissions, then retry.`
  String get uiTheOperationDidNotFinishCheckTheFile {
    return Intl.message(
      'The operation did not finish. Check the file and storage permissions, then retry.',
      name: 'uiTheOperationDidNotFinishCheckTheFile',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Processing backup operation`
  String get uiProcessingBackupOperation {
    return Intl.message(
      'Processing backup operation',
      name: 'uiProcessingBackupOperation',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Checking connection…`
  String get uiCheckingConnection {
    return Intl.message(
      'Checking connection…',
      name: 'uiCheckingConnection',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `View backups`
  String get uiViewBackups {
    return Intl.message(
      'View backups',
      name: 'uiViewBackups',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Preview restore`
  String get uiPreviewRestore {
    return Intl.message(
      'Preview restore',
      name: 'uiPreviewRestore',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `View backup`
  String get uiViewBackup {
    return Intl.message(
      'View backup',
      name: 'uiViewBackup',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Backup contents`
  String get uiBackupContents {
    return Intl.message(
      'Backup contents',
      name: 'uiBackupContents',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Export backup`
  String get uiExportBackup {
    return Intl.message(
      'Export backup',
      name: 'uiExportBackup',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Export incomplete backup`
  String get uiExportIncompleteBackup {
    return Intl.message(
      'Export incomplete backup',
      name: 'uiExportIncompleteBackup',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `File integrity verified`
  String get uiFileIntegrityVerified {
    return Intl.message(
      'File integrity verified',
      name: 'uiFileIntegrityVerified',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Legacy format: no integrity manifest`
  String get uiLegacyFormatNoIntegrityManifest {
    return Intl.message(
      'Legacy format: no integrity manifest',
      name: 'uiLegacyFormatNoIntegrityManifest',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Schema`
  String get uiSchema {
    return Intl.message(
      'Schema',
      name: 'uiSchema',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `{value0} profiles · {value1} scripts`
  String uiProfilesScripts(Object value0, Object value1) {
    return Intl.message(
      '$value0 profiles · $value1 scripts',
      name: 'uiProfilesScripts',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0, value1],
    );
  }

  /// `Complete within the included scope`
  String get uiCompleteWithinTheIncludedScope {
    return Intl.message(
      'Complete within the included scope',
      name: 'uiCompleteWithinTheIncludedScope',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Incomplete backup or invalid configuration`
  String get uiIncompleteBackupOrInvalidConfiguration {
    return Intl.message(
      'Incomplete backup or invalid configuration',
      name: 'uiIncompleteBackupOrInvalidConfiguration',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Included and excluded data`
  String get uiIncludedAndExcludedData {
    return Intl.message(
      'Included and excluded data',
      name: 'uiIncludedAndExcludedData',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Includes settings, profile bodies, downloaded proxy-provider caches, scripts, chain settings, node overrides and icon collections.`
  String get uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches {
    return Intl.message(
      'Includes settings, profile bodies, downloaded proxy-provider caches, scripts, chain settings, node overrides and icon collections.',
      name: 'uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Excludes WARP accounts, helper credentials, runtime history, shared rule caches, geodata and system network state. External providers may still need network access.`
  String get uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared {
    return Intl.message(
      'Excludes WARP accounts, helper credentials, runtime history, shared rule caches, geodata and system network state. External providers may still need network access.',
      name: 'uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Legacy backups from other clients import profiles only.`
  String get uiLegacyBackupsFromOtherClientsImportProfilesOnly {
    return Intl.message(
      'Legacy backups from other clients import profiles only.',
      name: 'uiLegacyBackupsFromOtherClientsImportProfilesOnly',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Validation does not guarantee runtime success. Scripts were not executed; restore only trusted backups.`
  String get uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere {
    return Intl.message(
      'Validation does not guarantee runtime success. Scripts were not executed; restore only trusted backups.',
      name: 'uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `{value0} more issues.`
  String uiMoreIssues(Object value0) {
    return Intl.message(
      '$value0 more issues.',
      name: 'uiMoreIssues',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0],
    );
  }

  /// `{value0} preflight findings`
  String uiPreflightFindings(Object value0) {
    return Intl.message(
      '$value0 preflight findings',
      name: 'uiPreflightFindings',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0],
    );
  }

  /// `Showing the first 20 findings.`
  String get uiShowingTheFirstFindings {
    return Intl.message(
      'Showing the first 20 findings.',
      name: 'uiShowingTheFirstFindings',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `More profiles ({value0})`
  String uiMoreProfiles(Object value0) {
    return Intl.message(
      'More profiles ($value0)',
      name: 'uiMoreProfiles',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0],
    );
  }

  /// `Restore preview`
  String get uiRestorePreview {
    return Intl.message(
      'Restore preview',
      name: 'uiRestorePreview',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Confirm restore`
  String get uiConfirmRestore {
    return Intl.message(
      'Confirm restore',
      name: 'uiConfirmRestore',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Preview only — nothing applied`
  String get uiPreviewOnlyNothingApplied {
    return Intl.message(
      'Preview only — nothing applied',
      name: 'uiPreviewOnlyNothingApplied',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Confirming writes local configuration.`
  String get uiConfirmingWritesLocalConfiguration {
    return Intl.message(
      'Confirming writes local configuration.',
      name: 'uiConfirmingWritesLocalConfiguration',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Missing or invalid contents block restore.`
  String get uiMissingOrInvalidContentsBlockRestore {
    return Intl.message(
      'Missing or invalid contents block restore.',
      name: 'uiMissingOrInvalidContentsBlockRestore',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Settings and references`
  String get uiSettingsAndReferences {
    return Intl.message(
      'Settings and references',
      name: 'uiSettingsAndReferences',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `More differences ({value0})`
  String uiMoreDifferences(Object value0) {
    return Intl.message(
      'More differences ($value0)',
      name: 'uiMoreDifferences',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0],
    );
  }

  /// `{value0} changes`
  String uiChanges(Object value0) {
    return Intl.message(
      '$value0 changes',
      name: 'uiChanges',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0],
    );
  }

  /// `Secret changed; values are hidden.`
  String get uiSecretChangedValuesAreHidden {
    return Intl.message(
      'Secret changed; values are hidden.',
      name: 'uiSecretChangedValuesAreHidden',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Show more`
  String get uiShowMore {
    return Intl.message(
      'Show more',
      name: 'uiShowMore',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Display is limited; {value0} total changes.`
  String uiDisplayIsLimitedTotalChanges(Object value0) {
    return Intl.message(
      'Display is limited; $value0 total changes.',
      name: 'uiDisplayIsLimitedTotalChanges',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [value0],
    );
  }

  /// `Backups contain subscription credentials, passwords and scripts. Keep them private; a lost password cannot be recovered.`
  String get uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep {
    return Intl.message(
      'Backups contain subscription credentials, passwords and scripts. Keep them private; a lost password cannot be recovered.',
      name: 'uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `I understand an unencrypted backup may expose credentials and passwords.`
  String get uiIConfirmExportingSecretsInPlaintext {
    return Intl.message(
      'I understand an unencrypted backup may expose credentials and passwords.',
      name: 'uiIConfirmExportingSecretsInPlaintext',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Connection basics`
  String get uiConnectionBasics {
    return Intl.message(
      'Connection basics',
      name: 'uiConnectionBasics',
      desc: 'Fluxora UI: lib/views/config/config.dart',
      args: [],
    );
  }

  /// `Resolution & inspection`
  String get uiResolutionInspection {
    return Intl.message(
      'Resolution & inspection',
      name: 'uiResolutionInspection',
      desc: 'Fluxora UI: lib/views/config/config.dart',
      args: [],
    );
  }

  /// `Advanced capabilities`
  String get uiAdvancedCapabilities {
    return Intl.message(
      'Advanced capabilities',
      name: 'uiAdvancedCapabilities',
      desc: 'Fluxora UI: lib/views/config/config.dart',
      args: [],
    );
  }

  /// `Reading system settings…`
  String get uiReadingSystemSettings {
    return Intl.message(
      'Reading system settings…',
      name: 'uiReadingSystemSettings',
      desc: 'Fluxora UI: lib/views/config/dns.dart',
      args: [],
    );
  }

  /// `Unavailable. Check the network and tap to retry.`
  String get uiUnavailableCheckTheNetworkAndTapToRetry {
    return Intl.message(
      'Unavailable. Check the network and tap to retry.',
      name: 'uiUnavailableCheckTheNetworkAndTapToRetry',
      desc: 'Fluxora UI: lib/views/config/dns.dart',
      args: [],
    );
  }

  /// `No named provider. Uses profile DNS; Android manages automatic mode.`
  String get uiNoNamedProviderUsesProfileDNSAndroidManages {
    return Intl.message(
      'No named provider. Uses profile DNS; Android manages automatic mode.',
      name: 'uiNoNamedProviderUsesProfileDNSAndroidManages',
      desc: 'Fluxora UI: lib/views/config/dns.dart',
      args: [],
    );
  }

  /// `{value0}\nApp queries use this provider without fallback. Only its address uses network DNS. Other profile, script and WARP DNS settings are temporarily suspended and preserved. LAN names may be unavailable. System DoT validation is not confirmed here.`
  String uiAppQueriesUseThisProviderWithoutFallbackOnly(Object value0) {
    return Intl.message(
      '$value0\nApp queries use this provider without fallback. Only its address uses network DNS. Other profile, script and WARP DNS settings are temporarily suspended and preserved. LAN names may be unavailable. System DoT validation is not confirmed here.',
      name: 'uiAppQueriesUseThisProviderWithoutFallbackOnly',
      desc: 'Fluxora UI: lib/views/config/dns.dart',
      args: [value0],
    );
  }

  /// `Android Private DNS`
  String get uiAndroidPrivateDNS {
    return Intl.message(
      'Android Private DNS',
      name: 'uiAndroidPrivateDNS',
      desc: 'Fluxora UI: lib/views/config/dns.dart',
      args: [],
    );
  }

  /// `Close connection`
  String get uiCloseConnection {
    return Intl.message(
      'Close connection',
      name: 'uiCloseConnection',
      desc: 'Fluxora UI: lib/views/connection/connections.dart',
      args: [],
    );
  }

  /// `Connection closed`
  String get uiConnectionClosed {
    return Intl.message(
      'Connection closed',
      name: 'uiConnectionClosed',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Any protocol`
  String get uiAnyProtocol {
    return Intl.message(
      'Any protocol',
      name: 'uiAnyProtocol',
      desc: 'Fluxora UI: lib/views/connection/connections.dart',
      args: [],
    );
  }

  /// `Refresh failed. Showing the last snapshot.`
  String get uiRefreshFailedShowingTheLastSnapshot {
    return Intl.message(
      'Refresh failed. Showing the last snapshot.',
      name: 'uiRefreshFailedShowingTheLastSnapshot',
      desc: 'Fluxora UI: lib/views/connection/connections.dart',
      args: [],
    );
  }

  /// `Loading connections…`
  String get uiLoadingConnections {
    return Intl.message(
      'Loading connections…',
      name: 'uiLoadingConnections',
      desc: 'Fluxora UI: lib/views/connection/connections.dart',
      args: [],
    );
  }

  /// `Connections unavailable`
  String get uiConnectionsUnavailable {
    return Intl.message(
      'Connections unavailable',
      name: 'uiConnectionsUnavailable',
      desc: 'Fluxora UI: lib/views/connection/connections.dart',
      args: [],
    );
  }

  /// `Rule unavailable`
  String get uiRuleUnavailable {
    return Intl.message(
      'Rule unavailable',
      name: 'uiRuleUnavailable',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Path unavailable`
  String get uiPathUnavailable {
    return Intl.message(
      'Path unavailable',
      name: 'uiPathUnavailable',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Not provided`
  String get uiNotProvided {
    return Intl.message(
      'Not provided',
      name: 'uiNotProvided',
      desc: 'Fluxora UI: lib/views/connection/item.dart, lib/views/dns_events.dart, lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Closed`
  String get uiClosed {
    return Intl.message(
      'Closed',
      name: 'uiClosed',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Status unknown`
  String get uiStatusUnknown {
    return Intl.message(
      'Status unknown',
      name: 'uiStatusUnknown',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Query this domain`
  String get uiQueryThisDomain {
    return Intl.message(
      'Query this domain',
      name: 'uiQueryThisDomain',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `DNS query`
  String get uiDNSQuery {
    return Intl.message(
      'DNS query',
      name: 'uiDNSQuery',
      desc: 'Fluxora UI: lib/views/connection/item.dart, lib/views/tools.dart',
      args: [],
    );
  }

  /// `Process path`
  String get uiProcessPath {
    return Intl.message(
      'Process path',
      name: 'uiProcessPath',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Application / source`
  String get uiApplicationSource {
    return Intl.message(
      'Application / source',
      name: 'uiApplicationSource',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Matched rule`
  String get uiMatchedRule {
    return Intl.message(
      'Matched rule',
      name: 'uiMatchedRule',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Groups matching current definitions`
  String get uiGroupsMatchingCurrentDefinitions {
    return Intl.message(
      'Groups matching current definitions',
      name: 'uiGroupsMatchingCurrentDefinitions',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Observed path`
  String get uiObservedPath {
    return Intl.message(
      'Observed path',
      name: 'uiObservedPath',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Connection path`
  String get uiConnectionPath {
    return Intl.message(
      'Connection path',
      name: 'uiConnectionPath',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Terminal node unknown`
  String get uiTerminalNodeUnknown {
    return Intl.message(
      'Terminal node unknown',
      name: 'uiTerminalNodeUnknown',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Observed terminal: {value0}`
  String uiObservedTerminal(Object value0) {
    return Intl.message(
      'Observed terminal: $value0',
      name: 'uiObservedTerminal',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [value0],
    );
  }

  /// `Recorded by Core for this connection; not a full physical route or public egress.`
  String get uiRecordedByCoreForThisConnectionNotA {
    return Intl.message(
      'Recorded by Core for this connection; not a full physical route or public egress.',
      name: 'uiRecordedByCoreForThisConnectionNotA',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Core routing`
  String get uiCoreRouting {
    return Intl.message(
      'Core routing',
      name: 'uiCoreRouting',
      desc: 'Fluxora UI: lib/views/dashboard/widgets/speed_test_card.dart',
      args: [],
    );
  }

  /// `Speed test`
  String get uiSpeedTest {
    return Intl.message(
      'Speed test',
      name: 'uiSpeedTest',
      desc: 'Fluxora UI: lib/views/dashboard/widgets/speed_test_card.dart',
      args: [],
    );
  }

  /// `Close; test continues`
  String get uiCloseTestContinues {
    return Intl.message(
      'Close; test continues',
      name: 'uiCloseTestContinues',
      desc: 'Fluxora UI: lib/views/dashboard/widgets/speed_test_card.dart',
      args: [],
    );
  }

  /// `Session · total`
  String get uiSessionTotal {
    return Intl.message(
      'Session · total',
      name: 'uiSessionTotal',
      desc: 'Fluxora UI: lib/views/dashboard/widgets/traffic_usage.dart',
      args: [],
    );
  }

  /// `Widget size`
  String get uiWidgetSize {
    return Intl.message(
      'Widget size',
      name: 'uiWidgetSize',
      desc: 'Fluxora UI: lib/views/dashboard/widget_layout_menu.dart',
      args: [],
    );
  }

  /// `Default size`
  String get uiDefaultSize {
    return Intl.message(
      'Default size',
      name: 'uiDefaultSize',
      desc: 'Fluxora UI: lib/views/dashboard/widget_layout_menu.dart',
      args: [],
    );
  }

  /// `Everyday`
  String get uiEveryday {
    return Intl.message(
      'Everyday',
      name: 'uiEveryday',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Proxy service`
  String get uiProxyService {
    return Intl.message(
      'Proxy service',
      name: 'uiProxyService',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Wake lock`
  String get uiWakeLock {
    return Intl.message(
      'Wake lock',
      name: 'uiWakeLock',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `DNS override`
  String get uiDNSOverride {
    return Intl.message(
      'DNS override',
      name: 'uiDNSOverride',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `NTP override`
  String get uiNTPOverride {
    return Intl.message(
      'NTP override',
      name: 'uiNTPOverride',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Service`
  String get uiService {
    return Intl.message(
      'Service',
      name: 'uiService',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Available`
  String get uiAvailable {
    return Intl.message(
      'Available',
      name: 'uiAvailable',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Default profile`
  String get uiDefaultProfile {
    return Intl.message(
      'Default profile',
      name: 'uiDefaultProfile',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `3 sources`
  String get uiSources {
    return Intl.message(
      '3 sources',
      name: 'uiSources',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Traffic`
  String get uiTraffic {
    return Intl.message(
      'Traffic',
      name: 'uiTraffic',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Current profile`
  String get uiCurrentProfile {
    return Intl.message(
      'Current profile',
      name: 'uiCurrentProfile',
      desc: 'Fluxora UI: lib/views/dashboard/widget_preview.dart',
      args: [],
    );
  }

  /// `Update the core to a version that supports DNS history.`
  String get uiUpdateTheCoreToAVersionThatSupports {
    return Intl.message(
      'Update the core to a version that supports DNS history.',
      name: 'uiUpdateTheCoreToAVersionThatSupports',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Start the service before recording.`
  String get uiStartTheServiceBeforeRecording {
    return Intl.message(
      'Start the service before recording.',
      name: 'uiStartTheServiceBeforeRecording',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Controller authentication failed. Reconnect the service and retry.`
  String get uiControllerAuthenticationFailedReconnectTheServiceAndRetry {
    return Intl.message(
      'Controller authentication failed. Reconnect the service and retry.',
      name: 'uiControllerAuthenticationFailedReconnectTheServiceAndRetry',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `The request timed out. Recording status is unavailable; retry.`
  String get uiTheRequestTimedOutRecordingStatusIsUnavailable {
    return Intl.message(
      'The request timed out. Recording status is unavailable; retry.',
      name: 'uiTheRequestTimedOutRecordingStatusIsUnavailable',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Could not read core history. Check the service and retry.`
  String get uiCouldNotReadCoreHistoryCheckTheService {
    return Intl.message(
      'Could not read core history. Check the service and retry.',
      name: 'uiCouldNotReadCoreHistoryCheckTheService',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Cache`
  String get uiCache {
    return Intl.message(
      'Cache',
      name: 'uiCache',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Resolver`
  String get uiResolver {
    return Intl.message(
      'Resolver',
      name: 'uiResolver',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Unknown source`
  String get uiUnknownSource {
    return Intl.message(
      'Unknown source',
      name: 'uiUnknownSource',
      desc: 'Fluxora UI: lib/views/dns_events.dart, lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Cancelled`
  String get uiCancelled {
    return Intl.message(
      'Cancelled',
      name: 'uiCancelled',
      desc: 'Fluxora UI: lib/views/dns_events.dart, lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `No records`
  String get uiNoRecords {
    return Intl.message(
      'No records',
      name: 'uiNoRecords',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Resolved`
  String get uiResolved {
    return Intl.message(
      'Resolved',
      name: 'uiResolved',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Name not found`
  String get uiNameNotFound {
    return Intl.message(
      'Name not found',
      name: 'uiNameNotFound',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Refused`
  String get uiRefused {
    return Intl.message(
      'Refused',
      name: 'uiRefused',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Query details`
  String get uiQueryDetails {
    return Intl.message(
      'Query details',
      name: 'uiQueryDetails',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Could not copy. Try again.`
  String get uiCouldNotCopyTryAgain {
    return Intl.message(
      'Could not copy. Try again.',
      name: 'uiCouldNotCopyTryAgain',
      desc: 'Fluxora UI: lib/views/dns_events.dart, lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `{value0} answers`
  String uiAnswers(Object value0) {
    return Intl.message(
      '$value0 answers',
      name: 'uiAnswers',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [value0],
    );
  }

  /// `Upstream DNS: not provided`
  String get uiUpstreamDNSNotProvided {
    return Intl.message(
      'Upstream DNS: not provided',
      name: 'uiUpstreamDNSNotProvided',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Initiator: not provided`
  String get uiInitiatorNotProvided {
    return Intl.message(
      'Initiator: not provided',
      name: 'uiInitiatorNotProvided',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Hit`
  String get uiHit {
    return Intl.message(
      'Hit',
      name: 'uiHit',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Miss`
  String get uiMiss {
    return Intl.message(
      'Miss',
      name: 'uiMiss',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Resolution timed out`
  String get uiResolutionTimedOut {
    return Intl.message(
      'Resolution timed out',
      name: 'uiResolutionTimedOut',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Request cancelled`
  String get uiRequestCancelled {
    return Intl.message(
      'Request cancelled',
      name: 'uiRequestCancelled',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Resolution failed`
  String get uiResolutionFailed {
    return Intl.message(
      'Resolution failed',
      name: 'uiResolutionFailed',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Records until paused or the core stops. Keeps up to 300 core DNS requests for 10 minutes in memory. Active lookups and apps’ own encrypted DNS are excluded.`
  String get uiRecordsUntilPausedOrTheCoreStopsKeeps {
    return Intl.message(
      'Records until paused or the core stops. Keeps up to 300 core DNS requests for 10 minutes in memory. Active lookups and apps’ own encrypted DNS are excluded.',
      name: 'uiRecordsUntilPausedOrTheCoreStopsKeeps',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Pause`
  String get uiPause {
    return Intl.message(
      'Pause',
      name: 'uiPause',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Start recording`
  String get uiStartRecording {
    return Intl.message(
      'Start recording',
      name: 'uiStartRecording',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Freeze view`
  String get uiFreezeView {
    return Intl.message(
      'Freeze view',
      name: 'uiFreezeView',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Resume updates`
  String get uiResumeUpdates {
    return Intl.message(
      'Resume updates',
      name: 'uiResumeUpdates',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Filter domains`
  String get uiFilterDomains {
    return Intl.message(
      'Filter domains',
      name: 'uiFilterDomains',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Cached`
  String get uiCached {
    return Intl.message(
      'Cached',
      name: 'uiCached',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Successful`
  String get uiSuccessful {
    return Intl.message(
      'Successful',
      name: 'uiSuccessful',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `All types`
  String get uiAllTypes {
    return Intl.message(
      'All types',
      name: 'uiAllTypes',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `All sources`
  String get uiAllSources {
    return Intl.message(
      'All sources',
      name: 'uiAllSources',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Time: newest first`
  String get uiTimeNewestFirst {
    return Intl.message(
      'Time: newest first',
      name: 'uiTimeNewestFirst',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Time: oldest first`
  String get uiTimeOldestFirst {
    return Intl.message(
      'Time: oldest first',
      name: 'uiTimeOldestFirst',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `No matching records.`
  String get uiNoMatchingRecords {
    return Intl.message(
      'No matching records.',
      name: 'uiNoMatchingRecords',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Waiting for DNS requests…`
  String get uiWaitingForDNSRequests {
    return Intl.message(
      'Waiting for DNS requests…',
      name: 'uiWaitingForDNSRequests',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `No records yet. Start recording, then browse normally.`
  String get uiNoRecordsYetStartRecordingThenBrowseNormally {
    return Intl.message(
      'No records yet. Start recording, then browse normally.',
      name: 'uiNoRecordsYetStartRecordingThenBrowseNormally',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Type`
  String get uiType {
    return Intl.message(
      'Type',
      name: 'uiType',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Result`
  String get uiResult {
    return Intl.message(
      'Result',
      name: 'uiResult',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `Duration`
  String get uiDuration {
    return Intl.message(
      'Duration',
      name: 'uiDuration',
      desc: 'Fluxora UI: lib/views/dns_events.dart',
      args: [],
    );
  }

  /// `DNS lookup`
  String get uiDNSLookup {
    return Intl.message(
      'DNS lookup',
      name: 'uiDNSLookup',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Enter a UDP, TCP, DoH, DoT or DoQ resolver, without credentials, query parameters or configuration fragments.`
  String get uiEnterAUDPTCPDoHDoTOrDoQ {
    return Intl.message(
      'Enter a UDP, TCP, DoH, DoT or DoQ resolver, without credentials, query parameters or configuration fragments.',
      name: 'uiEnterAUDPTCPDoHDoTOrDoQ',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Enter a valid domain name, including IDN or Punycode.`
  String get uiEnterAValidDomainNameIncludingIDNOr {
    return Intl.message(
      'Enter a valid domain name, including IDN or Punycode.',
      name: 'uiEnterAValidDomainNameIncludingIDNOr',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `This core does not support this record type.`
  String get uiThisCoreDoesNotSupportThisRecordType {
    return Intl.message(
      'This core does not support this record type.',
      name: 'uiThisCoreDoesNotSupportThisRecordType',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The core is unavailable. Look up IPv4 / IPv6 addresses with the system resolver, or start the service for core results.`
  String get uiTheCoreIsUnavailableLookUpIPv4IPv6 {
    return Intl.message(
      'The core is unavailable. Look up IPv4 / IPv6 addresses with the system resolver, or start the service for core results.',
      name: 'uiTheCoreIsUnavailableLookUpIPv4IPv6',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The system could not resolve this address. Check the network, try another address type, or start the service to compare DNS resolvers.`
  String get uiTheSystemCouldNotResolveThisAddressCheck {
    return Intl.message(
      'The system could not resolve this address. Check the network, try another address type, or start the service to compare DNS resolvers.',
      name: 'uiTheSystemCouldNotResolveThisAddressCheck',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The local controller is unavailable or its active endpoint and credentials are not ready.`
  String get uiTheLocalControllerIsUnavailableOrItsActive {
    return Intl.message(
      'The local controller is unavailable or its active endpoint and credentials are not ready.',
      name: 'uiTheLocalControllerIsUnavailableOrItsActive',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `DNS is disabled in the current core configuration.`
  String get uiDNSIsDisabledInTheCurrentCoreConfiguration {
    return Intl.message(
      'DNS is disabled in the current core configuration.',
      name: 'uiDNSIsDisabledInTheCurrentCoreConfiguration',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Controller authentication failed (401). Check the active controller secret.`
  String get uiControllerAuthenticationFailedCheckTheActiveControllerSecret {
    return Intl.message(
      'Controller authentication failed (401). Check the active controller secret.',
      name: 'uiControllerAuthenticationFailedCheckTheActiveControllerSecret',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Controller access was denied (403).`
  String get uiControllerAccessWasDenied {
    return Intl.message(
      'Controller access was denied (403).',
      name: 'uiControllerAccessWasDenied',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The lookup timed out. Retry or check the current DNS configuration.`
  String get uiTheLookupTimedOutRetryOrCheckThe {
    return Intl.message(
      'The lookup timed out. Retry or check the current DNS configuration.',
      name: 'uiTheLookupTimedOutRetryOrCheckThe',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Lookup cancelled.`
  String get uiLookupCancelled {
    return Intl.message(
      'Lookup cancelled.',
      name: 'uiLookupCancelled',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `This core does not provide the DNS query API.`
  String get uiThisCoreDoesNotProvideTheDNSQuery {
    return Intl.message(
      'This core does not provide the DNS query API.',
      name: 'uiThisCoreDoesNotProvideTheDNSQuery',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Could not reach the controller. Check that the core is still running.`
  String get uiCouldNotReachTheControllerCheckThatThe {
    return Intl.message(
      'Could not reach the controller. Check that the core is still running.',
      name: 'uiCouldNotReachTheControllerCheckThatThe',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The controller returned an invalid DNS response.`
  String get uiTheControllerReturnedAnInvalidDNSResponse {
    return Intl.message(
      'The controller returned an invalid DNS response.',
      name: 'uiTheControllerReturnedAnInvalidDNSResponse',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The core could not complete the lookup. Check the DNS configuration and retry.`
  String get uiTheCoreCouldNotCompleteTheLookupCheck {
    return Intl.message(
      'The core could not complete the lookup. Check the DNS configuration and retry.',
      name: 'uiTheCoreCouldNotCompleteTheLookupCheck',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Uses the core DNS cache and policies. See History for Fake-IP replies.`
  String get uiUsesTheCoreDNSCacheAndPoliciesSee {
    return Intl.message(
      'Uses the core DNS cache and policies. See History for Fake-IP replies.',
      name: 'uiUsesTheCoreDNSCacheAndPoliciesSee',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `IPv4 / IPv6 use system resolution without starting the service. Other types require the core. System DNS, hosts or VPN may affect results.`
  String get uiIPv4IPv6UseSystemResolutionWithoutStartingThe {
    return Intl.message(
      'IPv4 / IPv6 use system resolution without starting the service. Other types require the core. System DNS, hosts or VPN may affect results.',
      name: 'uiIPv4IPv6UseSystemResolutionWithoutStartingThe',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Uses this resolver for one lookup without changing the profile. Requires the core service.`
  String get uiUsesThisResolverForOneLookupWithoutChanging {
    return Intl.message(
      'Uses this resolver for one lookup without changing the profile. Requires the core service.',
      name: 'uiUsesThisResolverForOneLookupWithoutChanging',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `DNS responded with no records of this type. Try IPv4, IPv6 or another record type.`
  String get uiDNSRespondedWithNoRecordsOfThisType {
    return Intl.message(
      'DNS responded with no records of this type. Try IPv4, IPv6 or another record type.',
      name: 'uiDNSRespondedWithNoRecordsOfThisType',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `{value0} records found`
  String uiRecordsFound(Object value0) {
    return Intl.message(
      '$value0 records found',
      name: 'uiRecordsFound',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [value0],
    );
  }

  /// `The DNS server failed to resolve the name (SERVFAIL). Compare with another resolver.`
  String get uiTheDNSServerFailedToResolveTheName {
    return Intl.message(
      'The DNS server failed to resolve the name (SERVFAIL). Compare with another resolver.',
      name: 'uiTheDNSServerFailedToResolveTheName',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `NXDOMAIN · The domain does not exist.`
  String get uiNXDOMAINTheDomainDoesNotExist {
    return Intl.message(
      'NXDOMAIN · The domain does not exist.',
      name: 'uiNXDOMAINTheDomainDoesNotExist',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `REFUSED · The DNS server refused the query.`
  String get uiREFUSEDTheDNSServerRefusedTheQuery {
    return Intl.message(
      'REFUSED · The DNS server refused the query.',
      name: 'uiREFUSEDTheDNSServerRefusedTheQuery',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `IPv4 address`
  String get uiIPv4Address {
    return Intl.message(
      'IPv4 address',
      name: 'uiIPv4Address',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `IPv6 address`
  String get uiIPv6Address {
    return Intl.message(
      'IPv6 address',
      name: 'uiIPv6Address',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Alias target`
  String get uiAliasTarget {
    return Intl.message(
      'Alias target',
      name: 'uiAliasTarget',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Mail server`
  String get uiMailServer {
    return Intl.message(
      'Mail server',
      name: 'uiMailServer',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Text record`
  String get uiTextRecord {
    return Intl.message(
      'Text record',
      name: 'uiTextRecord',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `HTTPS service`
  String get uiHTTPSService {
    return Intl.message(
      'HTTPS service',
      name: 'uiHTTPSService',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Service location`
  String get uiServiceLocation {
    return Intl.message(
      'Service location',
      name: 'uiServiceLocation',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Zone information`
  String get uiZoneInformation {
    return Intl.message(
      'Zone information',
      name: 'uiZoneInformation',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `EDNS options`
  String get uiEDNSOptions {
    return Intl.message(
      'EDNS options',
      name: 'uiEDNSOptions',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Cache lifetime unavailable`
  String get uiCacheLifetimeUnavailable {
    return Intl.message(
      'Cache lifetime unavailable',
      name: 'uiCacheLifetimeUnavailable',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Not cached`
  String get uiNotCached {
    return Intl.message(
      'Not cached',
      name: 'uiNotCached',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `h`
  String get uiH {
    return Intl.message(
      'h',
      name: 'uiH',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Cache {value0}`
  String uiCache2(Object value0) {
    return Intl.message(
      'Cache $value0',
      name: 'uiCache2',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [value0],
    );
  }

  /// `DNS server`
  String get uiDNSServer {
    return Intl.message(
      'DNS server',
      name: 'uiDNSServer',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Record type`
  String get uiRecordType {
    return Intl.message(
      'Record type',
      name: 'uiRecordType',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Query`
  String get uiQuery {
    return Intl.message(
      'Query',
      name: 'uiQuery',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Looking up…`
  String get uiLookingUp {
    return Intl.message(
      'Looking up…',
      name: 'uiLookingUp',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `IP information`
  String get uiIPInformation {
    return Intl.message(
      'IP information',
      name: 'uiIPInformation',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Protocol details`
  String get uiProtocolDetails {
    return Intl.message(
      'Protocol details',
      name: 'uiProtocolDetails',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Response code, authority and EDNS options`
  String get uiResponseCodeAuthorityAndEDNSOptions {
    return Intl.message(
      'Response code, authority and EDNS options',
      name: 'uiResponseCodeAuthorityAndEDNSOptions',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Not available from OS`
  String get uiNotAvailableFromOS {
    return Intl.message(
      'Not available from OS',
      name: 'uiNotAvailableFromOS',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `{value0} padding bytes`
  String uiPaddingBytes(Object value0) {
    return Intl.message(
      '$value0 padding bytes',
      name: 'uiPaddingBytes',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [value0],
    );
  }

  /// `Preview shortened. Copy the full results to inspect.`
  String get uiPreviewShortenedCopyTheFullResultsToInspect {
    return Intl.message(
      'Preview shortened. Copy the full results to inspect.',
      name: 'uiPreviewShortenedCopyTheFullResultsToInspect',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Lookup`
  String get uiLookup {
    return Intl.message(
      'Lookup',
      name: 'uiLookup',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `History`
  String get uiHistory {
    return Intl.message(
      'History',
      name: 'uiHistory',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Use system address lookup`
  String get uiUseSystemAddressLookup {
    return Intl.message(
      'Use system address lookup',
      name: 'uiUseSystemAddressLookup',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `No records of this type`
  String get uiNoRecordsOfThisType {
    return Intl.message(
      'No records of this type',
      name: 'uiNoRecordsOfThisType',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Lookup complete`
  String get uiLookupComplete {
    return Intl.message(
      'Lookup complete',
      name: 'uiLookupComplete',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `DNS response error`
  String get uiDNSResponseError {
    return Intl.message(
      'DNS response error',
      name: 'uiDNSResponseError',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `The response has the TC flag; answers may be incomplete.`
  String get uiTheResponseHasTheTCFlagAnswersMay {
    return Intl.message(
      'The response has the TC flag; answers may be incomplete.',
      name: 'uiTheResponseHasTheTCFlagAnswersMay',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Copy all results`
  String get uiCopyAllResults {
    return Intl.message(
      'Copy all results',
      name: 'uiCopyAllResults',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `Resolved records`
  String get uiResolvedRecords {
    return Intl.message(
      'Resolved records',
      name: 'uiResolvedRecords',
      desc: 'Fluxora UI: lib/views/dns_queries.dart',
      args: [],
    );
  }

  /// `AI search`
  String get uiAISearch {
    return Intl.message(
      'AI search',
      name: 'uiAISearch',
      desc: 'Fluxora UI: lib/views/logs.dart',
      args: [],
    );
  }

  /// `Query sent to Google`
  String get uiQuerySentToGoogle {
    return Intl.message(
      'Query sent to Google',
      name: 'uiQuerySentToGoogle',
      desc: 'Fluxora UI: lib/views/logs.dart',
      args: [],
    );
  }

  /// `Omit secrets and subscription URLs`
  String get uiOmitSecretsAndSubscriptionURLs {
    return Intl.message(
      'Omit secrets and subscription URLs',
      name: 'uiOmitSecretsAndSubscriptionURLs',
      desc: 'Fluxora UI: lib/views/logs.dart',
      args: [],
    );
  }

  /// `Show subscription in notification`
  String get uiShowSubscriptionInNotification {
    return Intl.message(
      'Show subscription in notification',
      name: 'uiShowSubscriptionInNotification',
      desc: 'Fluxora UI: lib/views/other_setting.dart',
      args: [],
    );
  }

  /// `Show selected node in notification`
  String get uiShowSelectedNodeInNotification {
    return Intl.message(
      'Show selected node in notification',
      name: 'uiShowSelectedNodeInNotification',
      desc: 'Fluxora UI: lib/views/other_setting.dart',
      args: [],
    );
  }

  /// `Config review`
  String get uiConfigReview {
    return Intl.message(
      'Config review',
      name: 'uiConfigReview',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Reviewing configuration`
  String get uiReviewingConfiguration {
    return Intl.message(
      'Reviewing configuration',
      name: 'uiReviewingConfiguration',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Cannot read saved configuration`
  String get uiCannotReadSavedConfiguration {
    return Intl.message(
      'Cannot read saved configuration',
      name: 'uiCannotReadSavedConfiguration',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Check that the file exists, is readable and is no larger than 16 MiB.`
  String get uiCheckThatTheFileExistsIsReadableAnd {
    return Intl.message(
      'Check that the file exists, is readable and is no larger than 16 MiB.',
      name: 'uiCheckThatTheFileExistsIsReadableAnd',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Nodes and providers`
  String get uiNodesAndProviders {
    return Intl.message(
      'Nodes and providers',
      name: 'uiNodesAndProviders',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Other settings`
  String get uiOtherSettings {
    return Intl.message(
      'Other settings',
      name: 'uiOtherSettings',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Reordered`
  String get uiReordered {
    return Intl.message(
      'Reordered',
      name: 'uiReordered',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Formatting only`
  String get uiFormattingOnly {
    return Intl.message(
      'Formatting only',
      name: 'uiFormattingOnly',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Preview only · not applied`
  String get uiPreviewOnlyNotApplied {
    return Intl.message(
      'Preview only · not applied',
      name: 'uiPreviewOnlyNotApplied',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Saved raw configuration → editor draft. Overrides and runtime validation have not run.`
  String get uiSavedRawConfigurationEditorDraftOverridesAndRuntime {
    return Intl.message(
      'Saved raw configuration → editor draft. Overrides and runtime validation have not run.',
      name: 'uiSavedRawConfigurationEditorDraftOverridesAndRuntime',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Saved raw configuration → local override candidate. Includes node, rule and enabled DNS overrides; scripts, aggregation and platform patches have not run.`
  String get uiSavedRawConfigurationLocalOverrideCandidateIncludesNode {
    return Intl.message(
      'Saved raw configuration → local override candidate. Includes node, rule and enabled DNS overrides; scripts, aggregation and platform patches have not run.',
      name: 'uiSavedRawConfigurationLocalOverrideCandidateIncludesNode',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `The source is the aggregate base subscription; the complete aggregate output is unknown.`
  String get uiTheSourceIsTheAggregateBaseSubscriptionThe {
    return Intl.message(
      'The source is the aggregate base subscription; the complete aggregate output is unknown.',
      name: 'uiTheSourceIsTheAggregateBaseSubscriptionThe',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Saved raw`
  String get uiSavedRaw {
    return Intl.message(
      'Saved raw',
      name: 'uiSavedRaw',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Editor draft`
  String get uiEditorDraft {
    return Intl.message(
      'Editor draft',
      name: 'uiEditorDraft',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Override candidate (partial)`
  String get uiOverrideCandidatePartial {
    return Intl.message(
      'Override candidate (partial)',
      name: 'uiOverrideCandidatePartial',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Changes`
  String get uiChanges2 {
    return Intl.message(
      'Changes',
      name: 'uiChanges2',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Category`
  String get uiCategory {
    return Intl.message(
      'Category',
      name: 'uiCategory',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `A config could not be parsed; a reliable diff is unavailable.`
  String get uiAConfigCouldNotBeParsedAReliable {
    return Intl.message(
      'A config could not be parsed; a reliable diff is unavailable.',
      name: 'uiAConfigCouldNotBeParsedAReliable',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Only formatting, comments or mapping key order changed; parsed content is identical.`
  String get uiOnlyFormattingCommentsOrMappingKeyOrderChanged {
    return Intl.message(
      'Only formatting, comments or mapping key order changed; parsed content is identical.',
      name: 'uiOnlyFormattingCommentsOrMappingKeyOrderChanged',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Show more ({value0})`
  String uiShowMore2(Object value0) {
    return Intl.message(
      'Show more ($value0)',
      name: 'uiShowMore2',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [value0],
    );
  }

  /// `The display limit was reached; checks still covered the full configuration.`
  String get uiTheDisplayLimitWasReachedChecksStillCovered {
    return Intl.message(
      'The display limit was reached; checks still covered the full configuration.',
      name: 'uiTheDisplayLimitWasReachedChecksStillCovered',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Error`
  String get uiError {
    return Intl.message(
      'Error',
      name: 'uiError',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Warning`
  String get uiWarning {
    return Intl.message(
      'Warning',
      name: 'uiWarning',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Errors found`
  String get uiErrorsFound {
    return Intl.message(
      'Errors found',
      name: 'uiErrorsFound',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `No confirmed errors`
  String get uiNoConfirmedErrors {
    return Intl.message(
      'No confirmed errors',
      name: 'uiNoConfirmedErrors',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `items`
  String get uiItems {
    return Intl.message(
      'items',
      name: 'uiItems',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `line`
  String get uiLine {
    return Intl.message(
      'line',
      name: 'uiLine',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// ` · Secret changed (hidden)`
  String get uiSecretChangedHidden {
    return Intl.message(
      ' · Secret changed (hidden)',
      name: 'uiSecretChangedHidden',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// ` · Order may affect behavior`
  String get uiOrderMayAffectBehavior {
    return Intl.message(
      ' · Order may affect behavior',
      name: 'uiOrderMayAffectBehavior',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Candidate`
  String get uiCandidate {
    return Intl.message(
      'Candidate',
      name: 'uiCandidate',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `Could not load rules · Retry`
  String get uiCouldNotLoadRulesRetry {
    return Intl.message(
      'Could not load rules · Retry',
      name: 'uiCouldNotLoadRulesRetry',
      desc: 'Fluxora UI: lib/views/profiles/override_profile.dart',
      args: [],
    );
  }

  /// `Configuration queued`
  String get uiConfigurationQueued {
    return Intl.message(
      'Configuration queued',
      name: 'uiConfigurationQueued',
      desc: 'Fluxora UI: lib/views/profiles/profiles.dart',
      args: [],
    );
  }

  /// `Updating`
  String get uiUpdating {
    return Intl.message(
      'Updating',
      name: 'uiUpdating',
      desc: 'Fluxora UI: lib/views/profiles/profiles.dart',
      args: [],
    );
  }

  /// `Snell v6 mode`
  String get uiSnellV6Mode {
    return Intl.message(
      'Snell v6 mode',
      name: 'uiSnellV6Mode',
      desc: 'Fluxora UI: lib/views/profiles/profile_nodes_view.dart',
      args: [],
    );
  }

  /// `Reuse connections`
  String get uiReuseConnections {
    return Intl.message(
      'Reuse connections',
      name: 'uiReuseConnections',
      desc: 'Fluxora UI: lib/views/profiles/profile_nodes_view.dart',
      args: [],
    );
  }

  /// `Snell v6 PSK must be 12–255 bytes`
  String get uiSnellV6PSKMustBeBytes {
    return Intl.message(
      'Snell v6 PSK must be 12–255 bytes',
      name: 'uiSnellV6PSKMustBeBytes',
      desc: 'Fluxora UI: lib/views/profiles/profile_nodes_view.dart',
      args: [],
    );
  }

  /// `Enter a valid port or port range`
  String get uiEnterAValidPortOrPortRange {
    return Intl.message(
      'Enter a valid port or port range',
      name: 'uiEnterAValidPortOrPortRange',
      desc: 'Fluxora UI: lib/views/profiles/profile_nodes_view.dart',
      args: [],
    );
  }

  /// `Unable to load options`
  String get uiUnableToLoadOptions {
    return Intl.message(
      'Unable to load options',
      name: 'uiUnableToLoadOptions',
      desc: 'Fluxora UI: lib/views/profiles/scripts.dart',
      args: [],
    );
  }

  /// `Loading configuration options`
  String get uiLoadingConfigurationOptions {
    return Intl.message(
      'Loading configuration options',
      name: 'uiLoadingConfigurationOptions',
      desc: 'Fluxora UI: lib/views/profiles/scripts.dart',
      args: [],
    );
  }

  /// `Other rules`
  String get uiOtherRules {
    return Intl.message(
      'Other rules',
      name: 'uiOtherRules',
      desc: 'Fluxora UI: lib/views/profiles/scripts.dart',
      args: [],
    );
  }

  /// `Locked · tap again to resume automatic selection`
  String get uiLockedTapAgainToResumeAutomaticSelection {
    return Intl.message(
      'Locked · tap again to resume automatic selection',
      name: 'uiLockedTapAgainToResumeAutomaticSelection',
      desc: 'Fluxora UI: lib/views/proxies/card.dart',
      args: [],
    );
  }

  /// `Automatically selected`
  String get uiAutomaticallySelected {
    return Intl.message(
      'Automatically selected',
      name: 'uiAutomaticallySelected',
      desc: 'Fluxora UI: lib/views/proxies/card.dart',
      args: [],
    );
  }

  /// `Selected · confirmed by Core`
  String get uiSelectedConfirmedByCore {
    return Intl.message(
      'Selected · confirmed by Core',
      name: 'uiSelectedConfirmedByCore',
      desc: 'Fluxora UI: lib/views/proxies/card.dart',
      args: [],
    );
  }

  /// `Selected · not confirmed by a running Core`
  String get uiSelectedNotConfirmedByARunningCore {
    return Intl.message(
      'Selected · not confirmed by a running Core',
      name: 'uiSelectedNotConfirmedByARunningCore',
      desc: 'Fluxora UI: lib/views/proxies/card.dart',
      args: [],
    );
  }

  /// `Locked · resume automatic selection`
  String get uiLockedResumeAutomaticSelection {
    return Intl.message(
      'Locked · resume automatic selection',
      name: 'uiLockedResumeAutomaticSelection',
      desc: 'Fluxora UI: lib/views/proxies/card.dart',
      args: [],
    );
  }

  /// `Automatic · lock current node`
  String get uiAutomaticLockCurrentNode {
    return Intl.message(
      'Automatic · lock current node',
      name: 'uiAutomaticLockCurrentNode',
      desc: 'Fluxora UI: lib/views/proxies/card.dart',
      args: [],
    );
  }

  /// `Icon library`
  String get uiIconLibrary {
    return Intl.message(
      'Icon library',
      name: 'uiIconLibrary',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart, lib/views/proxies/proxies.dart',
      args: [],
    );
  }

  /// `Icon sets could not be read`
  String get uiIconSetsCouldNotBeRead {
    return Intl.message(
      'Icon sets could not be read',
      name: 'uiIconSetsCouldNotBeRead',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Icon sets could not be read; saved data was left untouched: {value0}`
  String uiIconSetsCouldNotBeReadSavedData(Object value0) {
    return Intl.message(
      'Icon sets could not be read; saved data was left untouched: $value0',
      name: 'uiIconSetsCouldNotBeReadSavedData',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [value0],
    );
  }

  /// `Could not load Qure icon set`
  String get uiCouldNotLoadQureIconSet {
    return Intl.message(
      'Could not load Qure icon set',
      name: 'uiCouldNotLoadQureIconSet',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Import icon set from URL`
  String get uiImportIconSetFromURL {
    return Intl.message(
      'Import icon set from URL',
      name: 'uiImportIconSetFromURL',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Icon set URL`
  String get uiIconSetURL {
    return Intl.message(
      'Icon set URL',
      name: 'uiIconSetURL',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Enter a valid HTTP(S) URL`
  String get uiEnterAValidHTTPSURL {
    return Intl.message(
      'Enter a valid HTTP(S) URL',
      name: 'uiEnterAValidHTTPSURL',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `A set with this name already exists`
  String get uiASetWithThisNameAlreadyExists {
    return Intl.message(
      'A set with this name already exists',
      name: 'uiASetWithThisNameAlreadyExists',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Could not remove set`
  String get uiCouldNotRemoveSet {
    return Intl.message(
      'Could not remove set',
      name: 'uiCouldNotRemoveSet',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Match icon by name`
  String get uiMatchIconByName {
    return Intl.message(
      'Match icon by name',
      name: 'uiMatchIconByName',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Regular expression`
  String get uiRegularExpression {
    return Intl.message(
      'Regular expression',
      name: 'uiRegularExpression',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Required`
  String get uiRequired {
    return Intl.message(
      'Required',
      name: 'uiRequired',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Invalid regular expression`
  String get uiInvalidRegularExpression {
    return Intl.message(
      'Invalid regular expression',
      name: 'uiInvalidRegularExpression',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Remove current set`
  String get uiRemoveCurrentSet {
    return Intl.message(
      'Remove current set',
      name: 'uiRemoveCurrentSet',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Search icons`
  String get uiSearchIcons {
    return Intl.message(
      'Search icons',
      name: 'uiSearchIcons',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Clear search`
  String get uiClearSearch {
    return Intl.message(
      'Clear search',
      name: 'uiClearSearch',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Import file`
  String get uiImportFile {
    return Intl.message(
      'Import file',
      name: 'uiImportFile',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Import URL`
  String get uiImportURL {
    return Intl.message(
      'Import URL',
      name: 'uiImportURL',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Unofficial Qure Style SVG set by aaANDkk. Reference/redrawn icons are for learning, not commercial use; third-party assets retain their own licenses.`
  String get uiUnofficialQureStyleSVGSetByAaANDkkReference {
    return Intl.message(
      'Unofficial Qure Style SVG set by aaANDkk. Reference/redrawn icons are for learning, not commercial use; third-party assets retain their own licenses.',
      name: 'uiUnofficialQureStyleSVGSetByAaANDkkReference',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `No icons found`
  String get uiNoIconsFound {
    return Intl.message(
      'No icons found',
      name: 'uiNoIconsFound',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Use automatic match`
  String get uiUseAutomaticMatch {
    return Intl.message(
      'Use automatic match',
      name: 'uiUseAutomaticMatch',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Source and license`
  String get uiSourceAndLicense {
    return Intl.message(
      'Source and license',
      name: 'uiSourceAndLicense',
      desc: 'Fluxora UI: lib/views/proxies/icon_library.dart',
      args: [],
    );
  }

  /// `Change group icon`
  String get uiChangeGroupIcon {
    return Intl.message(
      'Change group icon',
      name: 'uiChangeGroupIcon',
      desc: 'Fluxora UI: lib/views/proxies/list.dart',
      args: [],
    );
  }

  /// `Locate current node`
  String get uiLocateCurrentNode {
    return Intl.message(
      'Locate current node',
      name: 'uiLocateCurrentNode',
      desc: 'Fluxora UI: lib/views/proxies/notification_switch_card.dart',
      args: [],
    );
  }

  /// `The current node is not in the filtered results.`
  String get uiCurrentNodeNotInFilter {
    return Intl.message(
      'The current node is not in the filtered results.',
      name: 'uiCurrentNodeNotInFilter',
      desc: 'Fluxora UI: current node locate action',
      args: [],
    );
  }

  /// `The current node is no longer available. Select another node.`
  String get uiCurrentNodeUnavailable {
    return Intl.message(
      'The current node is no longer available. Select another node.',
      name: 'uiCurrentNodeUnavailable',
      desc: 'Fluxora UI: current node locate action',
      args: [],
    );
  }

  /// `Select this profile to test latency`
  String get uiSelectThisProfileToTestLatency {
    return Intl.message(
      'Select this profile to test latency',
      name: 'uiSelectThisProfileToTestLatency',
      desc: 'Fluxora UI: lib/views/proxies/notification_switch_card.dart',
      args: [],
    );
  }

  /// `Manual lock · resume automatic`
  String get uiManualLockResumeAutomatic {
    return Intl.message(
      'Manual lock · resume automatic',
      name: 'uiManualLockResumeAutomatic',
      desc: 'Fluxora UI: lib/views/proxies/notification_switch_card.dart',
      args: [],
    );
  }

  /// `Use group {value0}`
  String uiUseGroup(Object value0) {
    return Intl.message(
      'Use group $value0',
      name: 'uiUseGroup',
      desc: 'Fluxora UI: lib/views/proxies/notification_switch_card.dart',
      args: [value0],
    );
  }

  /// `Display & filters`
  String get uiDisplayFilters {
    return Intl.message(
      'Display & filters',
      name: 'uiDisplayFilters',
      desc: 'Fluxora UI: lib/views/proxies/proxies.dart',
      args: [],
    );
  }

  /// `Routing tools`
  String get uiRoutingTools {
    return Intl.message(
      'Routing tools',
      name: 'uiRoutingTools',
      desc: 'Fluxora UI: lib/views/proxies/proxies.dart',
      args: [],
    );
  }

  /// `Applying configuration`
  String get uiApplyingConfiguration {
    return Intl.message(
      'Applying configuration',
      name: 'uiApplyingConfiguration',
      desc: 'Fluxora UI: lib/views/proxies/proxies.dart',
      args: [],
    );
  }

  /// `Some subscription sources have no nodes yet`
  String get uiSomeSubscriptionSourcesHaveNoNodesYet {
    return Intl.message(
      'Some subscription sources have no nodes yet',
      name: 'uiSomeSubscriptionSourcesHaveNoNodesYet',
      desc: 'Fluxora UI: lib/views/proxies/proxies.dart',
      args: [],
    );
  }

  /// `Built-in icon sets`
  String get uiBuiltInIconSets {
    return Intl.message(
      'Built-in icon sets',
      name: 'uiBuiltInIconSets',
      desc: 'Fluxora UI: lib/views/proxies/setting.dart',
      args: [],
    );
  }

  /// `Service icons`
  String get uiServiceIcons {
    return Intl.message(
      'Service icons',
      name: 'uiServiceIcons',
      desc: 'Fluxora UI: lib/views/proxies/setting.dart',
      args: [],
    );
  }

  /// `Clear custom icons`
  String get uiClearCustomIcons {
    return Intl.message(
      'Clear custom icons',
      name: 'uiClearCustomIcons',
      desc: 'Fluxora UI: lib/views/proxies/setting.dart',
      args: [],
    );
  }

  /// `Card preview`
  String get uiCardPreview {
    return Intl.message(
      'Card preview',
      name: 'uiCardPreview',
      desc: 'Fluxora UI: lib/views/proxies/setting.dart',
      args: [],
    );
  }

  /// `Node · 0{value0}`
  String uiNode(Object value0) {
    return Intl.message(
      'Node · 0$value0',
      name: 'uiNode',
      desc: 'Fluxora UI: lib/views/proxies/setting.dart',
      args: [value0],
    );
  }

  /// `Direct WARP`
  String get uiDirectWARP {
    return Intl.message(
      'Direct WARP',
      name: 'uiDirectWARP',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `Connect over this network without a proxy hop`
  String get uiConnectOverThisNetworkWithoutAProxyHop {
    return Intl.message(
      'Connect over this network without a proxy hop',
      name: 'uiConnectOverThisNetworkWithoutAProxyHop',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `Unable to start the probe. Check that the service is running and the network is available.`
  String get uiUnableToStartTheProbeCheckThatThe {
    return Intl.message(
      'Unable to start the probe. Check that the service is running and the network is available.',
      name: 'uiUnableToStartTheProbeCheckThatThe',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `Scan for up to 90 seconds. Cancel anytime. Only verified WARP exits are shown.`
  String get uiScanForUpToSecondsCancelAnytimeOnly {
    return Intl.message(
      'Scan for up to 90 seconds. Cancel anytime. Only verified WARP exits are shown.',
      name: 'uiScanForUpToSecondsCancelAnytimeOnly',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `Display & material`
  String get uiDisplayMaterial {
    return Intl.message(
      'Display & material',
      name: 'uiDisplayMaterial',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Auto-hide navigation bar`
  String get uiAutoHideNavigationBar {
    return Intl.message(
      'Auto-hide navigation bar',
      name: 'uiAutoHideNavigationBar',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Swipe up to hide, down to show`
  String get uiSwipeUpToHideDownToShow {
    return Intl.message(
      'Swipe up to hide, down to show',
      name: 'uiSwipeUpToHideDownToShow',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Colour studio`
  String get uiColourStudio {
    return Intl.message(
      'Colour studio',
      name: 'uiColourStudio',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Page background`
  String get uiPageBackground {
    return Intl.message(
      'Page background',
      name: 'uiPageBackground',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Brand identity`
  String get uiBrandIdentity {
    return Intl.message(
      'Brand identity',
      name: 'uiBrandIdentity',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Reading`
  String get uiReading {
    return Intl.message(
      'Reading',
      name: 'uiReading',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Lens strength`
  String get uiLensStrength {
    return Intl.message(
      'Lens strength',
      name: 'uiLensStrength',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Frost strength`
  String get uiFrostStrength {
    return Intl.message(
      'Frost strength',
      name: 'uiFrostStrength',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Background lensing and edge depth`
  String get uiBackgroundLensingAndEdgeDepth {
    return Intl.message(
      'Background lensing and edge depth',
      name: 'uiBackgroundLensingAndEdgeDepth',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Blur, tint and highlights`
  String get uiBlurTintAndHighlights {
    return Intl.message(
      'Blur, tint and highlights',
      name: 'uiBlurTintAndHighlights',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Compatible lens on this device`
  String get uiCompatibleLensOnThisDevice {
    return Intl.message(
      'Compatible lens on this device',
      name: 'uiCompatibleLensOnThisDevice',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Clarity`
  String get uiClarity {
    return Intl.message(
      'Clarity',
      name: 'uiClarity',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Motion`
  String get uiMotion {
    return Intl.message(
      'Motion',
      name: 'uiMotion',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Fluid`
  String get uiFluid {
    return Intl.message(
      'Fluid',
      name: 'uiFluid',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Depth`
  String get uiDepth {
    return Intl.message(
      'Depth',
      name: 'uiDepth',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Motion intensity`
  String get uiMotionIntensity {
    return Intl.message(
      'Motion intensity',
      name: 'uiMotionIntensity',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Launch animation`
  String get uiLaunchAnimation {
    return Intl.message(
      'Launch animation',
      name: 'uiLaunchAnimation',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Preview launch`
  String get uiPreviewLaunch {
    return Intl.message(
      'Preview launch',
      name: 'uiPreviewLaunch',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Drag to preview`
  String get uiDragToPreview {
    return Intl.message(
      'Drag to preview',
      name: 'uiDragToPreview',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Appearance preview`
  String get uiAppearancePreview {
    return Intl.message(
      'Appearance preview',
      name: 'uiAppearancePreview',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Classic`
  String get uiClassic {
    return Intl.message(
      'Classic',
      name: 'uiClassic',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Frosted glass`
  String get uiFrostedGlass {
    return Intl.message(
      'Frosted glass',
      name: 'uiFrostedGlass',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Liquid glass`
  String get uiLiquidGlass {
    return Intl.message(
      'Liquid glass',
      name: 'uiLiquidGlass',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Reduced effects`
  String get uiReducedEffects {
    return Intl.message(
      'Reduced effects',
      name: 'uiReducedEffects',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Interface material`
  String get uiInterfaceMaterial {
    return Intl.message(
      'Interface material',
      name: 'uiInterfaceMaterial',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Saved colours`
  String get uiSavedColours {
    return Intl.message(
      'Saved colours',
      name: 'uiSavedColours',
      desc: 'Fluxora UI: lib/views/theme.dart',
      args: [],
    );
  }

  /// `Appearance & controls`
  String get uiAppearanceControls {
    return Intl.message(
      'Appearance & controls',
      name: 'uiAppearanceControls',
      desc: 'Fluxora UI: lib/views/tools.dart',
      args: [],
    );
  }

  /// `Connection & routing`
  String get uiConnectionRouting {
    return Intl.message(
      'Connection & routing',
      name: 'uiConnectionRouting',
      desc: 'Fluxora UI: lib/views/tools.dart',
      args: [],
    );
  }

  /// `Application & data`
  String get uiApplicationData {
    return Intl.message(
      'Application & data',
      name: 'uiApplicationData',
      desc: 'Fluxora UI: lib/views/tools.dart',
      args: [],
    );
  }

  /// `Tools & resources`
  String get uiToolsResources {
    return Intl.message(
      'Tools & resources',
      name: 'uiToolsResources',
      desc: 'Fluxora UI: lib/views/tools.dart',
      args: [],
    );
  }

  /// `Support & about`
  String get uiSupportAbout {
    return Intl.message(
      'Support & about',
      name: 'uiSupportAbout',
      desc: 'Fluxora UI: lib/views/tools.dart',
      args: [],
    );
  }

  /// ` · Partial`
  String get uiPartial {
    return Intl.message(
      ' · Partial',
      name: 'uiPartial',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_chart.dart',
      args: [],
    );
  }

  /// `Traffic trend. Use left and right arrows to select.`
  String get uiTrafficTrendUseLeftAndRightArrowsTo {
    return Intl.message(
      'Traffic trend. Use left and right arrows to select.',
      name: 'uiTrafficTrendUseLeftAndRightArrowsTo',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_chart.dart',
      args: [],
    );
  }

  /// `Total`
  String get uiTotal {
    return Intl.message(
      'Total',
      name: 'uiTotal',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_composition.dart, lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Download share`
  String get uiDownloadShare {
    return Intl.message(
      'Download share',
      name: 'uiDownloadShare',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_composition.dart',
      args: [],
    );
  }

  /// `Lifetime traffic`
  String get uiLifetimeTraffic {
    return Intl.message(
      'Lifetime traffic',
      name: 'uiLifetimeTraffic',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_composition.dart',
      args: [],
    );
  }

  /// `Fluxora proxy usage on this device reached {value0}% of your reminder quota.`
  String uiFluxoraProxyUsageOnThisDeviceReachedOf(Object value0) {
    return Intl.message(
      'Fluxora proxy usage on this device reached $value0% of your reminder quota.',
      name: 'uiFluxoraProxyUsageOnThisDeviceReachedOf',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [value0],
    );
  }

  /// `Reset local reminder`
  String get uiResetLocalReminder {
    return Intl.message(
      'Reset local reminder',
      name: 'uiResetLocalReminder',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Clears reminder settings and delivery markers, and turns reminders off. Traffic history is kept.`
  String get uiClearsReminderSettingsAndDeliveryMarkersAndTurns {
    return Intl.message(
      'Clears reminder settings and delivery markers, and turns reminders off. Traffic history is kept.',
      name: 'uiClearsReminderSettingsAndDeliveryMarkersAndTurns',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Session`
  String get uiSession {
    return Intl.message(
      'Session',
      name: 'uiSession',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Live`
  String get uiLive {
    return Intl.message(
      'Live',
      name: 'uiLive',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Day`
  String get uiDay {
    return Intl.message(
      'Day',
      name: 'uiDay',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Week`
  String get uiWeek {
    return Intl.message(
      'Week',
      name: 'uiWeek',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Month`
  String get uiMonth {
    return Intl.message(
      'Month',
      name: 'uiMonth',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `No records yet`
  String get uiNoRecordsYet {
    return Intl.message(
      'No records yet',
      name: 'uiNoRecordsYet',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Since`
  String get uiSince {
    return Intl.message(
      'Since',
      name: 'uiSince',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Traffic settings`
  String get uiTrafficSettings {
    return Intl.message(
      'Traffic settings',
      name: 'uiTrafficSettings',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `App usage`
  String get uiAppUsage {
    return Intl.message(
      'App usage',
      name: 'uiAppUsage',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Application network activity`
  String get uiApplicationNetworkActivity {
    return Intl.message(
      'Application network activity',
      name: 'uiApplicationNetworkActivity',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `No matching observed connections`
  String get uiNoMatchingObservedConnections {
    return Intl.message(
      'No matching observed connections',
      name: 'uiNoMatchingObservedConnections',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Application identity unavailable`
  String get uiApplicationIdentityUnavailable {
    return Intl.message(
      'Application identity unavailable',
      name: 'uiApplicationIdentityUnavailable',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Back to ranking`
  String get uiBackToRanking {
    return Intl.message(
      'Back to ranking',
      name: 'uiBackToRanking',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Statistics options`
  String get uiStatisticsOptions {
    return Intl.message(
      'Statistics options',
      name: 'uiStatisticsOptions',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Could not save. Please retry.`
  String get uiCouldNotSavePleaseRetry {
    return Intl.message(
      'Could not save. Please retry.',
      name: 'uiCouldNotSavePleaseRetry',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Statistics unavailable. Showing saved records.`
  String get uiStatisticsUnavailableShowingSavedRecords {
    return Intl.message(
      'Statistics unavailable. Showing saved records.',
      name: 'uiStatisticsUnavailableShowingSavedRecords',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `App information`
  String get uiAppInformation {
    return Intl.message(
      'App information',
      name: 'uiAppInformation',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Recording since`
  String get uiRecordingSince {
    return Intl.message(
      'Recording since',
      name: 'uiRecordingSince',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Clear this app`
  String get uiClearThisApp {
    return Intl.message(
      'Clear this app',
      name: 'uiClearThisApp',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Only this app’s history and session counters are cleared. Global history is kept.`
  String get uiOnlyThisAppSHistoryAndSessionCounters {
    return Intl.message(
      'Only this app’s history and session counters are cleared. Global history is kept.',
      name: 'uiOnlyThisAppSHistoryAndSessionCounters',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Previous page`
  String get uiPreviousPage {
    return Intl.message(
      'Previous page',
      name: 'uiPreviousPage',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Next page`
  String get uiNextPage {
    return Intl.message(
      'Next page',
      name: 'uiNextPage',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Previous period`
  String get uiPreviousPeriod {
    return Intl.message(
      'Previous period',
      name: 'uiPreviousPeriod',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Current period`
  String get uiCurrentPeriod {
    return Intl.message(
      'Current period',
      name: 'uiCurrentPeriod',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Period change`
  String get uiPeriodChange {
    return Intl.message(
      'Period change',
      name: 'uiPeriodChange',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Comparison unavailable`
  String get uiComparisonUnavailable {
    return Intl.message(
      'Comparison unavailable',
      name: 'uiComparisonUnavailable',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Offline history`
  String get uiOfflineHistory {
    return Intl.message(
      'Offline history',
      name: 'uiOfflineHistory',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Partial records: observed traffic only`
  String get uiPartialRecordsObservedTrafficOnly {
    return Intl.message(
      'Partial records: observed traffic only',
      name: 'uiPartialRecordsObservedTrafficOnly',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Complete records: observed traffic only`
  String get uiCompleteRecordsObservedTrafficOnly {
    return Intl.message(
      'Complete records: observed traffic only',
      name: 'uiCompleteRecordsObservedTrafficOnly',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Next period`
  String get uiNextPeriod {
    return Intl.message(
      'Next period',
      name: 'uiNextPeriod',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Session app usage`
  String get uiSessionAppUsage {
    return Intl.message(
      'Session app usage',
      name: 'uiSessionAppUsage',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `App ranking`
  String get uiAppRanking {
    return Intl.message(
      'App ranking',
      name: 'uiAppRanking',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `No app records`
  String get uiNoAppRecords {
    return Intl.message(
      'No app records',
      name: 'uiNoAppRecords',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Recorded`
  String get uiRecorded {
    return Intl.message(
      'Recorded',
      name: 'uiRecorded',
      desc: 'Fluxora UI: lib/views/connection/diagnostic_summary.dart',
      args: [],
    );
  }

  /// `If unexpected, review the matched rule.`
  String get networkEvidenceReviewRule {
    return Intl.message(
      'If unexpected, review the matched rule.',
      name: 'networkEvidenceReviewRule',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Start a new request in the app to view a new connection.`
  String get networkEvidenceCaptureNewRequest {
    return Intl.message(
      'Start a new request in the app to view a new connection.',
      name: 'networkEvidenceCaptureNewRequest',
      desc: 'Fluxora UI: lib/views/connection/item.dart',
      args: [],
    );
  }

  /// `Not recorded`
  String get uiNotRecorded {
    return Intl.message(
      'Not recorded',
      name: 'uiNotRecorded',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Traffic trend`
  String get uiTrafficTrend {
    return Intl.message(
      'Traffic trend',
      name: 'uiTrafficTrend',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Usage analysis`
  String get uiUsageAnalysis {
    return Intl.message(
      'Usage analysis',
      name: 'uiUsageAnalysis',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Application {number}`
  String uiApplicationNumber(int number) {
    return Intl.message(
      'Application $number',
      name: 'uiApplicationNumber',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [number],
    );
  }

  /// `Hourly usage`
  String get uiHourlyUsage {
    return Intl.message(
      'Hourly usage',
      name: 'uiHourlyUsage',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Daily usage`
  String get uiDailyUsage {
    return Intl.message(
      'Daily usage',
      name: 'uiDailyUsage',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Days this month`
  String get uiDaysThisMonth {
    return Intl.message(
      'Days this month',
      name: 'uiDaysThisMonth',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Monthly history`
  String get uiMonthlyHistory {
    return Intl.message(
      'Monthly history',
      name: 'uiMonthlyHistory',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `No trend recorded`
  String get uiNoTrendRecorded {
    return Intl.message(
      'No trend recorded',
      name: 'uiNoTrendRecorded',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Peak hour`
  String get uiPeakHour {
    return Intl.message(
      'Peak hour',
      name: 'uiPeakHour',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Peak month`
  String get uiPeakMonth {
    return Intl.message(
      'Peak month',
      name: 'uiPeakMonth',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Peak day`
  String get uiPeakDay {
    return Intl.message(
      'Peak day',
      name: 'uiPeakDay',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Per recorded hour`
  String get uiPerRecordedHour {
    return Intl.message(
      'Per recorded hour',
      name: 'uiPerRecordedHour',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Per recorded month`
  String get uiPerRecordedMonth {
    return Intl.message(
      'Per recorded month',
      name: 'uiPerRecordedMonth',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Per recorded day`
  String get uiPerRecordedDay {
    return Intl.message(
      'Per recorded day',
      name: 'uiPerRecordedDay',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Shared`
  String get uiShared {
    return Intl.message(
      'Shared',
      name: 'uiShared',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Unidentified traffic is not assigned to other apps.`
  String get uiUnidentifiedTrafficIsNotAssignedToOtherApps {
    return Intl.message(
      'Unidentified traffic is not assigned to other apps.',
      name: 'uiUnidentifiedTrafficIsNotAssignedToOtherApps',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Shared UID recorded as a group; individual apps and current installation are not verified.`
  String get uiSharedUIDRecordedAsAGroupIndividualApps {
    return Intl.message(
      'Shared UID recorded as a group; individual apps and current installation are not verified.',
      name: 'uiSharedUIDRecordedAsAGroupIndividualApps',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `App identity supplied by Core; current installation is not verified.`
  String get uiAppIdentitySuppliedByCoreCurrentInstallationIs {
    return Intl.message(
      'App identity supplied by Core; current installation is not verified.',
      name: 'uiAppIdentitySuppliedByCoreCurrentInstallationIs',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Enable to see usage by app`
  String get uiEnableToSeeUsageByApp {
    return Intl.message(
      'Enable to see usage by app',
      name: 'uiEnableToSeeUsageByApp',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Enable app recording`
  String get uiEnableAppRecording {
    return Intl.message(
      'Enable app recording',
      name: 'uiEnableAppRecording',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Recording`
  String get uiRecording {
    return Intl.message(
      'Recording',
      name: 'uiRecording',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Recording paused`
  String get uiRecordingPaused {
    return Intl.message(
      'Recording paused',
      name: 'uiRecordingPaused',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Search app name or ID`
  String get uiSearchAppNameOrID {
    return Intl.message(
      'Search app name or ID',
      name: 'uiSearchAppNameOrID',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Identified only`
  String get uiIdentifiedOnly {
    return Intl.message(
      'Identified only',
      name: 'uiIdentifiedOnly',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Share of observed app traffic`
  String get uiShareOfObservedAppTraffic {
    return Intl.message(
      'Share of observed app traffic',
      name: 'uiShareOfObservedAppTraffic',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Reset session`
  String get uiResetSession {
    return Intl.message(
      'Reset session',
      name: 'uiResetSession',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart, lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `Starts a new session display baseline. History and your connection are kept.`
  String get uiStartsANewSessionDisplayBaselineHistoryAnd {
    return Intl.message(
      'Starts a new session display baseline. History and your connection are kept.',
      name: 'uiStartsANewSessionDisplayBaselineHistoryAnd',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Proxy usage reminder`
  String get uiProxyUsageReminder {
    return Intl.message(
      'Proxy usage reminder',
      name: 'uiProxyUsageReminder',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart, lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Off · this device only`
  String get uiOffThisDeviceOnly {
    return Intl.message(
      'Off · this device only',
      name: 'uiOffThisDeviceOnly',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Incomplete records; quota alerts are suppressed.`
  String get uiIncompleteRecordsQuotaAlertsAreSuppressed {
    return Intl.message(
      'Incomplete records; quota alerts are suppressed.',
      name: 'uiIncompleteRecordsQuotaAlertsAreSuppressed',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Available records`
  String get uiAvailableRecords {
    return Intl.message(
      'Available records',
      name: 'uiAvailableRecords',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Notified this cycle`
  String get uiNotifiedThisCycle {
    return Intl.message(
      'Notified this cycle',
      name: 'uiNotifiedThisCycle',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Reminder settings could not be read or saved. Retry.`
  String get uiReminderSettingsCouldNotBeReadOrSaved {
    return Intl.message(
      'Reminder settings could not be read or saved. Retry.',
      name: 'uiReminderSettingsCouldNotBeReadOrSaved',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Enable traffic statistics`
  String get uiEnableTrafficStatistics {
    return Intl.message(
      'Enable traffic statistics',
      name: 'uiEnableTrafficStatistics',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Saved locally. History is kept when off.`
  String get uiSavedLocallyHistoryIsKeptWhenOff {
    return Intl.message(
      'Saved locally. History is kept when off.',
      name: 'uiSavedLocallyHistoryIsKeptWhenOff',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Off · live speed is unaffected`
  String get uiOffLiveSpeedIsUnaffected {
    return Intl.message(
      'Off · live speed is unaffected',
      name: 'uiOffLiveSpeedIsUnaffected',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Settings could not be saved. Please retry.`
  String get uiSettingsCouldNotBeSavedPleaseRetry {
    return Intl.message(
      'Settings could not be saved. Please retry.',
      name: 'uiSettingsCouldNotBeSavedPleaseRetry',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart, lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Statistics are unavailable or only partly recovered. Please retry.`
  String get uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease {
    return Intl.message(
      'Statistics are unavailable or only partly recovered. Please retry.',
      name: 'uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Record app traffic`
  String get uiRecordAppTraffic {
    return Intl.message(
      'Record app traffic',
      name: 'uiRecordAppTraffic',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `No destinations saved. History is kept when off.`
  String get uiNoDestinationsSavedHistoryIsKeptWhenOff {
    return Intl.message(
      'No destinations saved. History is kept when off.',
      name: 'uiNoDestinationsSavedHistoryIsKeptWhenOff',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Clear traffic history`
  String get uiClearTrafficHistory {
    return Intl.message(
      'Clear traffic history',
      name: 'uiClearTrafficHistory',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Keeps session counters and app records`
  String get uiKeepsSessionCountersAndAppRecords {
    return Intl.message(
      'Keeps session counters and app records',
      name: 'uiKeepsSessionCountersAndAppRecords',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Clears day, week, month and all-time history. Session counters, app records and the connection stay unchanged.`
  String get uiClearsDayWeekMonthAndAllTimeHistory {
    return Intl.message(
      'Clears day, week, month and all-time history. Session counters, app records and the connection stay unchanged.',
      name: 'uiClearsDayWeekMonthAndAllTimeHistory',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Clear app records`
  String get uiClearAppRecords {
    return Intl.message(
      'Clear app records',
      name: 'uiClearAppRecords',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Keeps global history`
  String get uiKeepsGlobalHistory {
    return Intl.message(
      'Keeps global history',
      name: 'uiKeepsGlobalHistory',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Only app attribution is cleared. Global history is kept.`
  String get uiOnlyAppAttributionIsClearedGlobalHistoryIs {
    return Intl.message(
      'Only app attribution is cleared. Global history is kept.',
      name: 'uiOnlyAppAttributionIsClearedGlobalHistoryIs',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `History is read-only offline. Connect the service to change settings.`
  String get uiHistoryIsReadOnlyOfflineConnectTheService {
    return Intl.message(
      'History is read-only offline. Connect the service to change settings.',
      name: 'uiHistoryIsReadOnlyOfflineConnectTheService',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Coverage & accuracy`
  String get uiCoverageAccuracy {
    return Intl.message(
      'Coverage & accuracy',
      name: 'uiCoverageAccuracy',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Counts traffic through Fluxora, including direct connections. This is not device-wide usage, carrier billing or subscription balance.\n\nApp shares use observed app traffic. Unidentified traffic stays unknown; shared identities are grouped. Pauses, unexpected exits and date changes can leave partial records.\n\nStored locally without destinations and excluded from configuration backups. Local daily records are kept for 13 months, hourly records for 45 days, and all-time totals are retained.`
  String get uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis {
    return Intl.message(
      'Counts traffic through Fluxora, including direct connections. This is not device-wide usage, carrier billing or subscription balance.\n\nApp shares use observed app traffic. Unidentified traffic stays unknown; shared identities are grouped. Pauses, unexpected exits and date changes can leave partial records.\n\nStored locally without destinations and excluded from configuration backups. Local daily records are kept for 13 months, hourly records for 45 days, and all-time totals are retained.',
      name: 'uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Unassigned date (all time)`
  String get uiUnassignedDateAllTime {
    return Intl.message(
      'Unassigned date (all time)',
      name: 'uiUnassignedDateAllTime',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Last observation`
  String get uiLastObservation {
    return Intl.message(
      'Last observation',
      name: 'uiLastObservation',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `App attribution this period`
  String get uiAppAttributionThisPeriod {
    return Intl.message(
      'App attribution this period',
      name: 'uiAppAttributionThisPeriod',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Exact byte details`
  String get uiExactByteDetails {
    return Intl.message(
      'Exact byte details',
      name: 'uiExactByteDetails',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_insights.dart',
      args: [],
    );
  }

  /// `Waiting for samples`
  String get uiWaitingForSamples {
    return Intl.message(
      'Waiting for samples',
      name: 'uiWaitingForSamples',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `Live speed`
  String get uiLiveSpeed {
    return Intl.message(
      'Live speed',
      name: 'uiLiveSpeed',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `Speed trend`
  String get uiSpeedTrend {
    return Intl.message(
      'Speed trend',
      name: 'uiSpeedTrend',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `No live traffic`
  String get uiNoLiveTraffic {
    return Intl.message(
      'No live traffic',
      name: 'uiNoLiveTraffic',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `Session total`
  String get uiSessionTotal2 {
    return Intl.message(
      'Session total',
      name: 'uiSessionTotal2',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `60s ago`
  String get uiSAgo {
    return Intl.message(
      '60s ago',
      name: 'uiSAgo',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `Now`
  String get uiNow {
    return Intl.message(
      'Now',
      name: 'uiNow',
      desc: 'Fluxora UI: lib/views/traffic_insights/traffic_live_panel.dart',
      args: [],
    );
  }

  /// `Enter a positive quota, a start day from 1–31 and at least one threshold.`
  String get uiEnterAPositiveQuotaAStartDayFrom {
    return Intl.message(
      'Enter a positive quota, a start day from 1–31 and at least one threshold.',
      name: 'uiEnterAPositiveQuotaAStartDayFrom',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Only Fluxora proxy traffic on this device. Not a carrier plan or subscription balance.`
  String get uiOnlyFluxoraProxyTrafficOnThisDeviceNot {
    return Intl.message(
      'Only Fluxora proxy traffic on this device. Not a carrier plan or subscription balance.',
      name: 'uiOnlyFluxoraProxyTrafficOnThisDeviceNot',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Enable reminder`
  String get uiEnableReminder {
    return Intl.message(
      'Enable reminder',
      name: 'uiEnableReminder',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Reminder quota (GiB)`
  String get uiReminderQuotaGiB {
    return Intl.message(
      'Reminder quota (GiB)',
      name: 'uiReminderQuotaGiB',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Monthly start day (1–31)`
  String get uiMonthlyStartDay {
    return Intl.message(
      'Monthly start day (1–31)',
      name: 'uiMonthlyStartDay',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Uses the last day of shorter months. Calendar-month statistics stay unchanged.`
  String get uiUsesTheLastDayOfShorterMonthsCalendar {
    return Intl.message(
      'Uses the last day of shorter months. Calendar-month statistics stay unchanged.',
      name: 'uiUsesTheLastDayOfShorterMonthsCalendar',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Checked when this traffic page refreshes in the foreground. Reminders appear in the app. No timely background or screen-off delivery is promised. Incomplete records suppress quota alerts.`
  String get uiCheckedWhenThisTrafficPageRefreshesInThe {
    return Intl.message(
      'Checked when this traffic page refreshes in the foreground. Reminders appear in the app. No timely background or screen-off delivery is promised. Incomplete records suppress quota alerts.',
      name: 'uiCheckedWhenThisTrafficPageRefreshesInThe',
      desc:
          'Fluxora UI: lib/views/traffic_insights/traffic_reminder_editor.dart',
      args: [],
    );
  }

  /// `Crop icon`
  String get uiCropIcon {
    return Intl.message(
      'Crop icon',
      name: 'uiCropIcon',
      desc: 'Fluxora UI: lib/widgets/app_icon_crop.dart',
      args: [],
    );
  }

  /// `Zoom`
  String get uiZoom {
    return Intl.message(
      'Zoom',
      name: 'uiZoom',
      desc: 'Fluxora UI: lib/widgets/app_icon_crop.dart',
      args: [],
    );
  }

  /// `Horizontal position`
  String get uiHorizontalPosition {
    return Intl.message(
      'Horizontal position',
      name: 'uiHorizontalPosition',
      desc: 'Fluxora UI: lib/widgets/app_icon_crop.dart',
      args: [],
    );
  }

  /// `Vertical position`
  String get uiVerticalPosition {
    return Intl.message(
      'Vertical position',
      name: 'uiVerticalPosition',
      desc: 'Fluxora UI: lib/widgets/app_icon_crop.dart',
      args: [],
    );
  }

  /// `Probe responded`
  String get uiProbeResponded {
    return Intl.message(
      'Probe responded',
      name: 'uiProbeResponded',
      desc: 'Fluxora UI: lib/widgets/fluxora/fluxora_proxy_tile.dart',
      args: [],
    );
  }

  /// `Testing latency`
  String get uiTestingLatency {
    return Intl.message(
      'Testing latency',
      name: 'uiTestingLatency',
      desc: 'Fluxora UI: lib/widgets/fluxora/fluxora_proxy_tile.dart',
      args: [],
    );
  }

  /// `Latency test failed`
  String get uiLatencyTestFailed {
    return Intl.message(
      'Latency test failed',
      name: 'uiLatencyTestFailed',
      desc: 'Fluxora UI: lib/widgets/fluxora/fluxora_proxy_tile.dart',
      args: [],
    );
  }

  /// `High latency`
  String get uiHighLatency {
    return Intl.message(
      'High latency',
      name: 'uiHighLatency',
      desc: 'Fluxora UI: lib/widgets/fluxora/fluxora_proxy_tile.dart',
      args: [],
    );
  }

  /// `Latency not tested`
  String get uiLatencyNotTested {
    return Intl.message(
      'Latency not tested',
      name: 'uiLatencyNotTested',
      desc: 'Fluxora UI: lib/widgets/fluxora/fluxora_proxy_tile.dart',
      args: [],
    );
  }

  /// `Development preview`
  String get uiDevelopmentPreview {
    return Intl.message(
      'Development preview',
      name: 'uiDevelopmentPreview',
      desc: 'Fluxora UI: lib/widgets/preview_badge.dart',
      args: [],
    );
  }

  /// `PRE · Preview`
  String get uiPREPreview {
    return Intl.message(
      'PRE · Preview',
      name: 'uiPREPreview',
      desc: 'Fluxora UI: lib/widgets/preview_badge.dart',
      args: [],
    );
  }

  /// `A profile body is missing.`
  String get extraBackupMissingProfile {
    return Intl.message(
      'A profile body is missing.',
      name: 'extraBackupMissingProfile',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:513, lib/common/backup_archive.dart:326',
      args: [],
    );
  }

  /// `The custom page background is missing.`
  String get extraBackupMissingBackground {
    return Intl.message(
      'The custom page background is missing.',
      name: 'extraBackupMissingBackground',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:514, lib/common/backup_archive.dart:268',
      args: [],
    );
  }

  /// `An encrypted profile has no saved decryption key.`
  String get extraBackupMissingDecryptionKey {
    return Intl.message(
      'An encrypted profile has no saved decryption key.',
      name: 'extraBackupMissingDecryptionKey',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:515, lib/common/backup_archive.dart:362',
      args: [],
    );
  }

  /// `A profile failed configuration preflight.`
  String get extraBackupInvalidProfile {
    return Intl.message(
      'A profile failed configuration preflight.',
      name: 'extraBackupInvalidProfile',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:516, lib/common/backup_archive.dart:369',
      args: [],
    );
  }

  /// `A script body is missing; full restore is unavailable.`
  String get extraBackupMissingScript {
    return Intl.message(
      'A script body is missing; full restore is unavailable.',
      name: 'extraBackupMissingScript',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:517, lib/common/backup_archive.dart:462',
      args: [],
    );
  }

  /// `The selected script is missing.`
  String get extraBackupMissingCurrentScript {
    return Intl.message(
      'The selected script is missing.',
      name: 'extraBackupMissingCurrentScript',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:518, lib/common/backup_archive.dart:469',
      args: [],
    );
  }

  /// `The selected profile is not in this backup.`
  String get extraBackupMissingCurrentProfile {
    return Intl.message(
      'The selected profile is not in this backup.',
      name: 'extraBackupMissingCurrentProfile',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:519, lib/common/backup_archive.dart:403',
      args: [],
    );
  }

  /// `An aggregate source profile is missing.`
  String get extraBackupMissingAggregateSource {
    return Intl.message(
      'An aggregate source profile is missing.',
      name: 'extraBackupMissingAggregateSource',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:520, lib/common/backup_archive.dart:425',
      args: [],
    );
  }

  /// `The selected aggregate is missing.`
  String get extraBackupMissingCurrentAggregate {
    return Intl.message(
      'The selected aggregate is missing.',
      name: 'extraBackupMissingCurrentAggregate',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:521, lib/common/backup_archive.dart:435',
      args: [],
    );
  }

  /// `A chain refers to a missing profile.`
  String get extraBackupMissingChainProfile {
    return Intl.message(
      'A chain refers to a missing profile.',
      name: 'extraBackupMissingChainProfile',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:522, lib/common/backup_archive.dart:480',
      args: [],
    );
  }

  /// `A local file provider is not included at its required path.`
  String get extraBackupMissingLocalProvider {
    return Intl.message(
      'A local file provider is not included at its required path.',
      name: 'extraBackupMissingLocalProvider',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:523, lib/common/backup_archive.dart:392',
      args: [],
    );
  }

  /// `Saved settings do not match a supported schema.`
  String get extraBackupInvalidSettingsSchema {
    return Intl.message(
      'Saved settings do not match a supported schema.',
      name: 'extraBackupInvalidSettingsSchema',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:527, lib/common/backup_archive.dart:495',
      args: [],
    );
  }

  /// `Local node overrides refer to a missing profile.`
  String get extraBackupMissingOverrideProfile {
    return Intl.message(
      'Local node overrides refer to a missing profile.',
      name: 'extraBackupMissingOverrideProfile',
      desc: 'Fluxora UI: lib/views/backup_and_recovery.dart:528, lib/common/backup_archive.dart:337',
      args: [],
    );
  }

  /// `Official`
  String get extraBrandOfficial {
    return Intl.message(
      'Official',
      name: 'extraBrandOfficial',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:4',
      args: [],
    );
  }

  /// `Classic`
  String get extraBrandClassic {
    return Intl.message(
      'Classic',
      name: 'extraBrandClassic',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:5',
      args: [],
    );
  }

  /// `Aqua`
  String get extraBrandAqua {
    return Intl.message(
      'Aqua',
      name: 'extraBrandAqua',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:6',
      args: [],
    );
  }

  /// `Premium`
  String get extraBrandPremium {
    return Intl.message(
      'Premium',
      name: 'extraBrandPremium',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:7',
      args: [],
    );
  }

  /// `Speed`
  String get extraBrandSpeed {
    return Intl.message(
      'Speed',
      name: 'extraBrandSpeed',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:8',
      args: [],
    );
  }

  /// `Sky`
  String get extraBrandSky {
    return Intl.message(
      'Sky',
      name: 'extraBrandSky',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:9',
      args: [],
    );
  }

  /// `Sunset`
  String get extraBrandSunset {
    return Intl.message(
      'Sunset',
      name: 'extraBrandSunset',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:10',
      args: [],
    );
  }

  /// `Blue night`
  String get extraBrandBlueNight {
    return Intl.message(
      'Blue night',
      name: 'extraBrandBlueNight',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:11',
      args: [],
    );
  }

  /// `Orbit F`
  String get extraBrandOrbitF {
    return Intl.message(
      'Orbit F',
      name: 'extraBrandOrbitF',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:27',
      args: [],
    );
  }

  /// `Minimal F`
  String get extraBrandMinimalF {
    return Intl.message(
      'Minimal F',
      name: 'extraBrandMinimalF',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:28',
      args: [],
    );
  }

  /// `Outline F`
  String get extraBrandOutlineF {
    return Intl.message(
      'Outline F',
      name: 'extraBrandOutlineF',
      desc: 'Fluxora UI: lib/common/brand_icons.dart:29',
      args: [],
    );
  }

  /// `App icons`
  String get uiAppIcons {
    return Intl.message(
      'App icons',
      name: 'uiAppIcons',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Built-in services`
  String get uiBuiltInServices {
    return Intl.message(
      'Built-in services',
      name: 'uiBuiltInServices',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Rules & providers`
  String get uiRulesAndProviders {
    return Intl.message(
      'Rules & providers',
      name: 'uiRulesAndProviders',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `LAN / Private network`
  String get uiPrivateNetwork {
    return Intl.message(
      'LAN / Private network',
      name: 'uiPrivateNetwork',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `The camera could not be initialized.`
  String get uiCameraUnavailable {
    return Intl.message(
      'The camera could not be initialized.',
      name: 'uiCameraUnavailable',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Camera error`
  String get uiCameraError {
    return Intl.message(
      'Camera error',
      name: 'uiCameraError',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Scanning is not supported on this device.`
  String get uiScanUnsupported {
    return Intl.message(
      'Scanning is not supported on this device.',
      name: 'uiScanUnsupported',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `No settings available`
  String get uiNoSettings {
    return Intl.message(
      'No settings available',
      name: 'uiNoSettings',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Network repair failed: {value0}`
  String uiNetworkFixFailed(Object value0) {
    return Intl.message(
      'Network repair failed: $value0',
      name: 'uiNetworkFixFailed',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `Could not change process priority: {value0}`
  String uiPriorityFailed(Object value0) {
    return Intl.message(
      'Could not change process priority: $value0',
      name: 'uiPriorityFailed',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `The routing mode changed. Reopen the switch card.`
  String get uiRoutingModeChanged {
    return Intl.message(
      'The routing mode changed. Reopen the switch card.',
      name: 'uiRoutingModeChanged',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Unknown helper error`
  String get uiUnknownHelperError {
    return Intl.message(
      'Unknown helper error',
      name: 'uiUnknownHelperError',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Path`
  String get uiNodePath {
    return Intl.message(
      'Path',
      name: 'uiNodePath',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Unshaped`
  String get uiUnshaped {
    return Intl.message(
      'Unshaped',
      name: 'uiUnshaped',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Enjoy Fluxora`
  String get uiHaveFun {
    return Intl.message(
      'Enjoy Fluxora',
      name: 'uiHaveFun',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Services`
  String get nativeServices {
    return Intl.message(
      'Services',
      name: 'nativeServices',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Hide Fluxora`
  String get nativeHide {
    return Intl.message(
      'Hide Fluxora',
      name: 'nativeHide',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Hide Others`
  String get nativeHideOthers {
    return Intl.message(
      'Hide Others',
      name: 'nativeHideOthers',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Show All`
  String get nativeShowAll {
    return Intl.message(
      'Show All',
      name: 'nativeShowAll',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Quit Fluxora`
  String get nativeQuit {
    return Intl.message(
      'Quit Fluxora',
      name: 'nativeQuit',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `About Fluxora`
  String get nativeAbout {
    return Intl.message(
      'About Fluxora',
      name: 'nativeAbout',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Paste and Match Style`
  String get nativePasteMatch {
    return Intl.message(
      'Paste and Match Style',
      name: 'nativePasteMatch',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Find`
  String get nativeFind {
    return Intl.message(
      'Find',
      name: 'nativeFind',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Find and Replace…`
  String get nativeFindReplace {
    return Intl.message(
      'Find and Replace…',
      name: 'nativeFindReplace',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Find Next`
  String get nativeFindNext {
    return Intl.message(
      'Find Next',
      name: 'nativeFindNext',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Find Previous`
  String get nativeFindPrevious {
    return Intl.message(
      'Find Previous',
      name: 'nativeFindPrevious',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Use Selection for Find`
  String get nativeFindSelection {
    return Intl.message(
      'Use Selection for Find',
      name: 'nativeFindSelection',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Jump to Selection`
  String get nativeJumpSelection {
    return Intl.message(
      'Jump to Selection',
      name: 'nativeJumpSelection',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Spelling and Grammar`
  String get nativeSpellingGrammar {
    return Intl.message(
      'Spelling and Grammar',
      name: 'nativeSpellingGrammar',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Spelling`
  String get nativeSpelling {
    return Intl.message(
      'Spelling',
      name: 'nativeSpelling',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Show Spelling and Grammar`
  String get nativeShowSpelling {
    return Intl.message(
      'Show Spelling and Grammar',
      name: 'nativeShowSpelling',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Check Document Now`
  String get nativeCheckDocument {
    return Intl.message(
      'Check Document Now',
      name: 'nativeCheckDocument',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Check Spelling While Typing`
  String get nativeCheckTyping {
    return Intl.message(
      'Check Spelling While Typing',
      name: 'nativeCheckTyping',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Check Grammar With Spelling`
  String get nativeCheckGrammar {
    return Intl.message(
      'Check Grammar With Spelling',
      name: 'nativeCheckGrammar',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Correct Spelling Automatically`
  String get nativeCorrectSpelling {
    return Intl.message(
      'Correct Spelling Automatically',
      name: 'nativeCorrectSpelling',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Substitutions`
  String get nativeSubstitutions {
    return Intl.message(
      'Substitutions',
      name: 'nativeSubstitutions',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Show Substitutions`
  String get nativeShowSubstitutions {
    return Intl.message(
      'Show Substitutions',
      name: 'nativeShowSubstitutions',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Smart Copy/Paste`
  String get nativeSmartCopy {
    return Intl.message(
      'Smart Copy/Paste',
      name: 'nativeSmartCopy',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Smart Quotes`
  String get nativeSmartQuotes {
    return Intl.message(
      'Smart Quotes',
      name: 'nativeSmartQuotes',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Smart Dashes`
  String get nativeSmartDashes {
    return Intl.message(
      'Smart Dashes',
      name: 'nativeSmartDashes',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Smart Links`
  String get nativeSmartLinks {
    return Intl.message(
      'Smart Links',
      name: 'nativeSmartLinks',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Data Detectors`
  String get nativeDataDetectors {
    return Intl.message(
      'Data Detectors',
      name: 'nativeDataDetectors',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Text Replacement`
  String get nativeTextReplacement {
    return Intl.message(
      'Text Replacement',
      name: 'nativeTextReplacement',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Transformations`
  String get nativeTransformations {
    return Intl.message(
      'Transformations',
      name: 'nativeTransformations',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Make Upper Case`
  String get nativeUpperCase {
    return Intl.message(
      'Make Upper Case',
      name: 'nativeUpperCase',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Make Lower Case`
  String get nativeLowerCase {
    return Intl.message(
      'Make Lower Case',
      name: 'nativeLowerCase',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Capitalize`
  String get nativeCapitalize {
    return Intl.message(
      'Capitalize',
      name: 'nativeCapitalize',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Speech`
  String get nativeSpeech {
    return Intl.message(
      'Speech',
      name: 'nativeSpeech',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Start Speaking`
  String get nativeStartSpeaking {
    return Intl.message(
      'Start Speaking',
      name: 'nativeStartSpeaking',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Stop Speaking`
  String get nativeStopSpeaking {
    return Intl.message(
      'Stop Speaking',
      name: 'nativeStopSpeaking',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `View`
  String get nativeView {
    return Intl.message(
      'View',
      name: 'nativeView',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Enter Full Screen`
  String get nativeFullScreen {
    return Intl.message(
      'Enter Full Screen',
      name: 'nativeFullScreen',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Window`
  String get nativeWindow {
    return Intl.message(
      'Window',
      name: 'nativeWindow',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Close Window`
  String get nativeCloseWindow {
    return Intl.message(
      'Close Window',
      name: 'nativeCloseWindow',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Bring All to Front`
  String get nativeBringAllFront {
    return Intl.message(
      'Bring All to Front',
      name: 'nativeBringAllFront',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Help`
  String get nativeHelp {
    return Intl.message(
      'Help',
      name: 'nativeHelp',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `{count, plural, one{{count} year ago} other{{count} years ago}}`
  String relativeYearsAgo(num count) {
    return Intl.plural(
      count,
      one: '$count year ago',
      other: '$count years ago',
      name: 'relativeYearsAgo',
      desc: 'Fluxora UI: lib/common/datetime.dart',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} month ago} other{{count} months ago}}`
  String relativeMonthsAgo(num count) {
    return Intl.plural(
      count,
      one: '$count month ago',
      other: '$count months ago',
      name: 'relativeMonthsAgo',
      desc: 'Fluxora UI: lib/common/datetime.dart',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} day ago} other{{count} days ago}}`
  String relativeDaysAgo(num count) {
    return Intl.plural(
      count,
      one: '$count day ago',
      other: '$count days ago',
      name: 'relativeDaysAgo',
      desc: 'Fluxora UI: lib/common/datetime.dart',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} hour ago} other{{count} hours ago}}`
  String relativeHoursAgo(num count) {
    return Intl.plural(
      count,
      one: '$count hour ago',
      other: '$count hours ago',
      name: 'relativeHoursAgo',
      desc: 'Fluxora UI: lib/common/datetime.dart',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} minute ago} other{{count} minutes ago}}`
  String relativeMinutesAgo(num count) {
    return Intl.plural(
      count,
      one: '$count minute ago',
      other: '$count minutes ago',
      name: 'relativeMinutesAgo',
      desc: 'Fluxora UI: lib/common/datetime.dart',
      args: [count],
    );
  }

  /// `Could not remove the icon`
  String get uiRemoveIconFailed {
    return Intl.message(
      'Could not remove the icon',
      name: 'uiRemoveIconFailed',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Choose a readable image under 2 MB`
  String get uiIconImageInvalid {
    return Intl.message(
      'Choose a readable image under 2 MB',
      name: 'uiIconImageInvalid',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Invalid proxy provider configuration`
  String get uiProviderInvalid {
    return Intl.message(
      'Invalid proxy provider configuration',
      name: 'uiProviderInvalid',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Node [{value0}] is no longer in the subscription. Select it again.`
  String uiProviderNodeMissing(Object value0) {
    return Intl.message(
      'Node [$value0] is no longer in the subscription. Select it again.',
      name: 'uiProviderNodeMissing',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `Multiple providers contain [{value0}]. Use a separate group or add a node prefix.`
  String uiProviderNodeAmbiguous(Object value0) {
    return Intl.message(
      'Multiple providers contain [$value0]. Use a separate group or add a node prefix.',
      name: 'uiProviderNodeAmbiguous',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `The selected node has a dependency cycle: {value0}`
  String uiProviderNodeCycle(Object value0) {
    return Intl.message(
      'The selected node has a dependency cycle: $value0',
      name: 'uiProviderNodeCycle',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `Node exclusions would empty group {value0}. Narrow the match.`
  String uiExclusionEmptyGroup(Object value0) {
    return Intl.message(
      'Node exclusions would empty group $value0. Narrow the match.',
      name: 'uiExclusionEmptyGroup',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `No public IP service returned valid data.`
  String get uiIpSourcesUnavailable {
    return Intl.message(
      'No public IP service returned valid data.',
      name: 'uiIpSourcesUnavailable',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `The core did not respond to the speed test.`
  String get uiSpeedTestUnanswered {
    return Intl.message(
      'The core did not respond to the speed test.',
      name: 'uiSpeedTestUnanswered',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Script excerpt: {value0}`
  String uiScriptExcerpt(Object value0) {
    return Intl.message(
      'Script excerpt: $value0',
      name: 'uiScriptExcerpt',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [value0],
    );
  }

  /// `Send a configuration to Android TV`
  String get tvPushSubtitle {
    return Intl.message(
      'Send a configuration to Android TV',
      name: 'tvPushSubtitle',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `The reference may be generated by an active script that was not run.`
  String get uiConfigScriptReferenceUnknownMessage {
    return Intl.message(
      'The reference may be generated by an active script that was not run.',
      name: 'uiConfigScriptReferenceUnknownMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:script_reference_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check the script output before confirming this reference.`
  String get uiConfigScriptReferenceUnknownAdvice {
    return Intl.message(
      'Check the script output before confirming this reference.',
      name: 'uiConfigScriptReferenceUnknownAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:script_reference_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This saved profile is encrypted and was not decrypted during review.`
  String get uiConfigEncryptedInputMessage {
    return Intl.message(
      'This saved profile is encrypted and was not decrypted during review.',
      name: 'uiConfigEncryptedInputMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:encrypted_input, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Keep the decryption key with the backup; structural checks need a decrypted candidate.`
  String get uiConfigEncryptedInputAdvice {
    return Intl.message(
      'Keep the decryption key with the backup; structural checks need a decrypted candidate.',
      name: 'uiConfigEncryptedInputAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:encrypted_input, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The configuration is empty.`
  String get uiConfigEmptyConfigMessage {
    return Intl.message(
      'The configuration is empty.',
      name: 'uiConfigEmptyConfigMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:empty_config, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Confirm that this is intentional before applying it.`
  String get uiConfigEmptyConfigAdvice {
    return Intl.message(
      'Confirm that this is intentional before applying it.',
      name: 'uiConfigEmptyConfigAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:empty_config, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The configuration exceeds the 16 MiB review limit.`
  String get uiConfigInputLimitMessage {
    return Intl.message(
      'The configuration exceeds the 16 MiB review limit.',
      name: 'uiConfigInputLimitMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:input_limit, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Split the configuration or reduce its size before review.`
  String get uiConfigInputLimitAdvice {
    return Intl.message(
      'Split the configuration or reduce its size before review.',
      name: 'uiConfigInputLimitAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:input_limit, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The configuration root must be a mapping with text keys.`
  String get uiConfigRootMappingMessage {
    return Intl.message(
      'The configuration root must be a mapping with text keys.',
      name: 'uiConfigRootMappingMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:root_mapping, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Use a YAML mapping or a JSON object at the document root.`
  String get uiConfigRootMappingAdvice {
    return Intl.message(
      'Use a YAML mapping or a JSON object at the document root.',
      name: 'uiConfigRootMappingAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:root_mapping, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The YAML or JSON document could not be parsed.`
  String get uiConfigSyntaxMessage {
    return Intl.message(
      'The YAML or JSON document could not be parsed.',
      name: 'uiConfigSyntaxMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:syntax, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check indentation, quotes, brackets and duplicate mapping keys.`
  String get uiConfigSyntaxAdvice {
    return Intl.message(
      'Check indentation, quotes, brackets and duplicate mapping keys.',
      name: 'uiConfigSyntaxAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:syntax, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The document contains unsupported or recursive values.`
  String get uiConfigUnsupportedDocumentMessage {
    return Intl.message(
      'The document contains unsupported or recursive values.',
      name: 'uiConfigUnsupportedDocumentMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:unsupported_document, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Use plain mappings, lists and scalar values without recursive aliases.`
  String get uiConfigUnsupportedDocumentAdvice {
    return Intl.message(
      'Use plain mappings, lists and scalar values without recursive aliases.',
      name: 'uiConfigUnsupportedDocumentAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:unsupported_document, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This field must be a list.`
  String get uiConfigListTypeMessage {
    return Intl.message(
      'This field must be a list.',
      name: 'uiConfigListTypeMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:list_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Replace the value with a YAML list or remove the optional field.`
  String get uiConfigListTypeAdvice {
    return Intl.message(
      'Replace the value with a YAML list or remove the optional field.',
      name: 'uiConfigListTypeAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:list_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This field must be a mapping.`
  String get uiConfigMappingTypeMessage {
    return Intl.message(
      'This field must be a mapping.',
      name: 'uiConfigMappingTypeMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:mapping_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Use named entries with their settings.`
  String get uiConfigMappingTypeAdvice {
    return Intl.message(
      'Use named entries with their settings.',
      name: 'uiConfigMappingTypeAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:mapping_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `An entry must be a mapping.`
  String get uiConfigEntryMappingMessage {
    return Intl.message(
      'An entry must be a mapping.',
      name: 'uiConfigEntryMappingMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:entry_mapping, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Provide a name, type and settings for this entry.`
  String get uiConfigEntryMappingAdvice {
    return Intl.message(
      'Provide a name, type and settings for this entry.',
      name: 'uiConfigEntryMappingAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:entry_mapping, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `A required text field is missing or empty.`
  String get uiConfigRequiredTextMessage {
    return Intl.message(
      'A required text field is missing or empty.',
      name: 'uiConfigRequiredTextMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:required_text, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Supply a non-empty text value.`
  String get uiConfigRequiredTextAdvice {
    return Intl.message(
      'Supply a non-empty text value.',
      name: 'uiConfigRequiredTextAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:required_text, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This node or group name is already defined.`
  String get uiConfigDuplicateNameMessage {
    return Intl.message(
      'This node or group name is already defined.',
      name: 'uiConfigDuplicateNameMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:duplicate_name, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Use a unique name for each node and group, and update its references.`
  String get uiConfigDuplicateNameAdvice {
    return Intl.message(
      'Use a unique name for each node and group, and update its references.',
      name: 'uiConfigDuplicateNameAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:duplicate_name, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This name overlaps a built-in policy.`
  String get uiConfigBuiltinNameMessage {
    return Intl.message(
      'This name overlaps a built-in policy.',
      name: 'uiConfigBuiltinNameMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:builtin_name, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Use a distinct name to avoid ambiguous policy references.`
  String get uiConfigBuiltinNameAdvice {
    return Intl.message(
      'Use a distinct name to avoid ambiguous policy references.',
      name: 'uiConfigBuiltinNameAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:builtin_name, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `A provider must be a mapping.`
  String get uiConfigProviderMappingMessage {
    return Intl.message(
      'A provider must be a mapping.',
      name: 'uiConfigProviderMappingMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:provider_mapping, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Provide a provider type and its source.`
  String get uiConfigProviderMappingAdvice {
    return Intl.message(
      'Provide a provider type and its source.',
      name: 'uiConfigProviderMappingAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:provider_mapping, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Provider contents and runtime node expansion were not loaded.`
  String get uiConfigProviderUnloadedMessage {
    return Intl.message(
      'Provider contents and runtime node expansion were not loaded.',
      name: 'uiConfigProviderUnloadedMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:provider_unloaded, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check the provider contents separately; this review does not download them.`
  String get uiConfigProviderUnloadedAdvice {
    return Intl.message(
      'Check the provider contents separately; this review does not download them.',
      name: 'uiConfigProviderUnloadedAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:provider_unloaded, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `A policy reference must be non-empty text.`
  String get uiConfigReferenceTypeMessage {
    return Intl.message(
      'A policy reference must be non-empty text.',
      name: 'uiConfigReferenceTypeMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:reference_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Select an existing node, group or built-in policy.`
  String get uiConfigReferenceTypeAdvice {
    return Intl.message(
      'Select an existing node, group or built-in policy.',
      name: 'uiConfigReferenceTypeAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:reference_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This policy references itself.`
  String get uiConfigSelfReferenceMessage {
    return Intl.message(
      'This policy references itself.',
      name: 'uiConfigSelfReferenceMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:self_reference, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Remove the self-reference.`
  String get uiConfigSelfReferenceAdvice {
    return Intl.message(
      'Remove the self-reference.',
      name: 'uiConfigSelfReferenceAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:self_reference, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The referenced node or group is not defined.`
  String get uiConfigMissingReferenceMessage {
    return Intl.message(
      'The referenced node or group is not defined.',
      name: 'uiConfigMissingReferenceMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_reference, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check the name spelling or add the missing target.`
  String get uiConfigMissingReferenceAdvice {
    return Intl.message(
      'Check the name spelling or add the missing target.',
      name: 'uiConfigMissingReferenceAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_reference, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This reference is absent locally and may come from a provider.`
  String get uiConfigProviderReferenceUnknownMessage {
    return Intl.message(
      'This reference is absent locally and may come from a provider.',
      name: 'uiConfigProviderReferenceUnknownMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:provider_reference_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check the name and provider contents; the reference cannot yet be marked invalid.`
  String get uiConfigProviderReferenceUnknownAdvice {
    return Intl.message(
      'Check the name and provider contents; the reference cannot yet be marked invalid.',
      name: 'uiConfigProviderReferenceUnknownAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:provider_reference_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The port must be an integer from 1 to 65535.`
  String get uiConfigPortRangeMessage {
    return Intl.message(
      'The port must be an integer from 1 to 65535.',
      name: 'uiConfigPortRangeMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:port_range, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Set a valid endpoint port.`
  String get uiConfigPortRangeAdvice {
    return Intl.message(
      'Set a valid endpoint port.',
      name: 'uiConfigPortRangeAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:port_range, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `TLS certificate verification is disabled.`
  String get uiConfigTlsVerificationDisabledMessage {
    return Intl.message(
      'TLS certificate verification is disabled.',
      name: 'uiConfigTlsVerificationDisabledMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:tls_verification_disabled, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Enable certificate verification when the server supports it.`
  String get uiConfigTlsVerificationDisabledAdvice {
    return Intl.message(
      'Enable certificate verification when the server supports it.',
      name: 'uiConfigTlsVerificationDisabledAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:tls_verification_disabled, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The referenced proxy provider is not defined.`
  String get uiConfigMissingProviderMessage {
    return Intl.message(
      'The referenced proxy provider is not defined.',
      name: 'uiConfigMissingProviderMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_provider, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Add the provider definition or remove this reference.`
  String get uiConfigMissingProviderAdvice {
    return Intl.message(
      'Add the provider definition or remove this reference.',
      name: 'uiConfigMissingProviderAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_provider, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This proxy group type is not covered by local checks.`
  String get uiConfigGroupTypeUnknownMessage {
    return Intl.message(
      'This proxy group type is not covered by local checks.',
      name: 'uiConfigGroupTypeUnknownMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:group_type_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Confirm that the installed Core supports this type.`
  String get uiConfigGroupTypeUnknownAdvice {
    return Intl.message(
      'Confirm that the installed Core supports this type.',
      name: 'uiConfigGroupTypeUnknownAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:group_type_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The proxy group has no member source.`
  String get uiConfigEmptyGroupMessage {
    return Intl.message(
      'The proxy group has no member source.',
      name: 'uiConfigEmptyGroupMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:empty_group, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Add nodes, groups or a provider to the group.`
  String get uiConfigEmptyGroupAdvice {
    return Intl.message(
      'Add nodes, groups or a provider to the group.',
      name: 'uiConfigEmptyGroupAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:empty_group, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The final members depend on runtime expansion and filters.`
  String get uiConfigDynamicMembersMessage {
    return Intl.message(
      'The final members depend on runtime expansion and filters.',
      name: 'uiConfigDynamicMembersMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dynamic_members, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check the actual members after applying the configuration.`
  String get uiConfigDynamicMembersAdvice {
    return Intl.message(
      'Check the actual members after applying the configuration.',
      name: 'uiConfigDynamicMembersAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dynamic_members, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Provider updates may change the number and order of relay hops.`
  String get uiConfigRelayProviderMessage {
    return Intl.message(
      'Provider updates may change the number and order of relay hops.',
      name: 'uiConfigRelayProviderMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:relay_provider, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Review the actual chain before use.`
  String get uiConfigRelayProviderAdvice {
    return Intl.message(
      'Review the actual chain before use.',
      name: 'uiConfigRelayProviderAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:relay_provider, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Node, group or sub-rule references form a cycle.`
  String get uiConfigReferenceCycleMessage {
    return Intl.message(
      'Node, group or sub-rule references form a cycle.',
      name: 'uiConfigReferenceCycleMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:reference_cycle, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Remove one of the references to break the cycle.`
  String get uiConfigReferenceCycleAdvice {
    return Intl.message(
      'Remove one of the references to break the cycle.',
      name: 'uiConfigReferenceCycleAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:reference_cycle, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `A rule must be non-empty text.`
  String get uiConfigRuleTypeMessage {
    return Intl.message(
      'A rule must be non-empty text.',
      name: 'uiConfigRuleTypeMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Provide a supported rule action, matching value and target.`
  String get uiConfigRuleTypeAdvice {
    return Intl.message(
      'Provide a supported rule action, matching value and target.',
      name: 'uiConfigRuleTypeAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The local parser does not recognize this rule action.`
  String get uiConfigRuleActionUnknownMessage {
    return Intl.message(
      'The local parser does not recognize this rule action.',
      name: 'uiConfigRuleActionUnknownMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_action_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Confirm Core support; no target was inferred for this rule.`
  String get uiConfigRuleActionUnknownAdvice {
    return Intl.message(
      'Confirm Core support; no target was inferred for this rule.',
      name: 'uiConfigRuleActionUnknownAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_action_unknown, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The referenced sub-rule is not defined.`
  String get uiConfigMissingSubRuleMessage {
    return Intl.message(
      'The referenced sub-rule is not defined.',
      name: 'uiConfigMissingSubRuleMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_sub_rule, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Add the sub-rule definition or correct the reference.`
  String get uiConfigMissingSubRuleAdvice {
    return Intl.message(
      'Add the sub-rule definition or correct the reference.',
      name: 'uiConfigMissingSubRuleAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_sub_rule, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The rule is missing its matching value.`
  String get uiConfigRuleValueMessage {
    return Intl.message(
      'The rule is missing its matching value.',
      name: 'uiConfigRuleValueMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_value, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Supply the domain, network, condition or provider required by this rule.`
  String get uiConfigRuleValueAdvice {
    return Intl.message(
      'Supply the domain, network, condition or provider required by this rule.',
      name: 'uiConfigRuleValueAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_value, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The referenced rule provider is not defined.`
  String get uiConfigMissingRuleProviderMessage {
    return Intl.message(
      'The referenced rule provider is not defined.',
      name: 'uiConfigMissingRuleProviderMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_rule_provider, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Add the rule provider definition or correct the reference.`
  String get uiConfigMissingRuleProviderAdvice {
    return Intl.message(
      'Add the rule provider definition or correct the reference.',
      name: 'uiConfigMissingRuleProviderAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:missing_rule_provider, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `A sub-rule must contain a list of rules.`
  String get uiConfigSubRuleListMessage {
    return Intl.message(
      'A sub-rule must contain a list of rules.',
      name: 'uiConfigSubRuleListMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:sub_rule_list, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Replace this value with a rule list.`
  String get uiConfigSubRuleListAdvice {
    return Intl.message(
      'Replace this value with a rule list.',
      name: 'uiConfigSubRuleListAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:sub_rule_list, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Both legacy and current rule fields are present.`
  String get uiConfigRuleAliasConflictMessage {
    return Intl.message(
      'Both legacy and current rule fields are present.',
      name: 'uiConfigRuleAliasConflictMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_alias_conflict, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Keep one rules field so the rule source is unambiguous.`
  String get uiConfigRuleAliasConflictAdvice {
    return Intl.message(
      'Keep one rules field so the rule source is unambiguous.',
      name: 'uiConfigRuleAliasConflictAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:rule_alias_conflict, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `The DNS enable field must be a boolean.`
  String get uiConfigDnsEnableTypeMessage {
    return Intl.message(
      'The DNS enable field must be a boolean.',
      name: 'uiConfigDnsEnableTypeMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dns_enable_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Use true or false without quotes.`
  String get uiConfigDnsEnableTypeAdvice {
    return Intl.message(
      'Use true or false without quotes.',
      name: 'uiConfigDnsEnableTypeAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dns_enable_type, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `DNS list entries must be non-empty text.`
  String get uiConfigDnsListEntryMessage {
    return Intl.message(
      'DNS list entries must be non-empty text.',
      name: 'uiConfigDnsListEntryMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dns_list_entry, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Check each resolver address or filter entry.`
  String get uiConfigDnsListEntryAdvice {
    return Intl.message(
      'Check each resolver address or filter entry.',
      name: 'uiConfigDnsListEntryAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dns_list_entry, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `DNS is enabled without an explicit nameserver.`
  String get uiConfigDnsNameserverEmptyMessage {
    return Intl.message(
      'DNS is enabled without an explicit nameserver.',
      name: 'uiConfigDnsNameserverEmptyMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dns_nameserver_empty, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Review the DNS overrides and Core defaults before applying.`
  String get uiConfigDnsNameserverEmptyAdvice {
    return Intl.message(
      'Review the DNS overrides and Core defaults before applying.',
      name: 'uiConfigDnsNameserverEmptyAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:dns_nameserver_empty, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `LAN access is enabled without proxy authentication.`
  String get uiConfigLanWithoutAuthMessage {
    return Intl.message(
      'LAN access is enabled without proxy authentication.',
      name: 'uiConfigLanWithoutAuthMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:lan_without_auth, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Review the bind address and authentication settings.`
  String get uiConfigLanWithoutAuthAdvice {
    return Intl.message(
      'Review the bind address and authentication settings.',
      name: 'uiConfigLanWithoutAuthAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:lan_without_auth, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `An active script was not executed during review.`
  String get uiConfigScriptNotExecutedMessage {
    return Intl.message(
      'An active script was not executed during review.',
      name: 'uiConfigScriptNotExecutedMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:script_not_executed, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This candidate is partial; the final script output has not been verified.`
  String get uiConfigScriptNotExecutedAdvice {
    return Intl.message(
      'This candidate is partial; the final script output has not been verified.',
      name: 'uiConfigScriptNotExecutedAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:script_not_executed, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This candidate excludes runtime, aggregate and platform patches.`
  String get uiConfigEffectiveConfigPartialMessage {
    return Intl.message(
      'This candidate excludes runtime, aggregate and platform patches.',
      name: 'uiConfigEffectiveConfigPartialMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:effective_config_partial, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Review those settings separately; this is not the final Core configuration.`
  String get uiConfigEffectiveConfigPartialAdvice {
    return Intl.message(
      'Review those settings separately; this is not the final Core configuration.',
      name: 'uiConfigEffectiveConfigPartialAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:effective_config_partial, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `Read-only preflight does not prove runtime success.`
  String get uiConfigRuntimeNotVerifiedMessage {
    return Intl.message(
      'Read-only preflight does not prove runtime success.',
      name: 'uiConfigRuntimeNotVerifiedMessage',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:runtime_not_verified, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `After explicitly applying the configuration, verify the actual Core and provider behavior.`
  String get uiConfigRuntimeNotVerifiedAdvice {
    return Intl.message(
      'After explicitly applying the configuration, verify the actual Core and provider behavior.',
      name: 'uiConfigRuntimeNotVerifiedAdvice',
      desc: 'Fluxora UI: lib/common/config_preflight.dart:runtime_not_verified, lib/views/profiles/config_review.dart, lib/views/backup_and_recovery.dart',
      args: [],
    );
  }

  /// `This node or group name is already defined at {path}.`
  String uiConfigDuplicateNameAt(Object path) {
    return Intl.message(
      'This node or group name is already defined at $path.',
      name: 'uiConfigDuplicateNameAt',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [path],
    );
  }

  /// `Provide the rule provider type, behavior and source.`
  String get uiConfigRuleProviderAdvice {
    return Intl.message(
      'Provide the rule provider type, behavior and source.',
      name: 'uiConfigRuleProviderAdvice',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [],
    );
  }

  /// `{outcome} · Findings: {count}`
  String uiConfigReviewSummary(Object count, Object outcome) {
    return Intl.message(
      '$outcome · Findings: $count',
      name: 'uiConfigReviewSummary',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [count, outcome],
    );
  }

  /// `Line {line}, column {column}`
  String uiConfigIssuePosition(Object column, Object line) {
    return Intl.message(
      'Line $line, column $column',
      name: 'uiConfigIssuePosition',
      desc: 'Fluxora UI: lib/views/profiles/config_review.dart',
      args: [column, line],
    );
  }

  /// `Landing node list`
  String get uiChainLandingList {
    return Intl.message(
      'Landing node list',
      name: 'uiChainLandingList',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Two-hop mode`
  String get uiChainTwoHopMode {
    return Intl.message(
      'Two-hop mode',
      name: 'uiChainTwoHopMode',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Three-hop mode`
  String get uiChainThreeHopMode {
    return Intl.message(
      'Three-hop mode',
      name: 'uiChainThreeHopMode',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `{name} (source: {source})`
  String uiChainExitSource(Object name, Object source) {
    return Intl.message(
      '$name (source: $source)',
      name: 'uiChainExitSource',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [name, source],
    );
  }

  /// `Probe target`
  String get uiChainProbeTarget {
    return Intl.message(
      'Probe target',
      name: 'uiChainProbeTarget',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Default 204 endpoint`
  String get uiChainDefault204 {
    return Intl.message(
      'Default 204 endpoint',
      name: 'uiChainDefault204',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Not obtained`
  String get uiChainIpUnavailable {
    return Intl.message(
      'Not obtained',
      name: 'uiChainIpUnavailable',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Failed hop`
  String get uiChainFailedHop {
    return Intl.message(
      'Failed hop',
      name: 'uiChainFailedHop',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Probe failed for {role} ({name}); this segment is unavailable.`
  String uiChainSegmentFailed(Object name, Object role) {
    return Intl.message(
      'Probe failed for $role ($name); this segment is unavailable.',
      name: 'uiChainSegmentFailed',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [name, role],
    );
  }

  /// `• Landing node: the exit that opens the connection after the relay hops. The destination sees this exit node’s network characteristics.`
  String get uiChainLandingHelp {
    return Intl.message(
      '• Landing node: the exit that opens the connection after the relay hops. The destination sees this exit node’s network characteristics.',
      name: 'uiChainLandingHelp',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [],
    );
  }

  /// `Nodes detected: {count} · {names}`
  String uiChainParsedNodes(Object count, Object names) {
    return Intl.message(
      'Nodes detected: $count · $names',
      name: 'uiChainParsedNodes',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [count, names],
    );
  }

  /// `Tap “{action}” below to start the health check.`
  String uiChainStartHealthCheck(Object action) {
    return Intl.message(
      'Tap “$action” below to start the health check.',
      name: 'uiChainStartHealthCheck',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [action],
    );
  }

  /// `Response latency: best {best} ms · average {average} ms`
  String uiChainLatencySummary(Object average, Object best) {
    return Intl.message(
      'Response latency: best $best ms · average $average ms',
      name: 'uiChainLatencySummary',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [average, best],
    );
  }

  /// `{value} ms`
  String uiMilliseconds(Object value) {
    return Intl.message(
      '$value ms',
      name: 'uiMilliseconds',
      desc: 'Fluxora UI: lib/views/proxies/chain_proxy_view.dart',
      args: [value],
    );
  }

  /// `Probing Cloudflare endpoints… {done}/{total}`
  String uiWarpScanningEndpoints(Object done, Object total) {
    return Intl.message(
      'Probing Cloudflare endpoints… $done/$total',
      name: 'uiWarpScanningEndpoints',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [done, total],
    );
  }

  /// `Enter your WARP+ license key.`
  String get uiWarpLicensePrompt {
    return Intl.message(
      'Enter your WARP+ license key.',
      name: 'uiWarpLicensePrompt',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `• Direct WARP: connects over the current network and requires access to the WireGuard UDP endpoint.`
  String get uiWarpGuideDirect {
    return Intl.message(
      '• Direct WARP: connects over the current network and requires access to the WireGuard UDP endpoint.',
      name: 'uiWarpGuideDirect',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `• WARP over proxy: connects to the selected proxy, then to WARP. The entry proxy must support UDP forwarding. This route uses the WARP exit; website verification and region restrictions still depend on the destination.`
  String get uiWarpGuideOverProxy {
    return Intl.message(
      '• WARP over proxy: connects to the selected proxy, then to WARP. The entry proxy must support UDP forwarding. This route uses the WARP exit; website verification and region restrictions still depend on the destination.',
      name: 'uiWarpGuideOverProxy',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `• Proxy over WARP: connects to WARP, then to the proxy; the final exit remains the proxy node. This applies to ordinary nodes without an entry proxy and preserves existing chains. Connectivity depends on the network and node.`
  String get uiWarpGuideProxyOver {
    return Intl.message(
      '• Proxy over WARP: connects to WARP, then to the proxy; the final exit remains the proxy node. This applies to ordinary nodes without an entry proxy and preserves existing chains. Connectivity depends on the network and node.',
      name: 'uiWarpGuideProxyOver',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `• Preferred endpoint: choose an available WireGuard endpoint and test the connection. Low latency does not prove a successful WARP handshake or access to a website.`
  String get uiWarpGuideEndpoints {
    return Intl.message(
      '• Preferred endpoint: choose an available WireGuard endpoint and test the connection. Low latency does not prove a successful WARP handshake or access to a website.',
      name: 'uiWarpGuideEndpoints',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `• Connection check: requests Cloudflare Trace and the Google test address through the current WARP outbound, showing its WARP status, exit IP and access result. This does not prove that all apps use WARP.`
  String get uiWarpGuideCheck {
    return Intl.message(
      '• Connection check: requests Cloudflare Trace and the Google test address through the current WARP outbound, showing its WARP status, exit IP and access result. This does not prove that all apps use WARP.',
      name: 'uiWarpGuideCheck',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `WARP is active (warp=on)`
  String get uiWarpActive {
    return Intl.message(
      'WARP is active (warp=on)',
      name: 'uiWarpActive',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `Anycast node`
  String get uiWarpAnycastNode {
    return Intl.message(
      'Anycast node',
      name: 'uiWarpAnycastNode',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `Device ready (ID: {id}); tap to regenerate.`
  String uiWarpDeviceReady(Object id) {
    return Intl.message(
      'Device ready (ID: $id); tap to regenerate.',
      name: 'uiWarpDeviceReady',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [id],
    );
  }

  /// `Handshake compatibility`
  String get uiWarpHandshakeCompatibility {
    return Intl.message(
      'Handshake compatibility',
      name: 'uiWarpHandshakeCompatibility',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `May help with handshake timeouts on some networks.`
  String get uiWarpHandshakeCompatibilityHint {
    return Intl.message(
      'May help with handshake timeouts on some networks.',
      name: 'uiWarpHandshakeCompatibilityHint',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [],
    );
  }

  /// `👑 WARP+ (active): {license}`
  String uiWarpPlusActive(Object license) {
    return Intl.message(
      '👑 WARP+ (active): $license',
      name: 'uiWarpPlusActive',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [license],
    );
  }

  /// `Configured rules: {count}`
  String uiWarpRulesConfigured(Object count) {
    return Intl.message(
      'Configured rules: $count',
      name: 'uiWarpRulesConfigured',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [count],
    );
  }

  /// `Enter one complete Clash rule per line, for example:\n{rule}`
  String uiWarpRuleExample(Object rule) {
    return Intl.message(
      'Enter one complete Clash rule per line, for example:\n$rule',
      name: 'uiWarpRuleExample',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [rule],
    );
  }

  /// `Custom rules saved: {count}`
  String uiWarpRulesSaved(Object count) {
    return Intl.message(
      'Custom rules saved: $count',
      name: 'uiWarpRulesSaved',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [count],
    );
  }

  /// `✈️ Selected entry node: {node}`
  String uiWarpSelectedEntry(Object node) {
    return Intl.message(
      '✈️ Selected entry node: $node',
      name: 'uiWarpSelectedEntry',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [node],
    );
  }

  /// `Endpoint: {endpoint} · MTU: {mtu} · Reserved: {reserved}`
  String uiWarpEndpointDetails(Object endpoint, Object mtu, Object reserved) {
    return Intl.message(
      'Endpoint: $endpoint · MTU: $mtu · Reserved: $reserved',
      name: 'uiWarpEndpointDetails',
      desc: 'Fluxora UI: lib/views/proxies/warp_view.dart',
      args: [endpoint, mtu, reserved],
    );
  }

  /// `Could not save {feature} configuration. Changes were not applied.`
  String domainConfigSaveFailed(Object feature) {
    return Intl.message(
      'Could not save $feature configuration. Changes were not applied.',
      name: 'domainConfigSaveFailed',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:497, lib/manager/profile_chain_manager.dart:152, lib/manager/profile_chain_manager.dart:225, lib/manager/warp_manager.dart:116, lib/manager/warp_manager.dart:123',
      args: [feature],
    );
  }

  /// `Could not apply {feature} configuration. The previous configuration was restored.`
  String domainConfigRestored(Object feature) {
    return Intl.message(
      'Could not apply $feature configuration. The previous configuration was restored.',
      name: 'domainConfigRestored',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:524, lib/manager/profile_chain_manager.dart:244, lib/manager/warp_manager.dart:192',
      args: [feature],
    );
  }

  /// `Could not fully restore {feature} configuration. Stop the service and retry.`
  String domainConfigRestoreIncomplete(Object feature) {
    return Intl.message(
      'Could not fully restore $feature configuration. Stop the service and retry.',
      name: 'domainConfigRestoreIncomplete',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:526, lib/manager/profile_chain_manager.dart:246, lib/manager/warp_manager.dart:194',
      args: [feature],
    );
  }

  /// `The legacy three-hop configuration is incomplete. It was kept unchanged; check the entry, relay, and exit.`
  String get domainLegacyChainIncomplete {
    return Intl.message(
      'The legacy three-hop configuration is incomplete. It was kept unchanged; check the entry, relay, and exit.',
      name: 'domainLegacyChainIncomplete',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:322',
      args: [],
    );
  }

  /// `Could not convert the legacy chain. The original configuration was kept.`
  String get domainLegacyChainMigrationFailed {
    return Intl.message(
      'Could not convert the legacy chain. The original configuration was kept.',
      name: 'domainLegacyChainMigrationFailed',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:333',
      args: [],
    );
  }

  /// `The chain proxy was not selected. The previous configuration was restored.`
  String get domainChainNotSelected {
    return Intl.message(
      'The chain proxy was not selected. The previous configuration was restored.',
      name: 'domainChainNotSelected',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:516',
      args: [],
    );
  }

  /// `The request timed out or received no response.`
  String get domainRequestNoResponse {
    return Intl.message(
      'The request timed out or received no response.',
      name: 'domainRequestNoResponse',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:872, lib/services/chain_probe_service.dart:1255',
      args: [],
    );
  }

  /// `Connection failed: {details}`
  String domainConnectionFailed(Object details) {
    return Intl.message(
      'Connection failed: $details',
      name: 'domainConnectionFailed',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:879',
      args: [details],
    );
  }

  /// `The test targets are reachable. Account access and residential IP attribution still need separate checks.`
  String get domainTargetsReachable {
    return Intl.message(
      'The test targets are reachable. Account access and residential IP attribution still need separate checks.',
      name: 'domainTargetsReachable',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:901',
      args: [],
    );
  }

  /// `Some targets are restricted ({targets}). Basic connectivity works; use the available services as needed.`
  String domainTargetsLimited(Object targets) {
    return Intl.message(
      'Some targets are restricted ($targets). Basic connectivity works; use the available services as needed.',
      name: 'domainTargetsLimited',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:909',
      args: [targets],
    );
  }

  /// `None of the targets are reachable. Check the entry and exit proxies; test the account and exit in the editor.`
  String get domainTargetsUnreachable {
    return Intl.message(
      'None of the targets are reachable. Check the entry and exit proxies; test the account and exit in the editor.',
      name: 'domainTargetsUnreachable',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:913',
      args: [],
    );
  }

  /// `{result} A direct test does not verify the upstream chain. Start the service to test the selected node.`
  String domainDirectProbeCaveat(Object result) {
    return Intl.message(
      '$result A direct test does not verify the upstream chain. Start the service to test the selected node.',
      name: 'domainDirectProbeCaveat',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:940',
      args: [result],
    );
  }

  /// `The check failed: {details}`
  String domainProbeException(Object details) {
    return Intl.message(
      'The check failed: $details',
      name: 'domainProbeException',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:966',
      args: [details],
    );
  }

  /// `A chain cannot use the same node more than once.`
  String get domainDuplicateNode {
    return Intl.message(
      'A chain cannot use the same node more than once.',
      name: 'domainDuplicateNode',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:1312, lib/models/chain_proxy.dart:1281',
      args: [],
    );
  }

  /// `Select a relay node.`
  String get domainChooseRelay {
    return Intl.message(
      'Select a relay node.',
      name: 'domainChooseRelay',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:1325',
      args: [],
    );
  }

  /// `Select a specific node for every hop in a multi-hop chain.`
  String get domainExplicitHops {
    return Intl.message(
      'Select a specific node for every hop in a multi-hop chain.',
      name: 'domainExplicitHops',
      desc: 'Fluxora UI: lib/manager/chain_proxy_manager.dart:1341',
      args: [],
    );
  }

  /// `The profile has no usable nodes, so its chain cannot be applied.`
  String get domainProfileNoNodes {
    return Intl.message(
      'The profile has no usable nodes, so its chain cannot be applied.',
      name: 'domainProfileNoNodes',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:316',
      args: [],
    );
  }

  /// `{role} node {node} is no longer in this profile. Select it again.`
  String domainProfileNodeMissing(Object node, Object role) {
    return Intl.message(
      '$role node $node is no longer in this profile. Select it again.',
      name: 'domainProfileNodeMissing',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:335',
      args: [node, role],
    );
  }

  /// `The generated name conflicts with the existing configuration: {name}`
  String domainNameCollision(Object name) {
    return Intl.message(
      'The generated name conflicts with the existing configuration: $name',
      name: 'domainNameCollision',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:350, lib/manager/profile_chain_manager.dart:483, lib/models/chain_proxy.dart:195, lib/models/chain_proxy.dart:1303, lib/models/chain_proxy.dart:1316, lib/models/chain_proxy.dart:1322',
      args: [name],
    );
  }

  /// `The entry group includes every node. Select a separate entry group or use the chain proxy entry.`
  String get domainEntryGroupCoversAll {
    return Intl.message(
      'The entry group includes every node. Select a separate entry group or use the chain proxy entry.',
      name: 'domainEntryGroupCoversAll',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:380',
      args: [],
    );
  }

  /// `Entry node {node} is unavailable. Select it again.`
  String domainEntryUnavailable(Object node) {
    return Intl.message(
      'Entry node $node is unavailable. Select it again.',
      name: 'domainEntryUnavailable',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:391',
      args: [node],
    );
  }

  /// `Dynamic provider nodes cannot be used as batch exits yet. Select a specific node.`
  String get domainDynamicExitUnsupported {
    return Intl.message(
      'Dynamic provider nodes cannot be used as batch exits yet. Select a specific node.',
      name: 'domainDynamicExitUnsupported',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:438',
      args: [],
    );
  }

  /// `The exit group overlaps with entry nodes. Select a separate exit group or a single node.`
  String get domainExitGroupOverlaps {
    return Intl.message(
      'The exit group overlaps with entry nodes. Select a separate exit group or a single node.',
      name: 'domainExitGroupOverlaps',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:444',
      args: [],
    );
  }

  /// `The exit group would generate too many chains. Use a smaller group or a single node.`
  String get domainTooManyChains {
    return Intl.message(
      'The exit group would generate too many chains. Use a smaller group or a single node.',
      name: 'domainTooManyChains',
      desc: 'Fluxora UI: lib/manager/profile_chain_manager.dart:447',
      args: [],
    );
  }

  /// `WARP registration timed out. Check the network and retry.`
  String get domainWarpRegistrationTimeout {
    return Intl.message(
      'WARP registration timed out. Check the network and retry.',
      name: 'domainWarpRegistrationTimeout',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:477',
      args: [],
    );
  }

  /// `The WARP registration response was incomplete. The original configuration was kept.`
  String get domainWarpRegistrationInvalid {
    return Intl.message(
      'The WARP registration response was incomplete. The original configuration was kept.',
      name: 'domainWarpRegistrationInvalid',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:481',
      args: [],
    );
  }

  /// `Could not apply the WARP configuration. Retry.`
  String get domainWarpApplyFailed {
    return Intl.message(
      'Could not apply the WARP configuration. Retry.',
      name: 'domainWarpApplyFailed',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:482',
      args: [],
    );
  }

  /// `Generate a WARP configuration first.`
  String get domainWarpNeedConfig {
    return Intl.message(
      'Generate a WARP configuration first.',
      name: 'domainWarpNeedConfig',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:522',
      args: [],
    );
  }

  /// `The WARP tunnel could not connect.`
  String get domainWarpTunnelFailed {
    return Intl.message(
      'The WARP tunnel could not connect.',
      name: 'domainWarpTunnelFailed',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:551',
      args: [],
    );
  }

  /// `Start the service and enable WARP first.`
  String get domainWarpStartFirst {
    return Intl.message(
      'Start the service and enable WARP first.',
      name: 'domainWarpStartFirst',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:562',
      args: [],
    );
  }

  /// `Start the service before probing WARP.`
  String get domainWarpServiceRequired {
    return Intl.message(
      'Start the service before probing WARP.',
      name: 'domainWarpServiceRequired',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:514',
      args: [],
    );
  }

  /// `WARP check failed: {details}`
  String domainWarpCheckFailed(Object details) {
    return Intl.message(
      'WARP check failed: $details',
      name: 'domainWarpCheckFailed',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:575',
      args: [details],
    );
  }

  /// `Not tested`
  String get domainNotTested {
    return Intl.message(
      'Not tested',
      name: 'domainNotTested',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:548, lib/manager/warp_manager.dart:570, lib/services/chain_probe_service.dart:42',
      args: [],
    );
  }

  /// `The proxy works; its exit IP was retrieved over HTTPS.`
  String get domainResidentialUsable {
    return Intl.message(
      'The proxy works; its exit IP was retrieved over HTTPS.',
      name: 'domainResidentialUsable',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:306',
      args: [],
    );
  }

  /// `The proxy works; the IP data source classifies its exit as a data center or proxy.`
  String get domainResidentialHosted {
    return Intl.message(
      'The proxy works; the IP data source classifies its exit as a data center or proxy.',
      name: 'domainResidentialHosted',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:307',
      args: [],
    );
  }

  /// `The proxy works, but the exit IP differs from the expected IP.`
  String get domainResidentialMismatch {
    return Intl.message(
      'The proxy works, but the exit IP differs from the expected IP.',
      name: 'domainResidentialMismatch',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:308',
      args: [],
    );
  }

  /// `The proxy rejected authentication. Check the credentials and provider access permissions.`
  String get domainResidentialAuthFailed {
    return Intl.message(
      'The proxy rejected authentication. Check the credentials and provider access permissions.',
      name: 'domainResidentialAuthFailed',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:309',
      args: [],
    );
  }

  /// `The connection failed or was closed by the peer. The check could not finish.`
  String get domainResidentialUnreachable {
    return Intl.message(
      'The connection failed or was closed by the peer. The check could not finish.',
      name: 'domainResidentialUnreachable',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:310',
      args: [],
    );
  }

  /// `The check timed out. Check the network or try again later.`
  String get domainResidentialTimeout {
    return Intl.message(
      'The check timed out. Check the network or try again later.',
      name: 'domainResidentialTimeout',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:311',
      args: [],
    );
  }

  /// `The proxy could not connect to the test target.`
  String get domainResidentialTargetFailed {
    return Intl.message(
      'The proxy could not connect to the test target.',
      name: 'domainResidentialTargetFailed',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:312',
      args: [],
    );
  }

  /// `The proxy returned an invalid protocol response. Check the protocol and port.`
  String get domainResidentialProtocolError {
    return Intl.message(
      'The proxy returned an invalid protocol response. Check the protocol and port.',
      name: 'domainResidentialProtocolError',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:313',
      args: [],
    );
  }

  /// `This check supports SOCKS5 and HTTP Basic. Use the core node test for other protocols.`
  String get domainResidentialUnsupported {
    return Intl.message(
      'This check supports SOCKS5 and HTTP Basic. Use the core node test for other protocols.',
      name: 'domainResidentialUnsupported',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:315',
      args: [],
    );
  }

  /// `The check was cancelled.`
  String get domainProbeCancelled {
    return Intl.message(
      'The check was cancelled.',
      name: 'domainProbeCancelled',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:316, lib/models/chain_retry.dart:160, lib/services/chain_probe_service.dart:372',
      args: [],
    );
  }

  /// `Invalid address, port, or credentials. SOCKS5 usernames and passwords must each contain 1–255 UTF-8 bytes.`
  String get domainResidentialInvalidInput {
    return Intl.message(
      'Invalid address, port, or credentials. SOCKS5 usernames and passwords must each contain 1–255 UTF-8 bytes.',
      name: 'domainResidentialInvalidInput',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:318',
      args: [],
    );
  }

  /// `The exit IP service returned an invalid response. Try again later.`
  String get domainResidentialInvalidResponse {
    return Intl.message(
      'The exit IP service returned an invalid response. Try again later.',
      name: 'domainResidentialInvalidResponse',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:319',
      args: [],
    );
  }

  /// `TLS handshake or certificate verification failed.`
  String get domainResidentialCertificateError {
    return Intl.message(
      'TLS handshake or certificate verification failed.',
      name: 'domainResidentialCertificateError',
      desc: 'Fluxora UI: lib/services/residential_ip_check_service.dart:320',
      args: [],
    );
  }

  /// `The proxy chain contains a dependency cycle: {details}`
  String domainProxyCycle(Object details) {
    return Intl.message(
      'The proxy chain contains a dependency cycle: $details',
      name: 'domainProxyCycle',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:189, lib/models/chain_proxy.dart:806',
      args: [details],
    );
  }

  /// `Policy group {name} has a static exclusion filter. Use it as the entry group.`
  String domainGroupStaticFilter(Object name) {
    return Intl.message(
      'Policy group $name has a static exclusion filter. Use it as the entry group.',
      name: 'domainGroupStaticFilter',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:206',
      args: [name],
    );
  }

  /// `Proxy provider not found: {name}`
  String domainProviderMissing(Object name) {
    return Intl.message(
      'Proxy provider not found: $name',
      name: 'domainProviderMissing',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:242',
      args: [name],
    );
  }

  /// `Proxy node not found: {name}`
  String domainNodeMissing(Object name) {
    return Intl.message(
      'Proxy node not found: $name',
      name: 'domainNodeMissing',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:278, lib/models/chain_proxy.dart:1227, lib/models/chain_proxy.dart:1268',
      args: [name],
    );
  }

  /// `A relay or exit node in the chain is missing.`
  String get domainChainNodeMissing {
    return Intl.message(
      'A relay or exit node in the chain is missing.',
      name: 'domainChainNodeMissing',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1231',
      args: [],
    );
  }

  /// `The entry node list is empty. Automatic fallback to a direct connection is not allowed.`
  String get domainNoEntryDirectFallback {
    return Intl.message(
      'The entry node list is empty. Automatic fallback to a direct connection is not allowed.',
      name: 'domainNoEntryDirectFallback',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1431',
      args: [],
    );
  }

  /// `The entry node {entry} for exit node {exit} is missing.`
  String domainLandingEntryMissing(Object entry, Object exit) {
    return Intl.message(
      'The entry node $entry for exit node $exit is missing.',
      name: 'domainLandingEntryMissing',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1635',
      args: [entry, exit],
    );
  }

  /// `Two-hop mode`
  String get domainTwoHop {
    return Intl.message(
      'Two-hop mode',
      name: 'domainTwoHop',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:557',
      args: [],
    );
  }

  /// `Three-hop mode`
  String get domainThreeHop {
    return Intl.message(
      'Three-hop mode',
      name: 'domainThreeHop',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:558',
      args: [],
    );
  }

  /// `The chain topology is valid.`
  String get domainTopologyValid {
    return Intl.message(
      'The chain topology is valid.',
      name: 'domainTopologyValid',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:593',
      args: [],
    );
  }

  /// `Select the node for {role}.`
  String domainHopRequired(Object role) {
    return Intl.message(
      'Select the node for $role.',
      name: 'domainHopRequired',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:645, lib/models/chain_proxy.dart:654, lib/models/chain_proxy.dart:655, lib/models/chain_proxy.dart:663',
      args: [role],
    );
  }

  /// `Hop {hop} cannot use a reserved system or chain group name: {node}`
  String domainHopReserved(Object hop, Object node) {
    return Intl.message(
      'Hop $hop cannot use a reserved system or chain group name: $node',
      name: 'domainHopReserved',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:680, lib/models/chain_proxy.dart:687, lib/models/chain_proxy.dart:694',
      args: [hop, node],
    );
  }

  /// `Hops {first} and {second} cannot use the same node: {node}`
  String domainHopsDuplicate(Object first, Object node, Object second) {
    return Intl.message(
      'Hops $first and $second cannot use the same node: $node',
      name: 'domainHopsDuplicate',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:703, lib/models/chain_proxy.dart:712, lib/models/chain_proxy.dart:719',
      args: [first, node, second],
    );
  }

  /// `Hop {hop} node {node} is not in the available proxy list.`
  String domainHopUnavailable(Object hop, Object node) {
    return Intl.message(
      'Hop $hop node $node is not in the available proxy list.',
      name: 'domainHopUnavailable',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:731, lib/models/chain_proxy.dart:738, lib/models/chain_proxy.dart:745',
      args: [hop, node],
    );
  }

  /// `Hop 1 (entry / relay)`
  String get domainHop1Entry {
    return Intl.message(
      'Hop 1 (entry / relay)',
      name: 'domainHop1Entry',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:645, lib/services/chain_probe_service.dart:20',
      args: [],
    );
  }

  /// `Hop 2 (relay)`
  String get domainHop2Relay {
    return Intl.message(
      'Hop 2 (relay)',
      name: 'domainHop2Relay',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:654, lib/services/chain_probe_service.dart:21',
      args: [],
    );
  }

  /// `Hop 2 (exit)`
  String get domainHop2Exit {
    return Intl.message(
      'Hop 2 (exit)',
      name: 'domainHop2Exit',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:655, lib/services/chain_probe_service.dart:22',
      args: [],
    );
  }

  /// `Hop 3 (exit)`
  String get domainHop3Exit {
    return Intl.message(
      'Hop 3 (exit)',
      name: 'domainHop3Exit',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:663, lib/services/chain_probe_service.dart:23',
      args: [],
    );
  }

  /// `Final chain exit`
  String get domainFinalExit {
    return Intl.message(
      'Final chain exit',
      name: 'domainFinalExit',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:24',
      args: [],
    );
  }

  /// `Not configured`
  String get domainUnconfigured {
    return Intl.message(
      'Not configured',
      name: 'domainUnconfigured',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:49, lib/services/chain_probe_service.dart:100',
      args: [],
    );
  }

  /// `Observed`
  String get domainObserved {
    return Intl.message(
      'Observed',
      name: 'domainObserved',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:130',
      args: [],
    );
  }

  /// `Not directly observable (internal tunnel transport)`
  String get domainInternalTunnel {
    return Intl.message(
      'Not directly observable (internal tunnel transport)',
      name: 'domainInternalTunnel',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:131',
      args: [],
    );
  }

  /// `Independent extraction is unsupported (a separate loopback probe is required)`
  String get domainIndependentProbeRequired {
    return Intl.message(
      'Independent extraction is unsupported (a separate loopback probe is required)',
      name: 'domainIndependentProbeRequired',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:132',
      args: [],
    );
  }

  /// `Entry node`
  String get domainEntryRole {
    return Intl.message(
      'Entry node',
      name: 'domainEntryRole',
      desc: 'Fluxora UI: lib/models/chain_fallback_pool.dart:23',
      args: [],
    );
  }

  /// `Relay node`
  String get domainRelayRole {
    return Intl.message(
      'Relay node',
      name: 'domainRelayRole',
      desc: 'Fluxora UI: lib/models/chain_fallback_pool.dart:24',
      args: [],
    );
  }

  /// `Exit node`
  String get domainExitRole {
    return Intl.message(
      'Exit node',
      name: 'domainExitRole',
      desc: 'Fluxora UI: lib/models/chain_fallback_pool.dart:25',
      args: [],
    );
  }

  /// `Checking ({attempt}/{total})…`
  String domainRetryAttempt(Object attempt, Object total) {
    return Intl.message(
      'Checking ($attempt/$total)…',
      name: 'domainRetryAttempt',
      desc: 'Fluxora UI: lib/models/chain_retry.dart:155',
      args: [attempt, total],
    );
  }

  /// `Network instability. Retrying in {seconds} s ({attempt}/{total})…`
  String domainRetryWait(Object attempt, Object seconds, Object total) {
    return Intl.message(
      'Network instability. Retrying in $seconds s ($attempt/$total)…',
      name: 'domainRetryWait',
      desc: 'Fluxora UI: lib/models/chain_retry.dart:157',
      args: [attempt, seconds, total],
    );
  }

  /// `The check failed after {attempts} attempts.`
  String domainRetryFailed(Object attempts) {
    return Intl.message(
      'The check failed after $attempts attempts.',
      name: 'domainRetryFailed',
      desc: 'Fluxora UI: lib/models/chain_retry.dart:159',
      args: [attempts],
    );
  }

  /// `Check completed`
  String get domainProbeCompleted {
    return Intl.message(
      'Check completed',
      name: 'domainProbeCompleted',
      desc: 'Fluxora UI: lib/models/chain_retry.dart:158',
      args: [],
    );
  }

  /// `Basic network and CDN connectivity`
  String get domainTargetCloudflare {
    return Intl.message(
      'Basic network and CDN connectivity',
      name: 'domainTargetCloudflare',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1985',
      args: [],
    );
  }

  /// `Google Search and core services`
  String get domainTargetGoogle {
    return Intl.message(
      'Google Search and core services',
      name: 'domainTargetGoogle',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1986',
      args: [],
    );
  }

  /// `ChatGPT and language model services`
  String get domainTargetOpenai {
    return Intl.message(
      'ChatGPT and language model services',
      name: 'domainTargetOpenai',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1987',
      args: [],
    );
  }

  /// `Short videos and social media`
  String get domainTargetTiktok {
    return Intl.message(
      'Short videos and social media',
      name: 'domainTargetTiktok',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1988',
      args: [],
    );
  }

  /// `International shopping and payments`
  String get domainTargetAmazon {
    return Intl.message(
      'International shopping and payments',
      name: 'domainTargetAmazon',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1989',
      args: [],
    );
  }

  /// `4K streaming and audio/video transport`
  String get domainTargetYoutube {
    return Intl.message(
      '4K streaming and audio/video transport',
      name: 'domainTargetYoutube',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:1990',
      args: [],
    );
  }

  /// `All tested services are reachable.`
  String get domainHealthHealthy {
    return Intl.message(
      'All tested services are reachable.',
      name: 'domainHealthHealthy',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:2043',
      args: [],
    );
  }

  /// `Basic connectivity works; some targets timed out.`
  String get domainHealthLimited {
    return Intl.message(
      'Basic connectivity works; some targets timed out.',
      name: 'domainHealthLimited',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:2044',
      args: [],
    );
  }

  /// `Connection or authentication failed.`
  String get domainHealthUnavailable {
    return Intl.message(
      'Connection or authentication failed.',
      name: 'domainHealthUnavailable',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:2045',
      args: [],
    );
  }

  /// `Checking connectivity to the target services.`
  String get domainHealthChecking {
    return Intl.message(
      'Checking connectivity to the target services.',
      name: 'domainHealthChecking',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:2046',
      args: [],
    );
  }

  /// `Availability has not been checked.`
  String get domainHealthUntested {
    return Intl.message(
      'Availability has not been checked.',
      name: 'domainHealthUntested',
      desc: 'Fluxora UI: lib/models/chain_proxy.dart:2047',
      args: [],
    );
  }

  /// `The chain topology is invalid: {details}`
  String domainProbeTopologyInvalid(Object details) {
    return Intl.message(
      'The chain topology is invalid: $details',
      name: 'domainProbeTopologyInvalid',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:585',
      args: [details],
    );
  }

  /// `The entry forwards later traffic through an encrypted tunnel. Its exit traffic is not decrypted or observed here.`
  String get domainEntryIpHidden {
    return Intl.message(
      'The entry forwards later traffic through an encrypted tunnel. Its exit traffic is not decrypted or observed here.',
      name: 'domainEntryIpHidden',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:643',
      args: [],
    );
  }

  /// `Relay traffic stays inside the tunnel, so its exit IP cannot be observed separately.`
  String get domainRelayIpHidden {
    return Intl.message(
      'Relay traffic stays inside the tunnel, so its exit IP cannot be observed separately.',
      name: 'domainRelayIpHidden',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:644',
      args: [],
    );
  }

  /// `This is the last hop. See the final chain exit observation below for its public IP.`
  String get domainExitIpSeeFinal {
    return Intl.message(
      'This is the last hop. See the final chain exit observation below for its public IP.',
      name: 'domainExitIpSeeFinal',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:658',
      args: [],
    );
  }

  /// `Checking entry node connectivity…`
  String get domainCheckEntry {
    return Intl.message(
      'Checking entry node connectivity…',
      name: 'domainCheckEntry',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:645',
      args: [],
    );
  }

  /// `Waiting for upstream checks…`
  String get domainWaitUpstream {
    return Intl.message(
      'Waiting for upstream checks…',
      name: 'domainWaitUpstream',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:645, lib/services/chain_probe_service.dart:659',
      args: [],
    );
  }

  /// `Node {node} timed out.`
  String domainNodeTimeout(Object node) {
    return Intl.message(
      'Node $node timed out.',
      name: 'domainNodeTimeout',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:708, lib/services/chain_probe_service.dart:725, lib/services/chain_probe_service.dart:820, lib/services/chain_probe_service.dart:838, lib/services/chain_probe_service.dart:979, lib/services/chain_probe_service.dart:982, lib/services/chain_probe_service.dart:1005, lib/services/chain_probe_service.dart:1008, lib/services/chain_probe_service.dart:1118, lib/services/chain_probe_service.dart:1132',
      args: [node],
    );
  }

  /// `Node {node} failed to connect or complete its handshake.`
  String domainNodeHandshakeFailed(Object node) {
    return Intl.message(
      'Node $node failed to connect or complete its handshake.',
      name: 'domainNodeHandshakeFailed',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:708, lib/services/chain_probe_service.dart:726, lib/services/chain_probe_service.dart:821, lib/services/chain_probe_service.dart:838, lib/services/chain_probe_service.dart:980, lib/services/chain_probe_service.dart:983, lib/services/chain_probe_service.dart:1006, lib/services/chain_probe_service.dart:1009',
      args: [node],
    );
  }

  /// `Node {node} could not connect or authenticate.`
  String domainNodeAuthFailed(Object node) {
    return Intl.message(
      'Node $node could not connect or authenticate.',
      name: 'domainNodeAuthFailed',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1119, lib/services/chain_probe_service.dart:1133',
      args: [node],
    );
  }

  /// `The entry is reachable.`
  String get domainEntryHealthy {
    return Intl.message(
      'The entry is reachable.',
      name: 'domainEntryHealthy',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:714',
      args: [],
    );
  }

  /// `Check the entry server and your local network connection.`
  String get domainEntryCheckHint {
    return Intl.message(
      'Check the entry server and your local network connection.',
      name: 'domainEntryCheckHint',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:714',
      args: [],
    );
  }

  /// `Hop {hop} failed ({details}), preventing the downstream chain from connecting.`
  String domainHopBlockedChain(Object details, Object hop) {
    return Intl.message(
      'Hop $hop failed ($details), preventing the downstream chain from connecting.',
      name: 'domainHopBlockedChain',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:725, lib/services/chain_probe_service.dart:726, lib/services/chain_probe_service.dart:838, lib/services/chain_probe_service.dart:1008, lib/services/chain_probe_service.dart:1009, lib/services/chain_probe_service.dart:1132, lib/services/chain_probe_service.dart:1133',
      args: [details, hop],
    );
  }

  /// `This hop cannot connect because upstream hop {hop} failed.`
  String domainUpstreamInterrupted(Object hop) {
    return Intl.message(
      'This hop cannot connect because upstream hop $hop failed.',
      name: 'domainUpstreamInterrupted',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:732, lib/services/chain_probe_service.dart:844',
      args: [hop],
    );
  }

  /// `Restore connectivity at hop {hop} first.`
  String domainFixUpstream(Object hop) {
    return Intl.message(
      'Restore connectivity at hop $hop first.',
      name: 'domainFixUpstream',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:734, lib/services/chain_probe_service.dart:846',
      args: [hop],
    );
  }

  /// `An upstream hop failed, so an end-to-end connection cannot be established.`
  String get domainUpstreamFailed {
    return Intl.message(
      'An upstream hop failed, so an end-to-end connection cannot be established.',
      name: 'domainUpstreamFailed',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:751, lib/services/chain_probe_service.dart:861',
      args: [],
    );
  }

  /// `The relay is reachable.`
  String get domainRelayHealthy {
    return Intl.message(
      'The relay is reachable.',
      name: 'domainRelayHealthy',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:827, lib/services/chain_probe_service.dart:994',
      args: [],
    );
  }

  /// `Check the relay node and its configuration, or select another relay.`
  String get domainRelayCheckHint {
    return Intl.message(
      'Check the relay node and its configuration, or select another relay.',
      name: 'domainRelayCheckHint',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:827, lib/services/chain_probe_service.dart:996',
      args: [],
    );
  }

  /// `Checking relay connectivity…`
  String get domainCheckRelay {
    return Intl.message(
      'Checking relay connectivity…',
      name: 'domainCheckRelay',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:902',
      args: [],
    );
  }

  /// `Checking exit node connectivity…`
  String get domainCheckExit {
    return Intl.message(
      'Checking exit node connectivity…',
      name: 'domainCheckExit',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:903, lib/services/chain_probe_service.dart:1067',
      args: [],
    );
  }

  /// `No exit node is configured. The chain is reachable up to the relay.`
  String get domainNoExitRelayWorks {
    return Intl.message(
      'No exit node is configured. The chain is reachable up to the relay.',
      name: 'domainNoExitRelayWorks',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:927',
      args: [],
    );
  }

  /// `No exit node is configured.`
  String get domainNoExit {
    return Intl.message(
      'No exit node is configured.',
      name: 'domainNoExit',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:927, lib/services/chain_probe_service.dart:938',
      args: [],
    );
  }

  /// `The exit is reachable.`
  String get domainExitHealthy {
    return Intl.message(
      'The exit is reachable.',
      name: 'domainExitHealthy',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:994, lib/services/chain_probe_service.dart:1125',
      args: [],
    );
  }

  /// `Check the exit node and account credentials, or select another exit.`
  String get domainExitCheckHint {
    return Intl.message(
      'Check the exit node and account credentials, or select another exit.',
      name: 'domainExitCheckHint',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:997, lib/services/chain_probe_service.dart:1125',
      args: [],
    );
  }

  /// `The exit node failed; the chain cannot reach the internet.`
  String get domainExitFailed {
    return Intl.message(
      'The exit node failed; the chain cannot reach the internet.',
      name: 'domainExitFailed',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1024, lib/services/chain_probe_service.dart:1146',
      args: [],
    );
  }

  /// `The public IP service returned no valid data.`
  String get domainIpNoData {
    return Intl.message(
      'The public IP service returned no valid data.',
      name: 'domainIpNoData',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1211',
      args: [],
    );
  }

  /// `The public exit IP was observed through the complete chain tunnel.`
  String get domainIpObserved {
    return Intl.message(
      'The public exit IP was observed through the complete chain tunnel.',
      name: 'domainIpObserved',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1250',
      args: [],
    );
  }

  /// `The chain transport works, but the public IP service timed out or is unavailable: {details}`
  String domainIpUnavailableTransportOk(Object details) {
    return Intl.message(
      'The chain transport works, but the public IP service timed out or is unavailable: $details',
      name: 'domainIpUnavailableTransportOk',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1255',
      args: [details],
    );
  }

  /// `The chain transport works, but the public IP source did not return valid data.`
  String get domainIpUnavailableReason {
    return Intl.message(
      'The chain transport works, but the public IP source did not return valid data.',
      name: 'domainIpUnavailableReason',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1259',
      args: [],
    );
  }

  /// `The public IP was not probed.`
  String get domainIpNotProbed {
    return Intl.message(
      'The public IP was not probed.',
      name: 'domainIpNotProbed',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1267',
      args: [],
    );
  }

  /// `The chain was interrupted before all hops connected.`
  String get domainChainInterrupted {
    return Intl.message(
      'The chain was interrupted before all hops connected.',
      name: 'domainChainInterrupted',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1272',
      args: [],
    );
  }

  /// `The chain is interrupted; the exit IP cannot be probed.`
  String get domainIpBlockedByChain {
    return Intl.message(
      'The chain is interrupted; the exit IP cannot be probed.',
      name: 'domainIpBlockedByChain',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1276',
      args: [],
    );
  }

  /// `The whole chain is ready.`
  String get domainChainHealthy {
    return Intl.message(
      'The whole chain is ready.',
      name: 'domainChainHealthy',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1295',
      args: [],
    );
  }

  /// `Proxy transport works. To view the public IP, check access to the IP lookup service.`
  String get domainTransportOkHint {
    return Intl.message(
      'Proxy transport works. To view the public IP, check access to the IP lookup service.',
      name: 'domainTransportOkHint',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1297',
      args: [],
    );
  }

  /// `Check the affected nodes using the troubleshooting hints for each hop.`
  String get domainCheckFailedHopsHint {
    return Intl.message(
      'Check the affected nodes using the troubleshooting hints for each hop.',
      name: 'domainCheckFailedHopsHint',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:1298',
      args: [],
    );
  }

  /// `Unavailable`
  String get domainUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'domainUnavailable',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:47, lib/services/chain_probe_service.dart:98',
      args: [],
    );
  }

  /// `Warning`
  String get domainWarning {
    return Intl.message(
      'Warning',
      name: 'domainWarning',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:94',
      args: [],
    );
  }

  /// `Cancelled`
  String get domainCancelled {
    return Intl.message(
      'Cancelled',
      name: 'domainCancelled',
      desc: 'Fluxora UI: lib/services/chain_probe_service.dart:48, lib/services/chain_probe_service.dart:99',
      args: [],
    );
  }

  /// `Connect to WARP directly from the current network, without an entry proxy.`
  String get domainWarpDirectHint {
    return Intl.message(
      'Connect to WARP directly from the current network, without an entry proxy.',
      name: 'domainWarpDirectHint',
      desc: 'Fluxora UI: lib/models/warp_config.dart:44',
      args: [],
    );
  }

  /// `A generated WARP name conflicts with the existing configuration.`
  String get domainWarpNameConflict {
    return Intl.message(
      'A generated WARP name conflicts with the existing configuration.',
      name: 'domainWarpNameConflict',
      desc: 'Fluxora UI: lib/models/warp_config.dart:587',
      args: [],
    );
  }

  /// `WARP entry node {node} is missing or creates a cycle.`
  String domainWarpEntryInvalid(Object node) {
    return Intl.message(
      'WARP entry node $node is missing or creates a cycle.',
      name: 'domainWarpEntryInvalid',
      desc: 'Fluxora UI: lib/models/warp_config.dart:681',
      args: [node],
    );
  }

  /// `The WARP entry node list is empty.`
  String get domainWarpEntryEmpty {
    return Intl.message(
      'The WARP entry node list is empty.',
      name: 'domainWarpEntryEmpty',
      desc: 'Fluxora UI: lib/models/warp_config.dart:687',
      args: [],
    );
  }

  /// `Cloudflare registration failed (HTTP {status}).`
  String domainWarpRegistrationHttp(Object status) {
    return Intl.message(
      'Cloudflare registration failed (HTTP $status).',
      name: 'domainWarpRegistrationHttp',
      desc: 'Fluxora UI: lib/manager/warp_manager.dart:355',
      args: [status],
    );
  }

  /// `Google is reachable.`
  String get domainGoogleConnected {
    return Intl.message(
      'Google is reachable.',
      name: 'domainGoogleConnected',
      desc: 'Fluxora UI: lib/models/warp_config.dart:863',
      args: [],
    );
  }

  /// `Google returned a redirect.`
  String get domainGoogleRedirect {
    return Intl.message(
      'Google returned a redirect.',
      name: 'domainGoogleRedirect',
      desc: 'Fluxora UI: lib/models/warp_config.dart:864',
      args: [],
    );
  }

  /// `Google returned a regional redirect.`
  String get domainGoogleRegionalRedirect {
    return Intl.message(
      'Google returned a regional redirect.',
      name: 'domainGoogleRegionalRedirect',
      desc: 'Fluxora UI: lib/models/warp_config.dart:865',
      args: [],
    );
  }

  /// `Google connectivity check failed: {details}`
  String domainGoogleCheckFailed(Object details) {
    return Intl.message(
      'Google connectivity check failed: $details',
      name: 'domainGoogleCheckFailed',
      desc: 'Fluxora UI: lib/models/warp_config.dart:867',
      args: [details],
    );
  }

  /// `Insufficient data for correlation`
  String get domainInsightInsufficient {
    return Intl.message(
      'Insufficient data for correlation',
      name: 'domainInsightInsufficient',
      desc: 'Fluxora UI: lib/models/chain_insight.dart:66',
      args: [],
    );
  }

  /// `Critical latency spike and failure burst detected.`
  String get domainInsightBoth {
    return Intl.message(
      'Critical latency spike and failure burst detected.',
      name: 'domainInsightBoth',
      desc: 'Fluxora UI: lib/models/chain_insight.dart:148',
      args: [],
    );
  }

  /// `Sudden latency degradation detected.`
  String get domainInsightLatency {
    return Intl.message(
      'Sudden latency degradation detected.',
      name: 'domainInsightLatency',
      desc: 'Fluxora UI: lib/models/chain_insight.dart:150',
      args: [],
    );
  }

  /// `Sudden burst of failures detected.`
  String get domainInsightFailures {
    return Intl.message(
      'Sudden burst of failures detected.',
      name: 'domainInsightFailures',
      desc: 'Fluxora UI: lib/models/chain_insight.dart:152',
      args: [],
    );
  }

  /// `No strong failure correlations found.`
  String get domainInsightNoCorrelation {
    return Intl.message(
      'No strong failure correlations found.',
      name: 'domainInsightNoCorrelation',
      desc: 'Fluxora UI: lib/models/chain_insight.dart:173',
      args: [],
    );
  }

  /// `Failures are highly correlated with {role}: {node}`
  String domainInsightNodeCorrelation(Object node, Object role) {
    return Intl.message(
      'Failures are highly correlated with $role: $node',
      name: 'domainInsightNodeCorrelation',
      desc: 'Fluxora UI: lib/models/chain_insight.dart:193',
      args: [node, role],
    );
  }

  /// `Pause Chain Proxy`
  String get domainDecisionPause {
    return Intl.message(
      'Pause Chain Proxy',
      name: 'domainDecisionPause',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:49, lib/models/chain_decision.dart:51',
      args: [],
    );
  }

  /// `The chain is experiencing critical instability. Consider pausing it to restore basic connectivity.`
  String get domainDecisionPauseHint {
    return Intl.message(
      'The chain is experiencing critical instability. Consider pausing it to restore basic connectivity.',
      name: 'domainDecisionPauseHint',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:51',
      args: [],
    );
  }

  /// `Replace entry node`
  String get domainDecisionReplaceEntry {
    return Intl.message(
      'Replace entry node',
      name: 'domainDecisionReplaceEntry',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:74',
      args: [],
    );
  }

  /// `Replace relay node`
  String get domainDecisionReplaceRelay {
    return Intl.message(
      'Replace relay node',
      name: 'domainDecisionReplaceRelay',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:75',
      args: [],
    );
  }

  /// `Replace exit node`
  String get domainDecisionReplaceExit {
    return Intl.message(
      'Replace exit node',
      name: 'domainDecisionReplaceExit',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:76',
      args: [],
    );
  }

  /// `Node {node} is associated with a failure rate above 60% in its recent events.`
  String domainDecisionNodeHint(Object node) {
    return Intl.message(
      'Node $node is associated with a failure rate above 60% in its recent events.',
      name: 'domainDecisionNodeHint',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:78',
      args: [node],
    );
  }

  /// `Monitor Closely`
  String get domainDecisionMonitor {
    return Intl.message(
      'Monitor Closely',
      name: 'domainDecisionMonitor',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:91, lib/models/chain_decision.dart:93',
      args: [],
    );
  }

  /// `The chain has latency spikes or scattered failures. No single affected node has been identified.`
  String get domainDecisionMonitorHint {
    return Intl.message(
      'The chain has latency spikes or scattered failures. No single affected node has been identified.',
      name: 'domainDecisionMonitorHint',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:93',
      args: [],
    );
  }

  /// `System Optimal`
  String get domainDecisionOptimal {
    return Intl.message(
      'System Optimal',
      name: 'domainDecisionOptimal',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:103, lib/models/chain_decision.dart:104',
      args: [],
    );
  }

  /// `The chain proxy is operating smoothly.`
  String get domainDecisionOptimalHint {
    return Intl.message(
      'The chain proxy is operating smoothly.',
      name: 'domainDecisionOptimalHint',
      desc: 'Fluxora UI: lib/models/chain_decision.dart:104',
      args: [],
    );
  }

  /// `Hong Kong`
  String get domainColoHkg {
    return Intl.message(
      'Hong Kong',
      name: 'domainColoHkg',
      desc: 'Fluxora UI: lib/models/warp_config.dart:892',
      args: [],
    );
  }

  /// `Taipei, Taiwan`
  String get domainColoTpe {
    return Intl.message(
      'Taipei, Taiwan',
      name: 'domainColoTpe',
      desc: 'Fluxora UI: lib/models/warp_config.dart:893',
      args: [],
    );
  }

  /// `Tokyo Narita, Japan`
  String get domainColoNrt {
    return Intl.message(
      'Tokyo Narita, Japan',
      name: 'domainColoNrt',
      desc: 'Fluxora UI: lib/models/warp_config.dart:894',
      args: [],
    );
  }

  /// `Tokyo Haneda, Japan`
  String get domainColoHnd {
    return Intl.message(
      'Tokyo Haneda, Japan',
      name: 'domainColoHnd',
      desc: 'Fluxora UI: lib/models/warp_config.dart:895',
      args: [],
    );
  }

  /// `Osaka, Japan`
  String get domainColoKix {
    return Intl.message(
      'Osaka, Japan',
      name: 'domainColoKix',
      desc: 'Fluxora UI: lib/models/warp_config.dart:896',
      args: [],
    );
  }

  /// `Seoul Incheon, South Korea`
  String get domainColoIcn {
    return Intl.message(
      'Seoul Incheon, South Korea',
      name: 'domainColoIcn',
      desc: 'Fluxora UI: lib/models/warp_config.dart:897',
      args: [],
    );
  }

  /// `Singapore`
  String get domainColoSin {
    return Intl.message(
      'Singapore',
      name: 'domainColoSin',
      desc: 'Fluxora UI: lib/models/warp_config.dart:898',
      args: [],
    );
  }

  /// `Bangkok, Thailand`
  String get domainColoBkk {
    return Intl.message(
      'Bangkok, Thailand',
      name: 'domainColoBkk',
      desc: 'Fluxora UI: lib/models/warp_config.dart:899',
      args: [],
    );
  }

  /// `Kuala Lumpur, Malaysia`
  String get domainColoKul {
    return Intl.message(
      'Kuala Lumpur, Malaysia',
      name: 'domainColoKul',
      desc: 'Fluxora UI: lib/models/warp_config.dart:900',
      args: [],
    );
  }

  /// `San Jose, United States`
  String get domainColoSjc {
    return Intl.message(
      'San Jose, United States',
      name: 'domainColoSjc',
      desc: 'Fluxora UI: lib/models/warp_config.dart:901',
      args: [],
    );
  }

  /// `Los Angeles, United States`
  String get domainColoLax {
    return Intl.message(
      'Los Angeles, United States',
      name: 'domainColoLax',
      desc: 'Fluxora UI: lib/models/warp_config.dart:902',
      args: [],
    );
  }

  /// `San Francisco, United States`
  String get domainColoSfo {
    return Intl.message(
      'San Francisco, United States',
      name: 'domainColoSfo',
      desc: 'Fluxora UI: lib/models/warp_config.dart:903',
      args: [],
    );
  }

  /// `Seattle, United States`
  String get domainColoSea {
    return Intl.message(
      'Seattle, United States',
      name: 'domainColoSea',
      desc: 'Fluxora UI: lib/models/warp_config.dart:904',
      args: [],
    );
  }

  /// `Chicago, United States`
  String get domainColoOrd {
    return Intl.message(
      'Chicago, United States',
      name: 'domainColoOrd',
      desc: 'Fluxora UI: lib/models/warp_config.dart:905',
      args: [],
    );
  }

  /// `Dallas, United States`
  String get domainColoDfw {
    return Intl.message(
      'Dallas, United States',
      name: 'domainColoDfw',
      desc: 'Fluxora UI: lib/models/warp_config.dart:906',
      args: [],
    );
  }

  /// `New York, United States`
  String get domainColoJfk {
    return Intl.message(
      'New York, United States',
      name: 'domainColoJfk',
      desc: 'Fluxora UI: lib/models/warp_config.dart:907',
      args: [],
    );
  }

  /// `Washington, United States`
  String get domainColoIad {
    return Intl.message(
      'Washington, United States',
      name: 'domainColoIad',
      desc: 'Fluxora UI: lib/models/warp_config.dart:908',
      args: [],
    );
  }

  /// `Frankfurt, Germany`
  String get domainColoFra {
    return Intl.message(
      'Frankfurt, Germany',
      name: 'domainColoFra',
      desc: 'Fluxora UI: lib/models/warp_config.dart:909',
      args: [],
    );
  }

  /// `London, United Kingdom`
  String get domainColoLhr {
    return Intl.message(
      'London, United Kingdom',
      name: 'domainColoLhr',
      desc: 'Fluxora UI: lib/models/warp_config.dart:910',
      args: [],
    );
  }

  /// `Amsterdam, Netherlands`
  String get domainColoAms {
    return Intl.message(
      'Amsterdam, Netherlands',
      name: 'domainColoAms',
      desc: 'Fluxora UI: lib/models/warp_config.dart:911',
      args: [],
    );
  }

  /// `Paris, France`
  String get domainColoCdg {
    return Intl.message(
      'Paris, France',
      name: 'domainColoCdg',
      desc: 'Fluxora UI: lib/models/warp_config.dart:912',
      args: [],
    );
  }

  /// `Sydney, Australia`
  String get domainColoSyd {
    return Intl.message(
      'Sydney, Australia',
      name: 'domainColoSyd',
      desc: 'Fluxora UI: lib/models/warp_config.dart:913',
      args: [],
    );
  }

  /// `Melbourne, Australia`
  String get domainColoMel {
    return Intl.message(
      'Melbourne, Australia',
      name: 'domainColoMel',
      desc: 'Fluxora UI: lib/models/warp_config.dart:914',
      args: [],
    );
  }

  /// `Fallback group`
  String get uiFallbackGroup {
    return Intl.message(
      'Fallback group',
      name: 'uiFallbackGroup',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `Automatic latency selection`
  String get uiUrlTestGroup {
    return Intl.message(
      'Automatic latency selection',
      name: 'uiUrlTestGroup',
      desc: 'Fluxora UI: Flutter shared UI / macOS native menu',
      args: [],
    );
  }

  /// `MTU must be between 1280 and 65535`
  String get uiMtuRange {
    return Intl.message(
      'MTU must be between 1280 and 65535',
      name: 'uiMtuRange',
      desc: 'Fluxora UI: lib/views/config/network.dart',
      args: [],
    );
  }

  /// `This backup contains an unsafe path.`
  String get uiErrorBackupUnsafePath {
    return Intl.message(
      'This backup contains an unsafe path.',
      name: 'uiErrorBackupUnsafePath',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup is empty or exceeds 128 MiB.`
  String get uiErrorBackupEmptyOrTooLarge {
    return Intl.message(
      'The backup is empty or exceeds 128 MiB.',
      name: 'uiErrorBackupEmptyOrTooLarge',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup contains an invalid number of entries.`
  String get uiErrorBackupEntryCount {
    return Intl.message(
      'The backup contains an invalid number of entries.',
      name: 'uiErrorBackupEntryCount',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup contains an invalid ZIP entry.`
  String get uiErrorBackupInvalidZipEntry {
    return Intl.message(
      'The backup contains an invalid ZIP entry.',
      name: 'uiErrorBackupInvalidZipEntry',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup contains an ambiguous or unsupported ZIP entry.`
  String get uiErrorBackupAmbiguousEntry {
    return Intl.message(
      'The backup contains an ambiguous or unsupported ZIP entry.',
      name: 'uiErrorBackupAmbiguousEntry',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The expanded backup exceeds the supported size limits.`
  String get uiErrorBackupExpandedLimit {
    return Intl.message(
      'The expanded backup exceeds the supported size limits.',
      name: 'uiErrorBackupExpandedLimit',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `A backup file failed its checksum check.`
  String get uiErrorBackupChecksum {
    return Intl.message(
      'A backup file failed its checksum check.',
      name: 'uiErrorBackupChecksum',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup is missing config.json.`
  String get uiErrorBackupMissingConfig {
    return Intl.message(
      'The backup is missing config.json.',
      name: 'uiErrorBackupMissingConfig',
      desc: 'Fluxora UI: lib/common/backup_archive.dart, lib/controller.dart',
      args: [],
    );
  }

  /// `Backup settings must be a JSON object.`
  String get uiErrorBackupSettingsObject {
    return Intl.message(
      'Backup settings must be a JSON object.',
      name: 'uiErrorBackupSettingsObject',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup format or schema version is not supported.`
  String get uiErrorBackupUnsupportedFormat {
    return Intl.message(
      'The backup format or schema version is not supported.',
      name: 'uiErrorBackupUnsupportedFormat',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup manifest does not match its files.`
  String get uiErrorBackupManifest {
    return Intl.message(
      'The backup manifest does not match its files.',
      name: 'uiErrorBackupManifest',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `Backup integrity verification failed.`
  String get uiErrorBackupIntegrity {
    return Intl.message(
      'Backup integrity verification failed.',
      name: 'uiErrorBackupIntegrity',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `{feature} metadata is invalid.`
  String uiErrorBackupMetadata(Object feature) {
    return Intl.message(
      '$feature metadata is invalid.',
      name: 'uiErrorBackupMetadata',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [feature],
    );
  }

  /// `{feature} identity is invalid or duplicated.`
  String uiErrorBackupIdentity(Object feature) {
    return Intl.message(
      '$feature identity is invalid or duplicated.',
      name: 'uiErrorBackupIdentity',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [feature],
    );
  }

  /// `A profile has more than one body.`
  String get uiErrorBackupMultipleProfiles {
    return Intl.message(
      'A profile has more than one body.',
      name: 'uiErrorBackupMultipleProfiles',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup script list is invalid.`
  String get uiErrorBackupInvalidScriptList {
    return Intl.message(
      'The backup script list is invalid.',
      name: 'uiErrorBackupInvalidScriptList',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The backup is damaged or has an invalid structure.`
  String get uiErrorBackupDamaged {
    return Intl.message(
      'The backup is damaged or has an invalid structure.',
      name: 'uiErrorBackupDamaged',
      desc: 'Fluxora UI: lib/common/backup_archive.dart, lib/controller.dart',
      args: [],
    );
  }

  /// `A backup entry exceeds its declared size.`
  String get uiErrorBackupEntrySize {
    return Intl.message(
      'A backup entry exceeds its declared size.',
      name: 'uiErrorBackupEntrySize',
      desc: 'Fluxora UI: lib/common/backup_archive.dart',
      args: [],
    );
  }

  /// `The restore path leaves the data directory.`
  String get uiErrorRestoreOutsideRoot {
    return Intl.message(
      'The restore path leaves the data directory.',
      name: 'uiErrorRestoreOutsideRoot',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `The restore destination contains a symbolic link.`
  String get uiErrorRestoreSymbolicLink {
    return Intl.message(
      'The restore destination contains a symbolic link.',
      name: 'uiErrorRestoreSymbolicLink',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `The restore destination contains a redirected path.`
  String get uiErrorRestoreRedirectedPath {
    return Intl.message(
      'The restore destination contains a redirected path.',
      name: 'uiErrorRestoreRedirectedPath',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `The restore destination is not a directory.`
  String get uiErrorRestoreNotDirectory {
    return Intl.message(
      'The restore destination is not a directory.',
      name: 'uiErrorRestoreNotDirectory',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `The local restore snapshot exceeds 256 MiB.`
  String get uiErrorRestoreSnapshotLimit {
    return Intl.message(
      'The local restore snapshot exceeds 256 MiB.',
      name: 'uiErrorRestoreSnapshotLimit',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `Restore failed and rollback could not finish. A recovery snapshot was kept in the data directory.`
  String get uiErrorRestoreRollbackIncomplete {
    return Intl.message(
      'Restore failed and rollback could not finish. A recovery snapshot was kept in the data directory.',
      name: 'uiErrorRestoreRollbackIncomplete',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `Restore failed. Previous files and settings were restored.`
  String get uiErrorRestoreRolledBack {
    return Intl.message(
      'Restore failed. Previous files and settings were restored.',
      name: 'uiErrorRestoreRolledBack',
      desc: 'Fluxora UI: lib/common/backup_transaction.dart',
      args: [],
    );
  }

  /// `Backup contents exceed the supported size limit.`
  String get uiErrorBackupContentsLimit {
    return Intl.message(
      'Backup contents exceed the supported size limit.',
      name: 'uiErrorBackupContentsLimit',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `{item} exceeds the {limit} limit.`
  String uiErrorBackupItemLimit(Object item, Object limit) {
    return Intl.message(
      '$item exceeds the $limit limit.',
      name: 'uiErrorBackupItemLimit',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [item, limit],
    );
  }

  /// `The backup exceeds the {limit} limit.`
  String uiErrorBackupLimit(Object limit) {
    return Intl.message(
      'The backup exceeds the $limit limit.',
      name: 'uiErrorBackupLimit',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [limit],
    );
  }

  /// `A reliable restore preview could not be prepared. Check the backup format and local storage.`
  String get uiErrorRestorePreviewFailed {
    return Intl.message(
      'A reliable restore preview could not be prepared. Check the backup format and local storage.',
      name: 'uiErrorRestorePreviewFailed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Settings changed while the preview was open. Preview the backup again.`
  String get uiErrorRestorePreviewStale {
    return Intl.message(
      'Settings changed while the preview was open. Preview the backup again.',
      name: 'uiErrorRestorePreviewStale',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `The backup is incomplete or contains invalid references. Nothing was restored.`
  String get uiErrorBackupIncomplete {
    return Intl.message(
      'The backup is incomplete or contains invalid references. Nothing was restored.',
      name: 'uiErrorBackupIncomplete',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Backup restore failed. Unverified technical details are hidden.`
  String get uiErrorRestoreFailed {
    return Intl.message(
      'Backup restore failed. Unverified technical details are hidden.',
      name: 'uiErrorRestoreFailed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `A required script body is missing.`
  String get uiErrorBackupRequiredScript {
    return Intl.message(
      'A required script body is missing.',
      name: 'uiErrorBackupRequiredScript',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Restored settings could not be saved.`
  String get uiErrorRestoreSaveFailed {
    return Intl.message(
      'Restored settings could not be saved.',
      name: 'uiErrorRestoreSaveFailed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `The rollback state could not be saved.`
  String get uiErrorRollbackSaveFailed {
    return Intl.message(
      'The rollback state could not be saved.',
      name: 'uiErrorRollbackSaveFailed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Legacy backup database metadata could not be read.`
  String get uiErrorLegacyBackupMetadata {
    return Intl.message(
      'Legacy backup database metadata could not be read.',
      name: 'uiErrorLegacyBackupMetadata',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `The legacy backup is missing a required profile.`
  String get uiErrorLegacyBackupMissingProfile {
    return Intl.message(
      'The legacy backup is missing a required profile.',
      name: 'uiErrorLegacyBackupMissingProfile',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Android Private DNS is unavailable. Reconnect the network and retry while keeping Private DNS enabled.`
  String get uiErrorPrivateDnsUnavailable {
    return Intl.message(
      'Android Private DNS is unavailable. Reconnect the network and retry while keeping Private DNS enabled.',
      name: 'uiErrorPrivateDnsUnavailable',
      desc: 'Fluxora UI: lib/common/utils.dart',
      args: [],
    );
  }

  /// `The core configuration was not applied.`
  String get uiErrorCoreConfigNotApplied {
    return Intl.message(
      'The core configuration was not applied.',
      name: 'uiErrorCoreConfigNotApplied',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Core proxy groups are unavailable.`
  String get uiErrorCoreGroupsUnavailable {
    return Intl.message(
      'Core proxy groups are unavailable.',
      name: 'uiErrorCoreGroupsUnavailable',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `Android did not confirm that the VPN service stopped.`
  String get uiErrorAndroidStopUnconfirmed {
    return Intl.message(
      'Android did not confirm that the VPN service stopped.',
      name: 'uiErrorAndroidStopUnconfirmed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `The core did not acknowledge initialization.`
  String get uiErrorCoreInitUnconfirmed {
    return Intl.message(
      'The core did not acknowledge initialization.',
      name: 'uiErrorCoreInitUnconfirmed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `The core did not acknowledge state synchronization.`
  String get uiErrorCoreSyncUnconfirmed {
    return Intl.message(
      'The core did not acknowledge state synchronization.',
      name: 'uiErrorCoreSyncUnconfirmed',
      desc: 'Fluxora UI: lib/controller.dart',
      args: [],
    );
  }

  /// `The previous core instance has not been confirmed stopped. A new instance was not started.`
  String get uiErrorPreviousCoreRunning {
    return Intl.message(
      'The previous core instance has not been confirmed stopped. A new instance was not started.',
      name: 'uiErrorPreviousCoreRunning',
      desc: 'Fluxora UI: lib/clash/service.dart',
      args: [],
    );
  }

  /// `The core service has already been destroyed.`
  String get uiErrorCoreDestroyed {
    return Intl.message(
      'The core service has already been destroyed.',
      name: 'uiErrorCoreDestroyed',
      desc: 'Fluxora UI: lib/clash/service.dart',
      args: [],
    );
  }

  /// `The core transport is shutting down.`
  String get uiErrorCoreTransportStopping {
    return Intl.message(
      'The core transport is shutting down.',
      name: 'uiErrorCoreTransportStopping',
      desc: 'Fluxora UI: lib/clash/service.dart',
      args: [],
    );
  }

  /// `The core transport is disconnected.`
  String get uiErrorCoreTransportDisconnected {
    return Intl.message(
      'The core transport is disconnected.',
      name: 'uiErrorCoreTransportDisconnected',
      desc: 'Fluxora UI: lib/clash/service.dart',
      args: [],
    );
  }

  /// `The core did not confirm shutdown.`
  String get uiErrorCoreStopUnconfirmed {
    return Intl.message(
      'The core did not confirm shutdown.',
      name: 'uiErrorCoreStopUnconfirmed',
      desc: 'Fluxora UI: lib/clash/service.dart, lib/clash/core.dart',
      args: [],
    );
  }

  /// `The core did not confirm listener shutdown.`
  String get uiErrorCoreListenerStop {
    return Intl.message(
      'The core did not confirm listener shutdown.',
      name: 'uiErrorCoreListenerStop',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `The core did not confirm the configuration update.`
  String get uiErrorCoreConfigUpdate {
    return Intl.message(
      'The core did not confirm the configuration update.',
      name: 'uiErrorCoreConfigUpdate',
      desc: 'Fluxora UI: lib/clash/interface.dart',
      args: [],
    );
  }

  /// `The core did not return the subscription configuration.`
  String get uiErrorCoreSubscriptionRead {
    return Intl.message(
      'The core did not return the subscription configuration.',
      name: 'uiErrorCoreSubscriptionRead',
      desc: 'Fluxora UI: lib/clash/interface.dart',
      args: [],
    );
  }

  /// `The core did not confirm configuration setup.`
  String get uiErrorCoreConfigSetup {
    return Intl.message(
      'The core did not confirm configuration setup.',
      name: 'uiErrorCoreConfigSetup',
      desc: 'Fluxora UI: lib/clash/interface.dart',
      args: [],
    );
  }

  /// `The core did not confirm node selection.`
  String get uiErrorCoreNodeSelection {
    return Intl.message(
      'The core did not confirm node selection.',
      name: 'uiErrorCoreNodeSelection',
      desc: 'Fluxora UI: lib/clash/interface.dart',
      args: [],
    );
  }

  /// `Reading provider nodes timed out.`
  String get uiErrorProviderReadTimeout {
    return Intl.message(
      'Reading provider nodes timed out.',
      name: 'uiErrorProviderReadTimeout',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `The WARP probe timed out.`
  String get uiErrorWarpProbeTimeout {
    return Intl.message(
      'The WARP probe timed out.',
      name: 'uiErrorWarpProbeTimeout',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `The WARP probe is unavailable.`
  String get uiErrorWarpProbeUnavailable {
    return Intl.message(
      'The WARP probe is unavailable.',
      name: 'uiErrorWarpProbeUnavailable',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `The core returned an empty delay response.`
  String get uiErrorDelayEmpty {
    return Intl.message(
      'The core returned an empty delay response.',
      name: 'uiErrorDelayEmpty',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `Start the service before running a speed test.`
  String get uiErrorSpeedTestStartService {
    return Intl.message(
      'Start the service before running a speed test.',
      name: 'uiErrorSpeedTestStartService',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `The speed test is unavailable.`
  String get uiErrorSpeedTestUnavailable {
    return Intl.message(
      'The speed test is unavailable.',
      name: 'uiErrorSpeedTestUnavailable',
      desc: 'Fluxora UI: lib/clash/core.dart',
      args: [],
    );
  }

  /// `The core did not become ready within {milliseconds} ms.`
  String uiErrorCoreReadyTimeout(Object milliseconds) {
    return Intl.message(
      'The core did not become ready within $milliseconds ms.',
      name: 'uiErrorCoreReadyTimeout',
      desc: 'Fluxora UI: lib/clash/service.dart',
      args: [milliseconds],
    );
  }

  /// `Active`
  String get uiConnectionActiveStatus {
    return Intl.message(
      'Active',
      name: 'uiConnectionActiveStatus',
      desc:
          'Fluxora UI: lib/views/connection/item.dart active connection status',
      args: [],
    );
  }

  /// `The request could not be processed.`
  String get tvInvalidRequest {
    return Intl.message(
      'The request could not be processed.',
      name: 'tvInvalidRequest',
      desc: 'Fluxora UI: lib/views/profiles/tv_qr_import_dialog.dart phone-side upload error',
      args: [],
    );
  }

  /// `WebDAV {operation} failed: {details}`
  String uiErrorDavOperation(Object details, Object operation) {
    return Intl.message(
      'WebDAV $operation failed: $details',
      name: 'uiErrorDavOperation',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [details, operation],
    );
  }

  /// `Network connection failed. Check your Internet connection and WebDAV server address.`
  String get uiErrorDavNetwork {
    return Intl.message(
      'Network connection failed. Check your Internet connection and WebDAV server address.',
      name: 'uiErrorDavNetwork',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [],
    );
  }

  /// `Authentication failed. Check your username and password.`
  String get uiErrorDavAuthentication {
    return Intl.message(
      'Authentication failed. Check your username and password.',
      name: 'uiErrorDavAuthentication',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [],
    );
  }

  /// `Access denied. Check your account permissions.`
  String get uiErrorDavPermission {
    return Intl.message(
      'Access denied. Check your account permissions.',
      name: 'uiErrorDavPermission',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [],
    );
  }

  /// `The backup file was not found on the server.`
  String get uiErrorDavMissingBackup {
    return Intl.message(
      'The backup file was not found on the server.',
      name: 'uiErrorDavMissingBackup',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [],
    );
  }

  /// `The operation timed out. Check your network connection or try again later.`
  String get uiErrorDavTimeout {
    return Intl.message(
      'The operation timed out. Check your network connection or try again later.',
      name: 'uiErrorDavTimeout',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [],
    );
  }

  /// `Server storage is full. Free up space on your WebDAV server.`
  String get uiErrorDavStorage {
    return Intl.message(
      'Server storage is full. Free up space on your WebDAV server.',
      name: 'uiErrorDavStorage',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [],
    );
  }

  /// `A new backup could not be confirmed on the server after {attempts} attempts.`
  String uiErrorDavStoreUnconfirmed(Object attempts) {
    return Intl.message(
      'A new backup could not be confirmed on the server after $attempts attempts.',
      name: 'uiErrorDavStoreUnconfirmed',
      desc: 'Fluxora UI: lib/common/dav_client.dart',
      args: [attempts],
    );
  }

  /// `MRS rules are not cached. Connect to the Internet and download MRS in {settings} > {resources}, then retry.`
  String uiErrorMrsNotCached(Object resources, Object settings) {
    return Intl.message(
      'MRS rules are not cached. Connect to the Internet and download MRS in $settings > $resources, then retry.',
      name: 'uiErrorMrsNotCached',
      desc: 'Fluxora UI: lib/common/optional_resources.dart:285, lib/common/localized_error.dart',
      args: [resources, settings],
    );
  }

  /// `Shutting down running {displayName}…`
  String installerShuttingDownRunningApp(String displayName) {
    return Intl.message(
      'Shutting down running $displayName…',
      name: 'installerShuttingDownRunningApp',
      desc: 'Windows installer message; generated from ARB during packaging.',
      args: [displayName],
    );
  }

  /// `This installer cannot upgrade the existing protected Fluxora helper service. Setup stopped before copying files.\n\nExisting service binary:`
  String get installerManagedHelperDetected {
    return Intl.message(
      'This installer cannot upgrade the existing protected Fluxora helper service. Setup stopped before copying files.\n\nExisting service binary:',
      name: 'installerManagedHelperDetected',
      desc: 'Windows installer message; generated from ARB during packaging.',
      args: [],
    );
  }

  /// `Setup stopped because it could not read the existing Fluxora helper service configuration. No files were copied.`
  String get installerHelperStateUnknown {
    return Intl.message(
      'Setup stopped because it could not read the existing Fluxora helper service configuration. No files were copied.',
      name: 'installerHelperStateUnknown',
      desc: 'Windows installer message; generated from ARB during packaging.',
      args: [],
    );
  }

  /// `An older Fluxora helper service is registered against a user-writable directory. That layout is unsafe and this installer will not overwrite it.\n\nNothing was changed. To repair it, run these commands in an administrator prompt, then install again:\n\n    sc stop {helperServiceName}\n    sc delete {helperServiceName}\n\nExisting service binary:`
  String installerLegacyHelperDetected(String helperServiceName) {
    return Intl.message(
      'An older Fluxora helper service is registered against a user-writable directory. That layout is unsafe and this installer will not overwrite it.\n\nNothing was changed. To repair it, run these commands in an administrator prompt, then install again:\n\n    sc stop $helperServiceName\n    sc delete $helperServiceName\n\nExisting service binary:',
      name: 'installerLegacyHelperDetected',
      desc: 'Windows installer message; generated from ARB during packaging.',
      args: [helperServiceName],
    );
  }

  /// `Could not read this source subscription`
  String get uiAggregateSourceUnreadable {
    return Intl.message(
      'Could not read this source subscription',
      name: 'uiAggregateSourceUnreadable',
      desc: 'Shown when aggregate subscription statistics cannot read a source file.',
      args: [],
    );
  }

  /// `Unlimited`
  String get uiUnlimitedTraffic {
    return Intl.message(
      'Unlimited',
      name: 'uiUnlimitedTraffic',
      desc: 'Subscription quota display for an unlimited plan.',
      args: [],
    );
  }

  /// `Ethernet`
  String get uiNetworkEthernet {
    return Intl.message(
      'Ethernet',
      name: 'uiNetworkEthernet',
      desc: '',
      args: [],
    );
  }

  /// `Cellular`
  String get uiNetworkCellular {
    return Intl.message(
      'Cellular',
      name: 'uiNetworkCellular',
      desc: '',
      args: [],
    );
  }

  /// `Could not start: {reason}`
  String uiQuickStartFailed(String reason) {
    return Intl.message(
      'Could not start: $reason',
      name: 'uiQuickStartFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `Private DNS could not be updated. Reconnect and try again; keep Private DNS enabled.`
  String get uiPrivateDnsRefreshFailed {
    return Intl.message(
      'Private DNS could not be updated. Reconnect and try again; keep Private DNS enabled.',
      name: 'uiPrivateDnsRefreshFailed',
      desc: '',
      args: [],
    );
  }

  /// `The Android VPN service is unavailable. Reconnect and try again.`
  String get uiAndroidServiceUnavailable {
    return Intl.message(
      'The Android VPN service is unavailable. Reconnect and try again.',
      name: 'uiAndroidServiceUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `The Android VPN service did not finish initializing.`
  String get uiAndroidServiceInitFailed {
    return Intl.message(
      'The Android VPN service did not finish initializing.',
      name: 'uiAndroidServiceInitFailed',
      desc: '',
      args: [],
    );
  }

  /// `Unable to prepare the core configuration directory.`
  String get uiCoreDirectoryUnavailable {
    return Intl.message(
      'Unable to prepare the core configuration directory.',
      name: 'uiCoreDirectoryUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Script "{name}" has no saved content.`
  String uiScriptContentMissing(String name) {
    return Intl.message(
      'Script "$name" has no saved content.',
      name: 'uiScriptContentMissing',
      desc: '',
      args: [name],
    );
  }

  /// `Do you want to remove all user data?\n\nThis will remove:\n• Configuration files\n• Profiles and subscriptions\n• Settings and preferences\n• Registry entries\n\nThis action cannot be undone.`
  String get installerRemoveUserDataPrompt {
    return Intl.message(
      'Do you want to remove all user data?\n\nThis will remove:\n• Configuration files\n• Profiles and subscriptions\n• Settings and preferences\n• Registry entries\n\nThis action cannot be undone.',
      name: 'installerRemoveUserDataPrompt',
      desc: 'Windows installer message; generated from ARB during packaging.',
      args: [],
    );
  }

  /// `Mesh networking`
  String get meshTitle {
    return Intl.message(
      'Mesh networking',
      name: 'meshTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add mesh node`
  String get meshCreate {
    return Intl.message(
      'Add mesh node',
      name: 'meshCreate',
      desc: '',
      args: [],
    );
  }

  /// `Choose a network for your first local node.`
  String get meshEmpty {
    return Intl.message(
      'Choose a network for your first local node.',
      name: 'meshEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Enable this node`
  String get meshEnabled {
    return Intl.message(
      'Enable this node',
      name: 'meshEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Auth Key (optional)`
  String get meshAuthKey {
    return Intl.message(
      'Auth Key (optional)',
      name: 'meshAuthKey',
      desc: '',
      args: [],
    );
  }

  /// `Control server (HTTPS)`
  String get meshControlUrl {
    return Intl.message(
      'Control server (HTTPS)',
      name: 'meshControlUrl',
      desc: '',
      args: [],
    );
  }

  /// `Advertise tags (optional)`
  String get meshAdvertiseTags {
    return Intl.message(
      'Advertise tags (optional)',
      name: 'meshAdvertiseTags',
      desc: '',
      args: [],
    );
  }

  /// `Use tag:name, one per line or separated by commas.`
  String get meshAdvertiseTagsHint {
    return Intl.message(
      'Use tag:name, one per line or separated by commas.',
      name: 'meshAdvertiseTagsHint',
      desc: '',
      args: [],
    );
  }

  /// `Device name`
  String get meshHostname {
    return Intl.message(
      'Device name',
      name: 'meshHostname',
      desc: '',
      args: [],
    );
  }

  /// `Fixed exit node`
  String get meshExit {
    return Intl.message(
      'Fixed exit node',
      name: 'meshExit',
      desc: '',
      args: [],
    );
  }

  /// `Tailnet only`
  String get meshNoExit {
    return Intl.message('Tailnet only', name: 'meshNoExit', desc: '', args: []);
  }

  /// `Bound policy groups`
  String get meshGroups {
    return Intl.message(
      'Bound policy groups',
      name: 'meshGroups',
      desc: '',
      args: [],
    );
  }

  /// `Upstream proxy`
  String get meshFront {
    return Intl.message(
      'Upstream proxy',
      name: 'meshFront',
      desc: '',
      args: [],
    );
  }

  /// `No upstream proxy`
  String get meshNoFront {
    return Intl.message(
      'No upstream proxy',
      name: 'meshNoFront',
      desc: '',
      args: [],
    );
  }

  /// `Sign in`
  String get meshLogin {
    return Intl.message('Sign in', name: 'meshLogin', desc: '', args: []);
  }

  /// `Sign out`
  String get meshLogout {
    return Intl.message('Sign out', name: 'meshLogout', desc: '', args: []);
  }

  /// `Reset identity`
  String get meshReset {
    return Intl.message(
      'Reset identity',
      name: 'meshReset',
      desc: '',
      args: [],
    );
  }

  /// `Replace this device identity and clear its credentials? You may need to request access again.`
  String get meshConfirmReset {
    return Intl.message(
      'Replace this device identity and clear its credentials? You may need to request access again.',
      name: 'meshConfirmReset',
      desc: '',
      args: [],
    );
  }

  /// `Delete this local node and its bindings?`
  String get meshConfirmDelete {
    return Intl.message(
      'Delete this local node and its bindings?',
      name: 'meshConfirmDelete',
      desc: '',
      args: [],
    );
  }

  /// `Joined does not mean every device is reachable. Your current proxy mode and rules still apply.`
  String get meshScope {
    return Intl.message(
      'Joined does not mean every device is reachable. Your current proxy mode and rules still apply.',
      name: 'meshScope',
      desc: '',
      args: [],
    );
  }

  /// `Start the Fluxora service to connect.`
  String get meshStartService {
    return Intl.message(
      'Start the Fluxora service to connect.',
      name: 'meshStartService',
      desc: '',
      args: [],
    );
  }

  /// `Operation failed. Check the binding, upstream proxy and authentication, then retry.`
  String get meshOperationFailed {
    return Intl.message(
      'Operation failed. Check the binding, upstream proxy and authentication, then retry.',
      name: 'meshOperationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Binding unavailable in the current profile. Edit the subscription or group selection.`
  String get meshBindingInvalid {
    return Intl.message(
      'Binding unavailable in the current profile. Edit the subscription or group selection.',
      name: 'meshBindingInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The operation timed out. You can retry manually.`
  String get meshTimeout {
    return Intl.message(
      'The operation timed out. You can retry manually.',
      name: 'meshTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Awaiting administrator approval`
  String get meshApproval {
    return Intl.message(
      'Awaiting administrator approval',
      name: 'meshApproval',
      desc: '',
      args: [],
    );
  }

  /// `Connecting`
  String get meshConnecting {
    return Intl.message(
      'Connecting',
      name: 'meshConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Sign-in required`
  String get meshNeedsLogin {
    return Intl.message(
      'Sign-in required',
      name: 'meshNeedsLogin',
      desc: '',
      args: [],
    );
  }

  /// `Joined Tailnet`
  String get meshConnected {
    return Intl.message(
      'Joined Tailnet',
      name: 'meshConnected',
      desc: '',
      args: [],
    );
  }

  /// `Disconnected`
  String get meshDisconnected {
    return Intl.message(
      'Disconnected',
      name: 'meshDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed`
  String get meshFailed {
    return Intl.message(
      'Connection failed',
      name: 'meshFailed',
      desc: '',
      args: [],
    );
  }

  /// `Devices`
  String get meshDevices {
    return Intl.message('Devices', name: 'meshDevices', desc: '', args: []);
  }

  /// `Online`
  String get meshOnline {
    return Intl.message('Online', name: 'meshOnline', desc: '', args: []);
  }

  /// `Offline`
  String get meshOffline {
    return Intl.message('Offline', name: 'meshOffline', desc: '', args: []);
  }

  /// `No devices available`
  String get meshNoDevices {
    return Intl.message(
      'No devices available',
      name: 'meshNoDevices',
      desc: '',
      args: [],
    );
  }

  /// `Open sign-in page`
  String get meshOpenLogin {
    return Intl.message(
      'Open sign-in page',
      name: 'meshOpenLogin',
      desc: '',
      args: [],
    );
  }

  /// `Check the name, HTTPS server, subnet ranges and binding.`
  String get meshInvalid {
    return Intl.message(
      'Check the name, HTTPS server, subnet ranges and binding.',
      name: 'meshInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Duplicate node`
  String get meshDuplicate {
    return Intl.message(
      'Duplicate node',
      name: 'meshDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `Use Tailnet IPs. System Private DNS is preserved; MagicDNS takeover is disabled.`
  String get meshDnsNote {
    return Intl.message(
      'Use Tailnet IPs. System Private DNS is preserved; MagicDNS takeover is disabled.',
      name: 'meshDnsNote',
      desc: '',
      args: [],
    );
  }

  /// `Allowed subnet CIDRs (one per line)`
  String get meshRoutes {
    return Intl.message(
      'Allowed subnet CIDRs (one per line)',
      name: 'meshRoutes',
      desc: '',
      args: [],
    );
  }

  /// `Optional. No system routes are added. Only the listed subnet destinations may use this node.`
  String get meshRoutesNote {
    return Intl.message(
      'Optional. No system routes are added. Only the listed subnet destinations may use this node.',
      name: 'meshRoutesNote',
      desc: '',
      args: [],
    );
  }

  /// `The fixed exit node is unavailable. Choose an available exit or use Tailnet only.`
  String get meshExitUnavailable {
    return Intl.message(
      'The fixed exit node is unavailable. Choose an available exit or use Tailnet only.',
      name: 'meshExitUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `This Core build does not support this protocol.`
  String get meshUnsupported {
    return Intl.message(
      'This Core build does not support this protocol.',
      name: 'meshUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `{count} profiles`
  String meshProfileCount(int count) {
    return Intl.message(
      '$count profiles',
      name: 'meshProfileCount',
      desc: '',
      args: [count],
    );
  }

  /// `Identity cleanup is pending. It resumes after Core accepts the next configuration.`
  String get meshCleanupPending {
    return Intl.message(
      'Identity cleanup is pending. It resumes after Core accepts the next configuration.',
      name: 'meshCleanupPending',
      desc: '',
      args: [],
    );
  }

  /// `Settings or subscriptions may contain secrets. Enable backup encryption before exporting.`
  String get meshBackupBlocked {
    return Intl.message(
      'Settings or subscriptions may contain secrets. Enable backup encryption before exporting.',
      name: 'meshBackupBlocked',
      desc: '',
      args: [],
    );
  }

  /// `Network name`
  String get meshNetworkName {
    return Intl.message(
      'Network name',
      name: 'meshNetworkName',
      desc: '',
      args: [],
    );
  }

  /// `Network secret`
  String get meshNetworkSecret {
    return Intl.message(
      'Network secret',
      name: 'meshNetworkSecret',
      desc: '',
      args: [],
    );
  }

  /// `Network ID (16 hex digits)`
  String get meshNetworkId {
    return Intl.message(
      'Network ID (16 hex digits)',
      name: 'meshNetworkId',
      desc: '',
      args: [],
    );
  }

  /// `Fixed TCP peer`
  String get meshPeer {
    return Intl.message('Fixed TCP peer', name: 'meshPeer', desc: '', args: []);
  }

  /// `Peers`
  String get meshPeers {
    return Intl.message('Peers', name: 'meshPeers', desc: '', args: []);
  }

  /// `Local IPv4/CIDR (optional)`
  String get meshAddress {
    return Intl.message(
      'Local IPv4/CIDR (optional)',
      name: 'meshAddress',
      desc: '',
      args: [],
    );
  }

  /// `Sign in or use an Auth Key. A fixed exit node is optional.`
  String get meshTailnetNote {
    return Intl.message(
      'Sign in or use an Auth Key. A fixed exit node is optional.',
      name: 'meshTailnetNote',
      desc: '',
      args: [],
    );
  }

  /// `One encrypted TCP peer at a fixed IPv4 address. No listeners or UDP peers.`
  String get meshEasyNote {
    return Intl.message(
      'One encrypted TCP peer at a fixed IPv4 address. No listeners or UDP peers.',
      name: 'meshEasyNote',
      desc: '',
      args: [],
    );
  }

  /// `Join by network ID. The controller may require approval. No system adapter is created.`
  String get meshZeroNote {
    return Intl.message(
      'Join by network ID. The controller may require approval. No system adapter is created.',
      name: 'meshZeroNote',
      desc: '',
      args: [],
    );
  }

  /// `Start the service to check protocol support.`
  String get meshNoCore {
    return Intl.message(
      'Start the service to check protocol support.',
      name: 'meshNoCore',
      desc: '',
      args: [],
    );
  }

  /// `Joined network`
  String get meshJoined {
    return Intl.message(
      'Joined network',
      name: 'meshJoined',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for peer`
  String get meshWaitingPeer {
    return Intl.message(
      'Waiting for peer',
      name: 'meshWaitingPeer',
      desc: '',
      args: [],
    );
  }

  /// `Access denied by controller`
  String get meshDenied {
    return Intl.message(
      'Access denied by controller',
      name: 'meshDenied',
      desc: '',
      args: [],
    );
  }

  /// `Join network`
  String get meshJoin {
    return Intl.message('Join network', name: 'meshJoin', desc: '', args: []);
  }

  /// `Leave network`
  String get meshLeave {
    return Intl.message('Leave network', name: 'meshLeave', desc: '', args: []);
  }

  /// `Network routes`
  String get meshNetworkRoutes {
    return Intl.message(
      'Network routes',
      name: 'meshNetworkRoutes',
      desc: '',
      args: [],
    );
  }

  /// `Leave blank to keep the saved key.`
  String get meshKeepKey {
    return Intl.message(
      'Leave blank to keep the saved key.',
      name: 'meshKeepKey',
      desc: '',
      args: [],
    );
  }

  /// `Remove saved key`
  String get meshClearKey {
    return Intl.message(
      'Remove saved key',
      name: 'meshClearKey',
      desc: '',
      args: [],
    );
  }

  /// `Check your key and unlock secure storage, then retry.`
  String get meshCredentialError {
    return Intl.message(
      'Check your key and unlock secure storage, then retry.',
      name: 'meshCredentialError',
      desc: '',
      args: [],
    );
  }

  /// `Check the network name, key, IPv4 and fixed TCP peer.`
  String get meshEasyInvalid {
    return Intl.message(
      'Check the network name, key, IPv4 and fixed TCP peer.',
      name: 'meshEasyInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid 16-digit hexadecimal network ID.`
  String get meshZeroInvalid {
    return Intl.message(
      'Enter a valid 16-digit hexadecimal network ID.',
      name: 'meshZeroInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Enabling this node disables the current mesh node. Continue?`
  String get meshSingleActive {
    return Intl.message(
      'Enabling this node disables the current mesh node. Continue?',
      name: 'meshSingleActive',
      desc: '',
      args: [],
    );
  }

  /// `Node ID`
  String get meshNodeId {
    return Intl.message('Node ID', name: 'meshNodeId', desc: '', args: []);
  }

  /// `Preview usable profiles`
  String get backupPreviewValidProfiles {
    return Intl.message(
      'Preview usable profiles',
      name: 'backupPreviewValidProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Only profiles that pass the checks will be merged. Damaged or missing profiles, aggregates, scripts and other settings will be skipped.`
  String get backupPartialHint {
    return Intl.message(
      'Only profiles that pass the checks will be merged. Damaged or missing profiles, aggregates, scripts and other settings will be skipped.',
      name: 'backupPartialHint',
      desc: '',
      args: [],
    );
  }

  /// `Check details`
  String get backupCheckDetails {
    return Intl.message(
      'Check details',
      name: 'backupCheckDetails',
      desc: '',
      args: [],
    );
  }

  /// `This proxy type was removed from Fluxora.`
  String get uiConfigRemovedProxyTypeMessage {
    return Intl.message(
      'This proxy type was removed from Fluxora.',
      name: 'uiConfigRemovedProxyTypeMessage',
      desc: 'Fluxora config review: a previously supported proxy type remains in an old profile.',
      args: [],
    );
  }

  /// `Remove this node or replace it with a supported protocol. Standard WireGuard remains supported.`
  String get uiConfigRemovedProxyTypeAdvice {
    return Intl.message(
      'Remove this node or replace it with a supported protocol. Standard WireGuard remains supported.',
      name: 'uiConfigRemovedProxyTypeAdvice',
      desc:
          'Fluxora config review: migration guidance for removed proxy types.',
      args: [],
    );
  }

  /// `Change Windows connectivity checks for all users? DNS and web probes, timers and polling settings persist after exit. Turning this off restores only values Fluxora still controls.`
  String get networkFixConfirm {
    return Intl.message(
      'Change Windows connectivity checks for all users? DNS and web probes, timers and polling settings persist after exit. Turning this off restores only values Fluxora still controls.',
      name: 'networkFixConfirm',
      desc: '',
      args: [],
    );
  }

  /// `No saved originals. Windows settings were left unchanged.`
  String get networkFixNoSnapshot {
    return Intl.message(
      'No saved originals. Windows settings were left unchanged.',
      name: 'networkFixNoSnapshot',
      desc: '',
      args: [],
    );
  }

  /// `Clear local flag`
  String get networkFixClearFlag {
    return Intl.message(
      'Clear local flag',
      name: 'networkFixClearFlag',
      desc: '',
      args: [],
    );
  }

  /// `Settings changed or were only partly applied. Restore the remaining changes before retrying.`
  String get networkFixRecovery {
    return Intl.message(
      'Settings changed or were only partly applied. Restore the remaining changes before retrying.',
      name: 'networkFixRecovery',
      desc: '',
      args: [],
    );
  }

  /// `Administrator permission was denied or cancelled.`
  String get networkFixDenied {
    return Intl.message(
      'Administrator permission was denied or cancelled.',
      name: 'networkFixDenied',
      desc: '',
      args: [],
    );
  }

  /// `Could not verify Windows connectivity settings.`
  String get networkFixUnverified {
    return Intl.message(
      'Could not verify Windows connectivity settings.',
      name: 'networkFixUnverified',
      desc: '',
      args: [],
    );
  }

  /// `Keep`
  String get nodeCleanupKeep {
    return Intl.message('Keep', name: 'nodeCleanupKeep', desc: '', args: []);
  }

  /// `Kept due to references or ambiguous names`
  String get nodeCleanupProtected {
    return Intl.message(
      'Kept due to references or ambiguous names',
      name: 'nodeCleanupProtected',
      desc: '',
      args: [],
    );
  }

  /// `Requires two consecutive failed tests`
  String get nodeCleanupFailures {
    return Intl.message(
      'Requires two consecutive failed tests',
      name: 'nodeCleanupFailures',
      desc: '',
      args: [],
    );
  }

  /// `Identical except for the name`
  String get nodeCleanupIdentical {
    return Intl.message(
      'Identical except for the name',
      name: 'nodeCleanupIdentical',
      desc: '',
      args: [],
    );
  }

  /// `Same endpoint, different settings kept`
  String get nodeCleanupDifferent {
    return Intl.message(
      'Same endpoint, different settings kept',
      name: 'nodeCleanupDifferent',
      desc: '',
      args: [],
    );
  }

  /// `Cleanup affects this local profile. The subscription may restore its nodes on the next update.`
  String get nodeCleanupRenewal {
    return Intl.message(
      'Cleanup affects this local profile. The subscription may restore its nodes on the next update.',
      name: 'nodeCleanupRenewal',
      desc: '',
      args: [],
    );
  }

  /// `Only verifiable text providers can be imported. The original file was not replaced.`
  String get providerImportUnsupported {
    return Intl.message(
      'Only verifiable text providers can be imported. The original file was not replaced.',
      name: 'providerImportUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Could not verify the update. Reload the profile and check the provider.`
  String get providerImportUnverified {
    return Intl.message(
      'Could not verify the update. Reload the profile and check the provider.',
      name: 'providerImportUnverified',
      desc: '',
      args: [],
    );
  }

  /// `No valid script was received. The previous script was kept.`
  String get scriptSyncRejected {
    return Intl.message(
      'No valid script was received. The previous script was kept.',
      name: 'scriptSyncRejected',
      desc: '',
      args: [],
    );
  }

  /// `Node probe`
  String get runtimeHopDelay {
    return Intl.message(
      'Node probe',
      name: 'runtimeHopDelay',
      desc: '',
      args: [],
    );
  }

  /// `IP lookup time`
  String get runtimeIpDelay {
    return Intl.message(
      'IP lookup time',
      name: 'runtimeIpDelay',
      desc: '',
      args: [],
    );
  }

  /// `Route not observed yet`
  String get runtimeRoutePending {
    return Intl.message(
      'Route not observed yet',
      name: 'runtimeRoutePending',
      desc: '',
      args: [],
    );
  }

  /// `Changes made outside Fluxora were preserved.`
  String get networkFixExternal {
    return Intl.message(
      'Changes made outside Fluxora were preserved.',
      name: 'networkFixExternal',
      desc: '',
      args: [],
    );
  }

  /// `Import was interrupted. The original file is in .provider-recovery under the app data directory. Reload the profile and check the provider.`
  String get providerImportInterrupted {
    return Intl.message(
      'Import was interrupted. The original file is in .provider-recovery under the app data directory. Reload the profile and check the provider.',
      name: 'providerImportInterrupted',
      desc: '',
      args: [],
    );
  }

  /// `On your phone, open Fluxora → Add profile → Scan. This code is valid once for 2 minutes.`
  String get tvPairInstructions {
    return Intl.message(
      'On your phone, open Fluxora → Add profile → Scan. This code is valid once for 2 minutes.',
      name: 'tvPairInstructions',
      desc: '',
      args: [],
    );
  }

  /// `Import this profile only if you sent it from your phone.`
  String get tvPairConfirm {
    return Intl.message(
      'Import this profile only if you sent it from your phone.',
      name: 'tvPairConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Confirm the import on your TV.`
  String get tvPairSending {
    return Intl.message(
      'Confirm the import on your TV.',
      name: 'tvPairSending',
      desc: '',
      args: [],
    );
  }

  /// `TV import was not confirmed. Check the TV before trying again.`
  String get tvPairNotConfirmed {
    return Intl.message(
      'TV import was not confirmed. Check the TV before trying again.',
      name: 'tvPairNotConfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Send an HTTPS link or a YAML profile up to 1 MiB. Only scan a code shown on your own TV.`
  String get tvPairLimits {
    return Intl.message(
      'Send an HTTPS link or a YAML profile up to 1 MiB. Only scan a code shown on your own TV.',
      name: 'tvPairLimits',
      desc: '',
      args: [],
    );
  }

  /// `Service stopped · Applies on next start`
  String get controlNextStart {
    return Intl.message(
      'Service stopped · Applies on next start',
      name: 'controlNextStart',
      desc: '',
      args: [],
    );
  }

  /// `Shortcut unavailable. Check for a conflict or desktop restrictions.`
  String get hotkeyBindingFailed {
    return Intl.message(
      'Shortcut unavailable. Check for a conflict or desktop restrictions.',
      name: 'hotkeyBindingFailed',
      desc: '',
      args: [],
    );
  }

  /// `Core X does not support standalone ShadowTLS or Juicity. Keep ShadowTLS nested in a supported node. Nothing was imported.`
  String get nodeStandaloneUnsupported {
    return Intl.message(
      'Core X does not support standalone ShadowTLS or Juicity. Keep ShadowTLS nested in a supported node. Nothing was imported.',
      name: 'nodeStandaloneUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported standalone protocol. Correct the profile or remove this node.`
  String get nodeUnsupportedLegacy {
    return Intl.message(
      'Unsupported standalone protocol. Correct the profile or remove this node.',
      name: 'nodeUnsupportedLegacy',
      desc: '',
      args: [],
    );
  }

  /// `Test history · last 30 min`
  String get nodeDelayHistory {
    return Intl.message(
      'Test history · last 30 min',
      name: 'nodeDelayHistory',
      desc: '',
      args: [],
    );
  }

  /// `Node quality · 7 days`
  String get nodeQualityHistory {
    return Intl.message(
      'Node quality · 7 days',
      name: 'nodeQualityHistory',
      desc: '',
      args: [],
    );
  }

  /// `Median`
  String get nodeDelayMedian {
    return Intl.message('Median', name: 'nodeDelayMedian', desc: '', args: []);
  }

  /// `Samples`
  String get nodeDelaySamples {
    return Intl.message(
      'Samples',
      name: 'nodeDelaySamples',
      desc: '',
      args: [],
    );
  }

  /// `No confirmed result`
  String get nodeDelayInconclusive {
    return Intl.message(
      'No confirmed result',
      name: 'nodeDelayInconclusive',
      desc: '',
      args: [],
    );
  }

  /// `Ambiguous source · not recorded`
  String get nodeDelayAmbiguous {
    return Intl.message(
      'Ambiguous source · not recorded',
      name: 'nodeDelayAmbiguous',
      desc: '',
      args: [],
    );
  }

  /// `No tests for this target`
  String get nodeDelayEmpty {
    return Intl.message(
      'No tests for this target',
      name: 'nodeDelayEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Manual sources to restore`
  String get backupManualRestorable {
    return Intl.message(
      'Manual sources to restore',
      name: 'backupManualRestorable',
      desc: '',
      args: [],
    );
  }

  /// `Not portable · no unique matching node`
  String get backupManualSkipped {
    return Intl.message(
      'Not portable · no unique matching node',
      name: 'backupManualSkipped',
      desc: '',
      args: [],
    );
  }

  /// `Local source conflicts · merging is blocked. Replacing overwrites these sources.`
  String get backupManualConflict {
    return Intl.message(
      'Local source conflicts · merging is blocked. Replacing overwrites these sources.',
      name: 'backupManualConflict',
      desc: '',
      args: [],
    );
  }

  /// `Device keys stay local. Reauthorize Mesh and protected WebDAV accounts on a new device.`
  String get backupDeviceAccess {
    return Intl.message(
      'Device keys stay local. Reauthorize Mesh and protected WebDAV accounts on a new device.',
      name: 'backupDeviceAccess',
      desc: '',
      args: [],
    );
  }

  /// `Store password in this device’s keychain`
  String get davProtectPassword {
    return Intl.message(
      'Store password in this device’s keychain',
      name: 'davProtectPassword',
      desc: '',
      args: [],
    );
  }

  /// `Cannot verify access to the keychain. Unlock it and retry.`
  String get davVaultUnavailable {
    return Intl.message(
      'Cannot verify access to the keychain. Unlock it and retry.',
      name: 'davVaultUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Use an address without embedded credentials, query or fragment.`
  String get davVaultAddress {
    return Intl.message(
      'Use an address without embedded credentials, query or fragment.',
      name: 'davVaultAddress',
      desc: '',
      args: [],
    );
  }

  /// `Configuration sources`
  String get configTrail {
    return Intl.message(
      'Configuration sources',
      name: 'configTrail',
      desc: '',
      args: [],
    );
  }

  /// `Last accepted by Core`
  String get configAppliedAt {
    return Intl.message(
      'Last accepted by Core',
      name: 'configAppliedAt',
      desc: '',
      args: [],
    );
  }

  /// `Client constraints`
  String get configConstraints {
    return Intl.message(
      'Client constraints',
      name: 'configConstraints',
      desc: '',
      args: [],
    );
  }

  /// `Private DNS protection`
  String get configPrivateDns {
    return Intl.message(
      'Private DNS protection',
      name: 'configPrivateDns',
      desc: '',
      args: [],
    );
  }

  /// `Later changes take precedence. Provider contents and script output are not evaluated in preview.`
  String get configTrailHint {
    return Intl.message(
      'Later changes take precedence. Provider contents and script output are not evaluated in preview.',
      name: 'configTrailHint',
      desc: '',
      args: [],
    );
  }

  /// `Pending preview`
  String get configCandidate {
    return Intl.message(
      'Pending preview',
      name: 'configCandidate',
      desc: '',
      args: [],
    );
  }

  /// `Aggregate merge`
  String get configAggregateStage {
    return Intl.message(
      'Aggregate merge',
      name: 'configAggregateStage',
      desc: '',
      args: [],
    );
  }

  /// `Create an application rule`
  String get uiCreateApplicationRule {
    return Intl.message(
      'Create an application rule',
      name: 'uiCreateApplicationRule',
      desc: '',
      args: [],
    );
  }

  /// `Create an exact rule`
  String get ruleFromConnection {
    return Intl.message(
      'Create an exact rule',
      name: 'ruleFromConnection',
      desc: '',
      args: [],
    );
  }

  /// `First in local rules`
  String get ruleFirst {
    return Intl.message(
      'First in local rules',
      name: 'ruleFirst',
      desc: '',
      args: [],
    );
  }

  /// `Last in local rules`
  String get ruleLast {
    return Intl.message(
      'Last in local rules',
      name: 'ruleLast',
      desc: '',
      args: [],
    );
  }

  /// `Only this target. Earlier rules may take precedence. Check a new connection after applying.`
  String get ruleExactHint {
    return Intl.message(
      'Only this target. Earlier rules may take precedence. Check a new connection after applying.',
      name: 'ruleExactHint',
      desc: '',
      args: [],
    );
  }

  /// `Duplicate, invalid or shadowed rule`
  String get ruleConflict {
    return Intl.message(
      'Duplicate, invalid or shadowed rule',
      name: 'ruleConflict',
      desc: '',
      args: [],
    );
  }

  /// `Cannot confirm the active configuration. Reopen the connection or check overrides.`
  String get ruleContextChanged {
    return Intl.message(
      'Cannot confirm the active configuration. Reopen the connection or check overrides.',
      name: 'ruleContextChanged',
      desc: '',
      args: [],
    );
  }

  /// `A script or aggregate controls these rules. Review its overrides first.`
  String get ruleScriptOwner {
    return Intl.message(
      'A script or aggregate controls these rules. Review its overrides first.',
      name: 'ruleScriptOwner',
      desc: '',
      args: [],
    );
  }

  /// `Read rule hits for this configuration`
  String get ruleStatsRead {
    return Intl.message(
      'Read rule hits for this configuration',
      name: 'ruleStatsRead',
      desc: '',
      args: [],
    );
  }

  /// `No unique rule or reliable counter`
  String get ruleHitsUnavailable {
    return Intl.message(
      'No unique rule or reliable counter',
      name: 'ruleHitsUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostic summary`
  String get safeReport {
    return Intl.message(
      'Diagnostic summary',
      name: 'safeReport',
      desc: '',
      args: [],
    );
  }

  /// `Network evidence`
  String get networkEvidenceSummary {
    return Intl.message(
      'Network evidence',
      name: 'networkEvidenceSummary',
      desc: '',
      args: [],
    );
  }

  /// `No connection snapshot was captured.`
  String get networkEvidenceNoSnapshot {
    return Intl.message(
      'No connection snapshot was captured.',
      name: 'networkEvidenceNoSnapshot',
      desc: '',
      args: [],
    );
  }

  /// `The observed policy rejected this connection.`
  String get networkEvidenceRejected {
    return Intl.message(
      'The observed policy rejected this connection.',
      name: 'networkEvidenceRejected',
      desc: '',
      args: [],
    );
  }

  /// `The observed route uses DIRECT.`
  String get networkEvidenceDirect {
    return Intl.message(
      'The observed route uses DIRECT.',
      name: 'networkEvidenceDirect',
      desc: '',
      args: [],
    );
  }

  /// `The chain probe reported a failure.`
  String get networkEvidenceChainFailed {
    return Intl.message(
      'The chain probe reported a failure.',
      name: 'networkEvidenceChainFailed',
      desc: '',
      args: [],
    );
  }

  /// `The chain probe timed out.`
  String get networkEvidenceTimeout {
    return Intl.message(
      'The chain probe timed out.',
      name: 'networkEvidenceTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Available evidence does not confirm this connection's route.`
  String get networkEvidenceInsufficient {
    return Intl.message(
      'Available evidence does not confirm this connection\'s route.',
      name: 'networkEvidenceInsufficient',
      desc: '',
      args: [],
    );
  }

  /// `A connection path was observed; end-to-end reachability is unverified.`
  String get networkEvidenceObserved {
    return Intl.message(
      'A connection path was observed; end-to-end reachability is unverified.',
      name: 'networkEvidenceObserved',
      desc: '',
      args: [],
    );
  }

  /// `Evidence code`
  String get networkEvidenceCode {
    return Intl.message(
      'Evidence code',
      name: 'networkEvidenceCode',
      desc: '',
      args: [],
    );
  }

  /// `Evidence tags`
  String get networkEvidenceTags {
    return Intl.message(
      'Evidence tags',
      name: 'networkEvidenceTags',
      desc: '',
      args: [],
    );
  }

  /// `Identified`
  String get trafficKnownBytes {
    return Intl.message(
      'Identified',
      name: 'trafficKnownBytes',
      desc: '',
      args: [],
    );
  }

  /// `Unidentified`
  String get trafficUnknownBytes {
    return Intl.message(
      'Unidentified',
      name: 'trafficUnknownBytes',
      desc: '',
      args: [],
    );
  }

  /// `Only recorded app traffic is counted. Missing process data cannot be attributed later. Settings affect new connections.`
  String get trafficIdentityHint {
    return Intl.message(
      'Only recorded app traffic is counted. Missing process data cannot be attributed later. Settings affect new connections.',
      name: 'trafficIdentityHint',
      desc: '',
      args: [],
    );
  }

  /// `Recorded app connections, including direct traffic. The proxy-only switch uses a different counter.`
  String get trafficScopeLedger {
    return Intl.message(
      'Recorded app connections, including direct traffic. The proxy-only switch uses a different counter.',
      name: 'trafficScopeLedger',
      desc: '',
      args: [],
    );
  }

  /// `New connection matches the saved rule and group`
  String get ruleObservedExact {
    return Intl.message(
      'New connection matches the saved rule and group',
      name: 'ruleObservedExact',
      desc: '',
      args: [],
    );
  }

  /// `No verified active configuration. Only the current profile can be reviewed.`
  String get ruleNoReceipt {
    return Intl.message(
      'No verified active configuration. Only the current profile can be reviewed.',
      name: 'ruleNoReceipt',
      desc: '',
      args: [],
    );
  }

  /// `Saved, but the old WebDAV password could not be removed from the keychain.`
  String get davOldKeyNotRemoved {
    return Intl.message(
      'Saved, but the old WebDAV password could not be removed from the keychain.',
      name: 'davOldKeyNotRemoved',
      desc: '',
      args: [],
    );
  }

  /// `Reject`
  String get uiRejectTarget {
    return Intl.message('Reject', name: 'uiRejectTarget', desc: '', args: []);
  }

  /// `per second`
  String get uiPerSecond {
    return Intl.message('per second', name: 'uiPerSecond', desc: '', args: []);
  }

  /// `CSV`
  String get uiCsv {
    return Intl.message('CSV', name: 'uiCsv', desc: '', args: []);
  }

  /// `Budget remaining`
  String get uiBudgetRemaining {
    return Intl.message(
      'Budget remaining',
      name: 'uiBudgetRemaining',
      desc: '',
      args: [],
    );
  }

  /// `Estimated average per day`
  String get uiEstimatedDailyAverage {
    return Intl.message(
      'Estimated average per day',
      name: 'uiEstimatedDailyAverage',
      desc: '',
      args: [],
    );
  }

  /// `Estimated budget reached`
  String get uiEstimatedBudgetReached {
    return Intl.message(
      'Estimated budget reached',
      name: 'uiEstimatedBudgetReached',
      desc: '',
      args: [],
    );
  }

  /// `At this rate, the budget may not be reached this cycle.`
  String get uiBudgetMayNotReachThisCycle {
    return Intl.message(
      'At this rate, the budget may not be reached this cycle.',
      name: 'uiBudgetMayNotReachThisCycle',
      desc: '',
      args: [],
    );
  }

  /// `This traffic record does not expose an Android package identity, so VPN inclusion cannot be confirmed.`
  String get uiAndroidVpnScopeUnknown {
    return Intl.message(
      'This traffic record does not expose an Android package identity, so VPN inclusion cannot be confirmed.',
      name: 'uiAndroidVpnScopeUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Core matches this path without regard to case or UID; other matching processes may also be affected.`
  String get uiProcessRuleScope {
    return Intl.message(
      'Core matches this path without regard to case or UID; other matching processes may also be affected.',
      name: 'uiProcessRuleScope',
      desc: '',
      args: [],
    );
  }

  /// `Network environment`
  String get r28Title {
    return Intl.message(
      'Network environment',
      name: 'r28Title',
      desc: '',
      args: [],
    );
  }

  /// `Current environment`
  String get r28Overview {
    return Intl.message(
      'Current environment',
      name: 'r28Overview',
      desc: '',
      args: [],
    );
  }

  /// `Reported network types`
  String get r28AccessType {
    return Intl.message(
      'Reported network types',
      name: 'r28AccessType',
      desc: '',
      args: [],
    );
  }

  /// `A network type does not confirm Internet access or VPN traffic capture.`
  String get r28Caution {
    return Intl.message(
      'A network type does not confirm Internet access or VPN traffic capture.',
      name: 'r28Caution',
      desc: '',
      args: [],
    );
  }

  /// `Recent changes`
  String get r28Timeline {
    return Intl.message(
      'Recent changes',
      name: 'r28Timeline',
      desc: '',
      args: [],
    );
  }

  /// `No network changes recorded in this session.`
  String get r28Empty {
    return Intl.message(
      'No network changes recorded in this session.',
      name: 'r28Empty',
      desc: '',
      args: [],
    );
  }

  /// `Initial observation`
  String get r28Initial {
    return Intl.message(
      'Initial observation',
      name: 'r28Initial',
      desc: '',
      args: [],
    );
  }

  /// `Network access changed`
  String get r28NetworkChange {
    return Intl.message(
      'Network access changed',
      name: 'r28NetworkChange',
      desc: '',
      args: [],
    );
  }

  /// `DNS state changed`
  String get r28DnsChange {
    return Intl.message(
      'DNS state changed',
      name: 'r28DnsChange',
      desc: '',
      args: [],
    );
  }

  /// `VPN or tunnel state changed`
  String get r28TunnelChange {
    return Intl.message(
      'VPN or tunnel state changed',
      name: 'r28TunnelChange',
      desc: '',
      args: [],
    );
  }

  /// `Service state changed`
  String get r28ServiceChange {
    return Intl.message(
      'Service state changed',
      name: 'r28ServiceChange',
      desc: '',
      args: [],
    );
  }

  /// `Connection check changed`
  String get r28ConnectionChange {
    return Intl.message(
      'Connection check changed',
      name: 'r28ConnectionChange',
      desc: '',
      args: [],
    );
  }

  /// `App lifecycle changed`
  String get r28LifecycleChange {
    return Intl.message(
      'App lifecycle changed',
      name: 'r28LifecycleChange',
      desc: '',
      args: [],
    );
  }

  /// `Configuration generation changed`
  String get r28ConfigChange {
    return Intl.message(
      'Configuration generation changed',
      name: 'r28ConfigChange',
      desc: '',
      args: [],
    );
  }

  /// `Node check recorded`
  String get r28NodeTest {
    return Intl.message(
      'Node check recorded',
      name: 'r28NodeTest',
      desc: '',
      args: [],
    );
  }

  /// `Before`
  String get r28Before {
    return Intl.message('Before', name: 'r28Before', desc: '', args: []);
  }

  /// `After`
  String get r28After {
    return Intl.message('After', name: 'r28After', desc: '', args: []);
  }

  /// `Not observed`
  String get r28NotMeasured {
    return Intl.message(
      'Not observed',
      name: 'r28NotMeasured',
      desc: '',
      args: [],
    );
  }

  /// `Not comparable: evidence is missing, stale, or belongs to another network revision.`
  String get r28NotComparable {
    return Intl.message(
      'Not comparable: evidence is missing, stale, or belongs to another network revision.',
      name: 'r28NotComparable',
      desc: '',
      args: [],
    );
  }

  /// `Evidence correlation`
  String get r28Correlation {
    return Intl.message(
      'Evidence correlation',
      name: 'r28Correlation',
      desc: '',
      args: [],
    );
  }

  /// `Observed facts`
  String get r28Facts {
    return Intl.message('Observed facts', name: 'r28Facts', desc: '', args: []);
  }

  /// `Changes in the same time window`
  String get r28Concurrent {
    return Intl.message(
      'Changes in the same time window',
      name: 'r28Concurrent',
      desc: '',
      args: [],
    );
  }

  /// `Possible relation`
  String get r28Possible {
    return Intl.message(
      'Possible relation',
      name: 'r28Possible',
      desc: '',
      args: [],
    );
  }

  /// `Missing evidence`
  String get r28Missing {
    return Intl.message(
      'Missing evidence',
      name: 'r28Missing',
      desc: '',
      args: [],
    );
  }

  /// `Existing checks to review`
  String get r28Checks {
    return Intl.message(
      'Existing checks to review',
      name: 'r28Checks',
      desc: '',
      args: [],
    );
  }

  /// `Timing alone does not prove cause.`
  String get r28NoCause {
    return Intl.message(
      'Timing alone does not prove cause.',
      name: 'r28NoCause',
      desc: '',
      args: [],
    );
  }

  /// `No additional network checks are started.`
  String get r28NoProbe {
    return Intl.message(
      'No additional network checks are started.',
      name: 'r28NoProbe',
      desc: '',
      args: [],
    );
  }

  /// `Record session events`
  String get r28Record {
    return Intl.message(
      'Record session events',
      name: 'r28Record',
      desc: '',
      args: [],
    );
  }

  /// `Event recording is off.`
  String get r28RecordOff {
    return Intl.message(
      'Event recording is off.',
      name: 'r28RecordOff',
      desc: '',
      args: [],
    );
  }

  /// `Clear the network event history for this app session?`
  String get r28ClearConfirm {
    return Intl.message(
      'Clear the network event history for this app session?',
      name: 'r28ClearConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Session-only history · up to 200 events`
  String get r28HistoryLimit {
    return Intl.message(
      'Session-only history · up to 200 events',
      name: 'r28HistoryLimit',
      desc: '',
      args: [],
    );
  }

  /// `The report includes event categories and safe status codes only. It omits network identifiers, addresses, hostnames, and raw errors.`
  String get r28SafeReport {
    return Intl.message(
      'The report includes event categories and safe status codes only. It omits network identifiers, addresses, hostnames, and raw errors.',
      name: 'r28SafeReport',
      desc: '',
      args: [],
    );
  }

  /// `Private DNS refresh failed`
  String get r28DnsFailure {
    return Intl.message(
      'Private DNS refresh failed',
      name: 'r28DnsFailure',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi`
  String get r28Wifi {
    return Intl.message('Wi-Fi', name: 'r28Wifi', desc: '', args: []);
  }

  /// `Mobile network`
  String get r28Mobile {
    return Intl.message(
      'Mobile network',
      name: 'r28Mobile',
      desc: '',
      args: [],
    );
  }

  /// `Ethernet`
  String get r28Ethernet {
    return Intl.message('Ethernet', name: 'r28Ethernet', desc: '', args: []);
  }

  /// `VPN`
  String get r28Vpn {
    return Intl.message('VPN', name: 'r28Vpn', desc: '', args: []);
  }

  /// `Bluetooth`
  String get r28Bluetooth {
    return Intl.message('Bluetooth', name: 'r28Bluetooth', desc: '', args: []);
  }

  /// `No network`
  String get r28NoNetwork {
    return Intl.message('No network', name: 'r28NoNetwork', desc: '', args: []);
  }

  /// `Other network`
  String get r28OtherNetwork {
    return Intl.message(
      'Other network',
      name: 'r28OtherNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Unknown network`
  String get r28UnknownNetwork {
    return Intl.message(
      'Unknown network',
      name: 'r28UnknownNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Foreground`
  String get r28Foreground {
    return Intl.message(
      'Foreground',
      name: 'r28Foreground',
      desc: '',
      args: [],
    );
  }

  /// `Background`
  String get r28Background {
    return Intl.message(
      'Background',
      name: 'r28Background',
      desc: '',
      args: [],
    );
  }

  /// `Inactive`
  String get r28Inactive {
    return Intl.message('Inactive', name: 'r28Inactive', desc: '', args: []);
  }

  /// `Hidden`
  String get r28Hidden {
    return Intl.message('Hidden', name: 'r28Hidden', desc: '', args: []);
  }

  /// `Detached`
  String get r28Detached {
    return Intl.message('Detached', name: 'r28Detached', desc: '', args: []);
  }

  /// `Timed out`
  String get r28TimedOut {
    return Intl.message('Timed out', name: 'r28TimedOut', desc: '', args: []);
  }

  /// `Inconclusive`
  String get r28Inconclusive {
    return Intl.message(
      'Inconclusive',
      name: 'r28Inconclusive',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get r28FilterAll {
    return Intl.message('All', name: 'r28FilterAll', desc: '', args: []);
  }

  /// `Network`
  String get r28FilterNetwork {
    return Intl.message(
      'Network',
      name: 'r28FilterNetwork',
      desc: '',
      args: [],
    );
  }

  /// `DNS`
  String get r28FilterDns {
    return Intl.message('DNS', name: 'r28FilterDns', desc: '', args: []);
  }

  /// `VPN / tunnel`
  String get r28FilterTunnel {
    return Intl.message(
      'VPN / tunnel',
      name: 'r28FilterTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Failures`
  String get r28FilterFailures {
    return Intl.message(
      'Failures',
      name: 'r28FilterFailures',
      desc: '',
      args: [],
    );
  }

  /// `Recovery`
  String get r28FilterRecovery {
    return Intl.message(
      'Recovery',
      name: 'r28FilterRecovery',
      desc: '',
      args: [],
    );
  }

  /// `Network types`
  String get r28NetworkTypes {
    return Intl.message(
      'Network types',
      name: 'r28NetworkTypes',
      desc: '',
      args: [],
    );
  }

  /// `Uncertain`
  String get r28Uncertain {
    return Intl.message('Uncertain', name: 'r28Uncertain', desc: '', args: []);
  }

  /// `Unknown`
  String get r28Unknown {
    return Intl.message('Unknown', name: 'r28Unknown', desc: '', args: []);
  }

  /// `Runtime session changed`
  String get r28SessionChange {
    return Intl.message(
      'Runtime session changed',
      name: 'r28SessionChange',
      desc: '',
      args: [],
    );
  }

  /// `Evidence source`
  String get r28EvidenceSource {
    return Intl.message(
      'Evidence source',
      name: 'r28EvidenceSource',
      desc: '',
      args: [],
    );
  }

  /// `Evidence level`
  String get r28EvidenceLevel {
    return Intl.message(
      'Evidence level',
      name: 'r28EvidenceLevel',
      desc: '',
      args: [],
    );
  }

  /// `Reported by system`
  String get r28SystemReported {
    return Intl.message(
      'Reported by system',
      name: 'r28SystemReported',
      desc: '',
      args: [],
    );
  }

  /// `Directly observed`
  String get r28DirectlyObserved {
    return Intl.message(
      'Directly observed',
      name: 'r28DirectlyObserved',
      desc: '',
      args: [],
    );
  }

  /// `System connectivity`
  String get r28SourceConnectivity {
    return Intl.message(
      'System connectivity',
      name: 'r28SourceConnectivity',
      desc: '',
      args: [],
    );
  }

  /// `Android VPN callback`
  String get r28SourceAndroid {
    return Intl.message(
      'Android VPN callback',
      name: 'r28SourceAndroid',
      desc: '',
      args: [],
    );
  }

  /// `Fluxora client`
  String get r28SourceClient {
    return Intl.message(
      'Fluxora client',
      name: 'r28SourceClient',
      desc: '',
      args: [],
    );
  }

  /// `Core status`
  String get r28SourceCore {
    return Intl.message(
      'Core status',
      name: 'r28SourceCore',
      desc: '',
      args: [],
    );
  }

  /// `Existing network detection`
  String get r28SourceDetection {
    return Intl.message(
      'Existing network detection',
      name: 'r28SourceDetection',
      desc: '',
      args: [],
    );
  }

  /// `Syncing subscriptions`
  String get syncProgressTitle {
    return Intl.message(
      'Syncing subscriptions',
      name: 'syncProgressTitle',
      desc: '',
      args: [],
    );
  }

  /// `Completed {completed} / {total}`
  String syncProgress(Object completed, Object total) {
    return Intl.message(
      'Completed $completed / $total',
      name: 'syncProgress',
      desc: '',
      args: [completed, total],
    );
  }

  /// `Requested {total} · Updated {success} · Failed {failed} · Skipped {skipped}`
  String syncSummary(
    Object total,
    Object success,
    Object failed,
    Object skipped,
  ) {
    return Intl.message(
      'Requested $total · Updated $success · Failed $failed · Skipped $skipped',
      name: 'syncSummary',
      desc: '',
      args: [total, success, failed, skipped],
    );
  }

  /// `Subscription sync`
  String get syncResultTitle {
    return Intl.message(
      'Subscription sync',
      name: 'syncResultTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription file updated`
  String get syncUpdated {
    return Intl.message(
      'Subscription file updated',
      name: 'syncUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Updating a subscription file does not confirm that the running configuration has been applied.`
  String get syncNotApplied {
    return Intl.message(
      'Updating a subscription file does not confirm that the running configuration has been applied.',
      name: 'syncNotApplied',
      desc: '',
      args: [],
    );
  }

  /// `No subscriptions need updating`
  String get syncNothingToUpdate {
    return Intl.message(
      'No subscriptions need updating',
      name: 'syncNothingToUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Retry failed only`
  String get syncRetryFailed {
    return Intl.message(
      'Retry failed only',
      name: 'syncRetryFailed',
      desc: '',
      args: [],
    );
  }

  /// `Local configuration — no remote update`
  String get syncSkippedLocal {
    return Intl.message(
      'Local configuration — no remote update',
      name: 'syncSkippedLocal',
      desc: '',
      args: [],
    );
  }

  /// `Another update is in progress; result not available`
  String get syncSkippedBusy {
    return Intl.message(
      'Another update is in progress; result not available',
      name: 'syncSkippedBusy',
      desc: '',
      args: [],
    );
  }

  /// `Subscription removed`
  String get syncSourceRemoved {
    return Intl.message(
      'Subscription removed',
      name: 'syncSourceRemoved',
      desc: '',
      args: [],
    );
  }

  /// `Subscription source changed; start a new sync`
  String get syncSourceChanged {
    return Intl.message(
      'Subscription source changed; start a new sync',
      name: 'syncSourceChanged',
      desc: '',
      args: [],
    );
  }

  /// `Shared update`
  String get syncShared {
    return Intl.message(
      'Shared update',
      name: 'syncShared',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed`
  String get syncIssueNetwork {
    return Intl.message(
      'Connection failed',
      name: 'syncIssueNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Request timed out`
  String get syncIssueTimeout {
    return Intl.message(
      'Request timed out',
      name: 'syncIssueTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Server rejected authentication or permission`
  String get syncIssueAuth {
    return Intl.message(
      'Server rejected authentication or permission',
      name: 'syncIssueAuth',
      desc: '',
      args: [],
    );
  }

  /// `Server rate limit reached`
  String get syncIssueRateLimited {
    return Intl.message(
      'Server rate limit reached',
      name: 'syncIssueRateLimited',
      desc: '',
      args: [],
    );
  }

  /// `Server error`
  String get syncIssueServer {
    return Intl.message(
      'Server error',
      name: 'syncIssueServer',
      desc: '',
      args: [],
    );
  }

  /// `TLS or certificate error`
  String get syncIssueTls {
    return Intl.message(
      'TLS or certificate error',
      name: 'syncIssueTls',
      desc: '',
      args: [],
    );
  }

  /// `Invalid subscription response or configuration`
  String get syncIssueFormat {
    return Intl.message(
      'Invalid subscription response or configuration',
      name: 'syncIssueFormat',
      desc: '',
      args: [],
    );
  }

  /// `File could not be read or written`
  String get syncIssueIo {
    return Intl.message(
      'File could not be read or written',
      name: 'syncIssueIo',
      desc: '',
      args: [],
    );
  }

  /// `Could not sync this subscription`
  String get syncIssueUnknown {
    return Intl.message(
      'Could not sync this subscription',
      name: 'syncIssueUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Subscription {index}`
  String syncItemLabel(Object index) {
    return Intl.message(
      'Subscription $index',
      name: 'syncItemLabel',
      desc: '',
      args: [index],
    );
  }

  /// `Private subscription`
  String get syncSensitiveLabel {
    return Intl.message(
      'Private subscription',
      name: 'syncSensitiveLabel',
      desc: '',
      args: [],
    );
  }

  /// `Updated {count} subscriptions`
  String syncAllSucceeded(Object count) {
    return Intl.message(
      'Updated $count subscriptions',
      name: 'syncAllSucceeded',
      desc: '',
      args: [count],
    );
  }

  /// `Sync completed with skipped subscriptions`
  String get syncCompletedWithSkips {
    return Intl.message(
      'Sync completed with skipped subscriptions',
      name: 'syncCompletedWithSkips',
      desc: '',
      args: [],
    );
  }

  /// `Subscription changes`
  String get changesTitle {
    return Intl.message(
      'Subscription changes',
      name: 'changesTitle',
      desc: '',
      args: [],
    );
  }

  /// `View changes`
  String get changesView {
    return Intl.message(
      'View changes',
      name: 'changesView',
      desc: '',
      args: [],
    );
  }

  /// `Subscription nodes changed`
  String get changesFound {
    return Intl.message(
      'Subscription nodes changed',
      name: 'changesFound',
      desc: '',
      args: [],
    );
  }

  /// `No node changes`
  String get changesNone {
    return Intl.message(
      'No node changes',
      name: 'changesNone',
      desc: '',
      args: [],
    );
  }

  /// `Only node or policy group order changed`
  String get changesOrderOnly {
    return Intl.message(
      'Only node or policy group order changed',
      name: 'changesOrderOnly',
      desc: '',
      args: [],
    );
  }

  /// `Partial comparison: only reliably comparable content is included`
  String get changesPartial {
    return Intl.message(
      'Partial comparison: only reliably comparable content is included',
      name: 'changesPartial',
      desc: '',
      args: [],
    );
  }

  /// `First update: no previous baseline`
  String get changesFirstImport {
    return Intl.message(
      'First update: no previous baseline',
      name: 'changesFirstImport',
      desc: '',
      args: [],
    );
  }

  /// `Previous configuration is missing; changes are unknown`
  String get changesMissingBaseline {
    return Intl.message(
      'Previous configuration is missing; changes are unknown',
      name: 'changesMissingBaseline',
      desc: '',
      args: [],
    );
  }

  /// `Previous configuration cannot be compared reliably`
  String get changesInvalidBaseline {
    return Intl.message(
      'Previous configuration cannot be compared reliably',
      name: 'changesInvalidBaseline',
      desc: '',
      args: [],
    );
  }

  /// `Encrypted configuration: comparison unavailable`
  String get changesEncrypted {
    return Intl.message(
      'Encrypted configuration: comparison unavailable',
      name: 'changesEncrypted',
      desc: '',
      args: [],
    );
  }

  /// `Source changed; this comparison is no longer current`
  String get changesSourceChanged {
    return Intl.message(
      'Source changed; this comparison is no longer current',
      name: 'changesSourceChanged',
      desc: '',
      args: [],
    );
  }

  /// `Comparison limit reached; changes are unknown`
  String get changesResourceLimit {
    return Intl.message(
      'Comparison limit reached; changes are unknown',
      name: 'changesResourceLimit',
      desc: '',
      args: [],
    );
  }

  /// `Update completed; change comparison is unavailable`
  String get changesUnavailable {
    return Intl.message(
      'Update completed; change comparison is unavailable',
      name: 'changesUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Compares reliable inline nodes in the subscription file. Provider contents, scripts, overrides and the running configuration are outside this comparison.`
  String get changesScope {
    return Intl.message(
      'Compares reliable inline nodes in the subscription file. Provider contents, scripts, overrides and the running configuration are outside this comparison.',
      name: 'changesScope',
      desc: '',
      args: [],
    );
  }

  /// `Compared nodes: {before} → {after}`
  String changesTotals(Object before, Object after) {
    return Intl.message(
      'Compared nodes: $before → $after',
      name: 'changesTotals',
      desc: '',
      args: [before, after],
    );
  }

  /// `Added`
  String get changesAdded {
    return Intl.message('Added', name: 'changesAdded', desc: '', args: []);
  }

  /// `Removed`
  String get changesRemoved {
    return Intl.message('Removed', name: 'changesRemoved', desc: '', args: []);
  }

  /// `Configuration changed`
  String get changesModified {
    return Intl.message(
      'Configuration changed',
      name: 'changesModified',
      desc: '',
      args: [],
    );
  }

  /// `Renamed`
  String get changesRenamed {
    return Intl.message('Renamed', name: 'changesRenamed', desc: '', args: []);
  }

  /// `Possible impact`
  String get changesImpact {
    return Intl.message(
      'Possible impact',
      name: 'changesImpact',
      desc: '',
      args: [],
    );
  }

  /// `Saved selections may reference removed nodes`
  String get changesSavedRemoved {
    return Intl.message(
      'Saved selections may reference removed nodes',
      name: 'changesSavedRemoved',
      desc: '',
      args: [],
    );
  }

  /// `Saved selections reference changed nodes`
  String get changesSavedModified {
    return Intl.message(
      'Saved selections reference changed nodes',
      name: 'changesSavedModified',
      desc: '',
      args: [],
    );
  }

  /// `Policy groups changed`
  String get changesGroups {
    return Intl.message(
      'Policy groups changed',
      name: 'changesGroups',
      desc: '',
      args: [],
    );
  }

  /// `Policy group order changed`
  String get changesGroupOrder {
    return Intl.message(
      'Policy group order changed',
      name: 'changesGroupOrder',
      desc: '',
      args: [],
    );
  }

  /// `Static references may need review`
  String get changesReferences {
    return Intl.message(
      'Static references may need review',
      name: 'changesReferences',
      desc: '',
      args: [],
    );
  }

  /// `Manual nodes retained`
  String get changesManualKept {
    return Intl.message(
      'Manual nodes retained',
      name: 'changesManualKept',
      desc: '',
      args: [],
    );
  }

  /// `Some nodes match saved manual nodes, so node totals and changes cannot be confirmed.`
  String get changesManualMatchUnknown {
    return Intl.message(
      'Some nodes match saved manual nodes, so node totals and changes cannot be confirmed.',
      name: 'changesManualMatchUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Provider definitions changed; their internal nodes were not fetched or compared.`
  String get changesProviderDefinitions {
    return Intl.message(
      'Provider definitions changed; their internal nodes were not fetched or compared.',
      name: 'changesProviderDefinitions',
      desc: '',
      args: [],
    );
  }

  /// `Saved selection impact could not be confirmed.`
  String get changesSelectionImpactUnknown {
    return Intl.message(
      'Saved selection impact could not be confirmed.',
      name: 'changesSelectionImpactUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Static hints only. Saved selections do not confirm the active node or a runtime failure. No selections or rules were changed.`
  String get changesImpactScope {
    return Intl.message(
      'Static hints only. Saved selections do not confirm the active node or a runtime failure. No selections or rules were changed.',
      name: 'changesImpactScope',
      desc: '',
      args: [],
    );
  }

  /// `Showing up to {count} details. Totals include all compared nodes.`
  String changesTruncated(Object count) {
    return Intl.message(
      'Showing up to $count details. Totals include all compared nodes.',
      name: 'changesTruncated',
      desc: '',
      args: [count],
    );
  }

  /// `Private node`
  String get changesPrivateNode {
    return Intl.message(
      'Private node',
      name: 'changesPrivateNode',
      desc: '',
      args: [],
    );
  }

  /// `Previous name: {name}`
  String changesPreviousName(Object name) {
    return Intl.message(
      'Previous name: $name',
      name: 'changesPreviousName',
      desc: '',
      args: [name],
    );
  }

  /// `Sync completed; {count} subscriptions have changes`
  String changesSyncFound(Object count) {
    return Intl.message(
      'Sync completed; $count subscriptions have changes',
      name: 'changesSyncFound',
      desc: '',
      args: [count],
    );
  }

  /// `Sync completed; no node changes`
  String get changesSyncNone {
    return Intl.message(
      'Sync completed; no node changes',
      name: 'changesSyncNone',
      desc: '',
      args: [],
    );
  }

  /// `Server address changed`
  String get changesCategoryServer {
    return Intl.message(
      'Server address changed',
      name: 'changesCategoryServer',
      desc: '',
      args: [],
    );
  }

  /// `Port changed`
  String get changesCategoryPort {
    return Intl.message(
      'Port changed',
      name: 'changesCategoryPort',
      desc: '',
      args: [],
    );
  }

  /// `Protocol changed`
  String get changesCategoryProtocol {
    return Intl.message(
      'Protocol changed',
      name: 'changesCategoryProtocol',
      desc: '',
      args: [],
    );
  }

  /// `Authentication configuration changed`
  String get changesCategoryAuthentication {
    return Intl.message(
      'Authentication configuration changed',
      name: 'changesCategoryAuthentication',
      desc: '',
      args: [],
    );
  }

  /// `TLS configuration changed`
  String get changesCategoryTls {
    return Intl.message(
      'TLS configuration changed',
      name: 'changesCategoryTls',
      desc: '',
      args: [],
    );
  }

  /// `SNI configuration changed`
  String get changesCategorySni {
    return Intl.message(
      'SNI configuration changed',
      name: 'changesCategorySni',
      desc: '',
      args: [],
    );
  }

  /// `ALPN configuration changed`
  String get changesCategoryAlpn {
    return Intl.message(
      'ALPN configuration changed',
      name: 'changesCategoryAlpn',
      desc: '',
      args: [],
    );
  }

  /// `Reality configuration changed`
  String get changesCategoryReality {
    return Intl.message(
      'Reality configuration changed',
      name: 'changesCategoryReality',
      desc: '',
      args: [],
    );
  }

  /// `Transport configuration changed`
  String get changesCategoryTransport {
    return Intl.message(
      'Transport configuration changed',
      name: 'changesCategoryTransport',
      desc: '',
      args: [],
    );
  }

  /// `WebSocket configuration changed`
  String get changesCategoryWebSocket {
    return Intl.message(
      'WebSocket configuration changed',
      name: 'changesCategoryWebSocket',
      desc: '',
      args: [],
    );
  }

  /// `gRPC configuration changed`
  String get changesCategoryGrpc {
    return Intl.message(
      'gRPC configuration changed',
      name: 'changesCategoryGrpc',
      desc: '',
      args: [],
    );
  }

  /// `UDP configuration changed`
  String get changesCategoryUdp {
    return Intl.message(
      'UDP configuration changed',
      name: 'changesCategoryUdp',
      desc: '',
      args: [],
    );
  }

  /// `Dialer or proxy reference changed`
  String get changesCategoryDialer {
    return Intl.message(
      'Dialer or proxy reference changed',
      name: 'changesCategoryDialer',
      desc: '',
      args: [],
    );
  }

  /// `Node configuration changed`
  String get changesCategoryOther {
    return Intl.message(
      'Node configuration changed',
      name: 'changesCategoryOther',
      desc: '',
      args: [],
    );
  }

  /// `Compared nodes before update`
  String get changesBeforeCount {
    return Intl.message(
      'Compared nodes before update',
      name: 'changesBeforeCount',
      desc: '',
      args: [],
    );
  }

  /// `Compared nodes after update`
  String get changesAfterCount {
    return Intl.message(
      'Compared nodes after update',
      name: 'changesAfterCount',
      desc: '',
      args: [],
    );
  }

  /// `Search and filters cover only the {count} retained details. Summary totals also include changes outside this list.`
  String changesFilterScope(Object count) {
    return Intl.message(
      'Search and filters cover only the $count retained details. Summary totals also include changes outside this list.',
      name: 'changesFilterScope',
      desc: '',
      args: [count],
    );
  }

  /// `No matches among retained details. Other changes may be outside the detail limit.`
  String get changesNoRetainedMatches {
    return Intl.message(
      'No matches among retained details. Other changes may be outside the detail limit.',
      name: 'changesNoRetainedMatches',
      desc: '',
      args: [],
    );
  }

  /// `No matching change details`
  String get changesNoMatches {
    return Intl.message(
      'No matching change details',
      name: 'changesNoMatches',
      desc: '',
      args: [],
    );
  }

  /// `Node configurations changed: {count}`
  String aggregateDiffNodesChanged(Object count) {
    return Intl.message(
      'Node configurations changed: $count',
      name: 'aggregateDiffNodesChanged',
      desc: '',
      args: [count],
    );
  }

  /// `Groups changed: {count}`
  String aggregateDiffGroupsChanged(Object count) {
    return Intl.message(
      'Groups changed: $count',
      name: 'aggregateDiffGroupsChanged',
      desc: '',
      args: [count],
    );
  }

  /// `Order changed: nodes {nodes}, groups {groups}, members {members}, rules {rules}`
  String aggregateDiffOrderChanged(
    Object nodes,
    Object groups,
    Object members,
    Object rules,
  ) {
    return Intl.message(
      'Order changed: nodes $nodes, groups $groups, members $members, rules $rules',
      name: 'aggregateDiffOrderChanged',
      desc: '',
      args: [nodes, groups, members, rules],
    );
  }

  /// `Some provider content was unavailable from the local cache; this preview is partial.`
  String get aggregatePreviewLimited {
    return Intl.message(
      'Some provider content was unavailable from the local cache; this preview is partial.',
      name: 'aggregatePreviewLimited',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'fa'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ko'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'TC'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
