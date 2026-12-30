// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(role) => "Add ${role} candidate";

  static String m1(role) => "Add ${role} backup candidate";

  static String m2(added, removed) => "Groups +${added} / -${removed}";

  static String m3(count) => "Groups changed: ${count}";

  static String m4(added, removed) => "Nodes +${added} / -${removed}";

  static String m5(count) => "Node configurations changed: ${count}";

  static String m6(nodes, groups, members, rules) =>
      "Order changed: nodes ${nodes}, groups ${groups}, members ${members}, rules ${rules}";

  static String m7(added, removed) => "Rules +${added} / -${removed}";

  static String m8(count) => "${count} group references dropped";

  static String m9(count) => "${count} rules dropped";

  static String m10(from, to) => "${from} → ${to}";

  static String m11(date) => "Updated ${date}";

  static String m12(alias) => "${alias} auto";

  static String m13(alias) => "${alias} nodes";

  static String m14(count) => "The override script will see ${count} nodes";

  static String m15(count) => "${count} rule providers skipped";

  static String m16(names) =>
      "Remove this subscription from these aggregates before deleting it: ${names}";

  static String m17(nodes, groups, rules) =>
      "${nodes} nodes · ${groups} groups · ${rules} rules";

  static String m18(completed, total) => "Checking (${completed}/${total})…";

  static String m19(count) => "Successfully imported ${count} node(s)";

  static String m20(hop) => "🔗 Dialer: ${hop}";

  static String m21(name) => "Dialer: ${name}";

  static String m22(index) => "Relay ${index}";

  static String m23(server, port) => "Residential ${server}:${port}";

  static String m24(count) =>
      "Search and filters cover only the ${count} retained details. Summary totals also include changes outside this list.";

  static String m25(name) => "Previous name: ${name}";

  static String m26(count) =>
      "Sync completed; ${count} subscriptions have changes";

  static String m27(before, after) => "Compared nodes: ${before} → ${after}";

  static String m28(count) =>
      "Showing up to ${count} details. Totals include all compared nodes.";

  static String m29(count) => "Cleared ${count} invalid nodes";

  static String m30(name) =>
      "Are you sure you want to delete node \"${name}\"?";

  static String m31(error) => "Failed to create group: ${error}";

  static String m32(name) =>
      "Blank group \"${name}\" created, please add nodes";

  static String m33(count) =>
      "${Intl.plural(count, one: 'day', other: 'days')}";

  static String m34(label) => "Delete selected ${label}?";

  static String m35(label) => "Delete current ${label}?";

  static String m36(field) =>
      "Invalid DNS configuration at ${field}. Check the YAML structure, field names and value types.";

  static String m37(feature) =>
      "Could not fully restore ${feature} configuration. Stop the service and retry.";

  static String m38(feature) =>
      "Could not apply ${feature} configuration. The previous configuration was restored.";

  static String m39(feature) =>
      "Could not save ${feature} configuration. Changes were not applied.";

  static String m40(details) => "Connection failed: ${details}";

  static String m41(node) =>
      "Node ${node} is associated with a failure rate above 60% in its recent events.";

  static String m42(result) =>
      "${result} A direct test does not verify the upstream chain. Start the service to test the selected node.";

  static String m43(node) =>
      "Entry node ${node} is unavailable. Select it again.";

  static String m44(hop) => "Restore connectivity at hop ${hop} first.";

  static String m45(details) => "Google connectivity check failed: ${details}";

  static String m46(name) =>
      "Policy group ${name} has a static exclusion filter. Use it as the entry group.";

  static String m47(details, hop) =>
      "Hop ${hop} failed (${details}), preventing the downstream chain from connecting.";

  static String m48(role) => "Select the node for ${role}.";

  static String m49(hop, node) =>
      "Hop ${hop} cannot use a reserved system or chain group name: ${node}";

  static String m50(hop, node) =>
      "Hop ${hop} node ${node} is not in the available proxy list.";

  static String m51(first, node, second) =>
      "Hops ${first} and ${second} cannot use the same node: ${node}";

  static String m52(node, role) =>
      "Failures are highly correlated with ${role}: ${node}";

  static String m53(details) =>
      "The chain transport works, but the public IP service timed out or is unavailable: ${details}";

  static String m54(entry, exit) =>
      "The entry node ${entry} for exit node ${exit} is missing.";

  static String m55(name) =>
      "The generated name conflicts with the existing configuration: ${name}";

  static String m56(node) => "Node ${node} could not connect or authenticate.";

  static String m57(node) =>
      "Node ${node} failed to connect or complete its handshake.";

  static String m58(name) => "Proxy node not found: ${name}";

  static String m59(node) => "Node ${node} timed out.";

  static String m60(details) => "The check failed: ${details}";

  static String m61(details) => "The chain topology is invalid: ${details}";

  static String m62(node, role) =>
      "${role} node ${node} is no longer in this profile. Select it again.";

  static String m63(name) => "Proxy provider not found: ${name}";

  static String m64(details) =>
      "The proxy chain contains a dependency cycle: ${details}";

  static String m65(attempt, total) => "Checking (${attempt}/${total})…";

  static String m66(attempts) => "The check failed after ${attempts} attempts.";

  static String m67(attempt, seconds, total) =>
      "Network instability. Retrying in ${seconds} s (${attempt}/${total})…";

  static String m68(targets) =>
      "Some targets are restricted (${targets}). Basic connectivity works; use the available services as needed.";

  static String m69(hop) =>
      "This hop cannot connect because upstream hop ${hop} failed.";

  static String m70(details) => "WARP check failed: ${details}";

  static String m71(node) =>
      "WARP entry node ${node} is missing or creates a cycle.";

  static String m72(status) =>
      "Cloudflare registration failed (HTTP ${status}).";

  static String m73(label) => "${label} cannot be empty";

  static String m74(label) => "${label} already exists";

  static String m75(reason) => "Failover failed: ${reason}";

  static String m76(node) => "Failover succeeded, switched to [${node}]";

  static String m77(count) =>
      "${Intl.plural(count, one: 'hour', other: 'hours')}";

  static String m78(count) => "Imported ${count} landing proxy nodes";

  static String m79(helperServiceName) =>
      "An older Fluxora helper service is registered against a user-writable directory. That layout is unsafe and this installer will not overwrite it.\n\nNothing was changed. To repair it, run these commands in an administrator prompt, then install again:\n\n    sc stop ${helperServiceName}\n    sc delete ${helperServiceName}\n\nExisting service binary:";

  static String m80(displayName) => "Shutting down running ${displayName}…";

  static String m81(count) => "${count}";

  static String m82(count) => "${count} profiles";

  static String m83(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m84(count) =>
      "${Intl.plural(count, one: 'month', other: 'months')}";

  static String m85(name) => "Node added: ${name}";

  static String m86(count) => "Delete ${count} nodes that failed the last test";

  static String m87(name) => "Node deleted: ${name}";

  static String m88(count) => "${count} nodes deleted";

  static String m89(name) => "Edit ${name}";

  static String m90(count) => "Delete ${count} duplicate nodes";

  static String m91(count) => "${count} duplicate groups found";

  static String m92(name) => "Node management · ${name}";

  static String m93(proto) => "e.g. Hong Kong 01 - ${proto}";

  static String m94(done, total) => "Testing ${done}/${total}";

  static String m95(label) => "No ${label}";

  static String m96(label) => "${label} must be a number";

  static String m97(from, to) =>
      "Port ${from} is in use; using ${to} for this session";

  static String m98(label) =>
      "${label} must be between 1024 and 49151, 0 to disable";

  static String m99(name) => "Pre-proxy & Landing Proxy · ${name}";

  static String m100(statusCode) =>
      "Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: ${statusCode} )";

  static String m101(count) =>
      "${Intl.plural(count, one: '${count} day ago', other: '${count} days ago')}";

  static String m102(count) =>
      "${Intl.plural(count, one: '${count} hour ago', other: '${count} hours ago')}";

  static String m103(count) =>
      "${Intl.plural(count, one: '${count} minute ago', other: '${count} minutes ago')}";

  static String m104(count) =>
      "${Intl.plural(count, one: '${count} month ago', other: '${count} months ago')}";

  static String m105(count) =>
      "${Intl.plural(count, one: '${count} year ago', other: '${count} years ago')}";

  static String m106(count) => "${count} items selected";

  static String m107(error) => "Check failed: ${error}";

  static String m108(name) => "Still using: ${name}";

  static String m109(count) => "Updated ${count} subscriptions";

  static String m110(index) => "Subscription ${index}";

  static String m111(completed, total) => "Completed ${completed} / ${total}";

  static String m112(total, success, failed, skipped) =>
      "Requested ${total} · Updated ${success} · Failed ${failed} · Skipped ${skipped}";

  static String m113(value0) => "${value0} answers";

  static String m114(value0) =>
      "${value0}\nApp queries use this provider without fallback. Only its address uses network DNS. Other profile, script and WARP DNS settings are temporarily suspended and preserved. LAN names may be unavailable. System DoT validation is not confirmed here.";

  static String m115(number) => "Application ${number}";

  static String m116(value0) => "Cache ${value0}";

  static String m117(name, source) => "${name} (source: ${source})";

  static String m118(average, best) =>
      "Response latency: best ${best} ms · average ${average} ms";

  static String m119(count, names) => "Nodes detected: ${count} · ${names}";

  static String m120(name, role) =>
      "Probe failed for ${role} (${name}); this segment is unavailable.";

  static String m121(action) =>
      "Tap “${action}” below to start the health check.";

  static String m122(value0) => "${value0} changes";

  static String m123(path) =>
      "This node or group name is already defined at ${path}.";

  static String m124(column, line) => "Line ${line}, column ${column}";

  static String m125(count, outcome) => "${outcome} · Findings: ${count}";

  static String m126(value0) => "Display is limited; ${value0} total changes.";

  static String m127(feature) =>
      "${feature} identity is invalid or duplicated.";

  static String m128(item, limit) => "${item} exceeds the ${limit} limit.";

  static String m129(limit) => "The backup exceeds the ${limit} limit.";

  static String m130(feature) => "${feature} metadata is invalid.";

  static String m131(milliseconds) =>
      "The core did not become ready within ${milliseconds} ms.";

  static String m132(details, operation) =>
      "WebDAV ${operation} failed: ${details}";

  static String m133(attempts) =>
      "A new backup could not be confirmed on the server after ${attempts} attempts.";

  static String m134(coreName, appName) =>
      "Unable to authorize ${coreName}. If macOS blocks the app, run: xattr -dr com.apple.quarantine /Applications/${appName}.app";

  static String m135(resources, settings) =>
      "MRS rules are not cached. Connect to the Internet and download MRS in ${settings} > ${resources}, then retry.";

  static String m136(value0) =>
      "Node exclusions would empty group ${value0}. Narrow the match.";

  static String m137(value0) =>
      "Fluxora proxy usage on this device reached ${value0}% of your reminder quota.";

  static String m138(value0) =>
      "Icon sets could not be read; saved data was left untouched: ${value0}";

  static String m139(value) => "${value} ms";

  static String m140(value0) => "More differences (${value0})";

  static String m141(value0) => "${value0} more issues.";

  static String m142(value0) => "More profiles (${value0})";

  static String m143(value0) => "Network repair failed: ${value0}";

  static String m144(value0) => "Node · 0${value0}";

  static String m145(value0) => "Observed terminal: ${value0}";

  static String m146(value0) => "${value0} padding bytes";

  static String m147(value0) => "${value0} preflight findings";

  static String m148(value0) => "Could not change process priority: ${value0}";

  static String m149(value0, value1) =>
      "${value0} profiles · ${value1} scripts";

  static String m150(value0) =>
      "Multiple providers contain [${value0}]. Use a separate group or add a node prefix.";

  static String m151(value0) =>
      "The selected node has a dependency cycle: ${value0}";

  static String m152(value0) =>
      "Node [${value0}] is no longer in the subscription. Select it again.";

  static String m153(reason) => "Could not start: ${reason}";

  static String m154(value0) => "${value0} records found";

  static String m155(name) => "Script \"${name}\" has no saved content.";

  static String m156(value0) => "Script excerpt: ${value0}";

  static String m157(value0) => "Show more (${value0})";

  static String m158(value0) => "Use group ${value0}";

  static String m159(id) => "Device ready (ID: ${id}); tap to regenerate.";

  static String m160(endpoint, mtu, reserved) =>
      "Endpoint: ${endpoint} · MTU: ${mtu} · Reserved: ${reserved}";

  static String m161(license) => "👑 WARP+ (active): ${license}";

  static String m162(rule) =>
      "Enter one complete Clash rule per line, for example:\n${rule}";

  static String m163(count) => "Configured rules: ${count}";

  static String m164(count) => "Custom rules saved: ${count}";

  static String m165(done, total) =>
      "Probing Cloudflare endpoints… ${done}/${total}";

  static String m166(node) => "✈️ Selected entry node: ${node}";

  static String m167(label) => "${label} must be a URL";

  static String m168(label) => "Copied ${label}";

  static String m169(colo, ip) =>
      "🎉 Diagnostics passed. WARP is active (colo: ${colo}, exit: ${ip})";

  static String m170(name) => "Dialer set to ${name}";

  static String m171(code) => "Edge node ${code}";

  static String m172(ip) => "Using the fastest node: ${ip}";

  static String m173(ip) => "Using ${ip}";

  static String m174(ip) =>
      "Note: connected to exit ${ip} but no WARP signature was found - check the dialer";

  static String m175(loc) => "Region: ${loc}";

  static String m176(label) => "Switched to ${label}";

  static String m177(count) =>
      "${Intl.plural(count, one: 'year', other: 'years')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Access Control"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Only route selected apps through VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Configure per-app access allowlist/blocklist",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude selected apps from VPN",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Switch Mode"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("System Proxy"),
    "action_start": MessageLookupByLibrary.simpleMessage("Start/Stop"),
    "action_tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Show/Hide"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addLandingProxy": MessageLookupByLibrary.simpleMessage(
      "Add Landing Proxy",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Add Profile"),
    "addRoleCandidate": m0,
    "addRoleFallbackCandidate": m1,
    "addRule": MessageLookupByLibrary.simpleMessage("Add Rule"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("Add Forwarding"),
    "addUser": MessageLookupByLibrary.simpleMessage("Add User"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Append to Original Rules",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressHelp": MessageLookupByLibrary.simpleMessage(
      "WebDAV server address",
    ),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid WebDAV address",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Admin Auto-Launch",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Auto-start with admin privileges",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage(
      "Advanced Settings",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Age Key Generation",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519 Key pair generated, please keep it safe",
    ),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "Age Private Key",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter a correct Age private key first",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age Public Key"),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Age Secret Key (Optional)",
    ),
    "aggregateAddDescription": MessageLookupByLibrary.simpleMessage(
      "Combine a base profile with nodes from other subscriptions",
    ),
    "aggregateApplyNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "Apply member node edits",
    ),
    "aggregateBaseProfile": MessageLookupByLibrary.simpleMessage(
      "Base subscription",
    ),
    "aggregateCollapseSources": MessageLookupByLibrary.simpleMessage(
      "Collapse source subscriptions",
    ),
    "aggregateConflicts": MessageLookupByLibrary.simpleMessage(
      "Merge conflicts",
    ),
    "aggregateCurrent": MessageLookupByLibrary.simpleMessage("Current"),
    "aggregateCustom": MessageLookupByLibrary.simpleMessage("Custom merge"),
    "aggregateCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Always merge nodes; choose whether to merge groups, rules and rule providers",
    ),
    "aggregateDefault": MessageLookupByLibrary.simpleMessage(
      "Defaults for new aggregates",
    ),
    "aggregateDelete": MessageLookupByLibrary.simpleMessage("Delete aggregate"),
    "aggregateDesc": MessageLookupByLibrary.simpleMessage(
      "Merge nodes from multiple subscriptions into one aggregate group",
    ),
    "aggregateDiff": MessageLookupByLibrary.simpleMessage(
      "Changes since last apply",
    ),
    "aggregateDiffGroups": m2,
    "aggregateDiffGroupsChanged": m3,
    "aggregateDiffNodes": m4,
    "aggregateDiffNodesChanged": m5,
    "aggregateDiffOrderChanged": m6,
    "aggregateDiffRules": m7,
    "aggregateDroppedProxies": m8,
    "aggregateDroppedRules": m9,
    "aggregateExpandSources": MessageLookupByLibrary.simpleMessage(
      "Expand source subscriptions",
    ),
    "aggregateFixAliases": MessageLookupByLibrary.simpleMessage(
      "Fix duplicate aliases",
    ),
    "aggregateFixAliasesDone": MessageLookupByLibrary.simpleMessage(
      "Aliases updated",
    ),
    "aggregateFollowGlobalScript": MessageLookupByLibrary.simpleMessage(
      "Follow global script",
    ),
    "aggregateFullMerge": MessageLookupByLibrary.simpleMessage("Full merge"),
    "aggregateFullMergeDesc": MessageLookupByLibrary.simpleMessage(
      "Merge nodes, groups, rules and scripts; rename conflicts with the member prefix",
    ),
    "aggregateGroupAuto": MessageLookupByLibrary.simpleMessage(
      "Aggregate auto",
    ),
    "aggregateGroupNodes": MessageLookupByLibrary.simpleMessage(
      "Aggregate nodes",
    ),
    "aggregateGroupRenamed": m10,
    "aggregateHideSources": MessageLookupByLibrary.simpleMessage(
      "Group sources in the subscription list",
    ),
    "aggregateHideSourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Sources stay available and can be managed under the aggregate card.",
    ),
    "aggregateJoin": MessageLookupByLibrary.simpleMessage(
      "Join the aggregate group",
    ),
    "aggregateJoinDesc": MessageLookupByLibrary.simpleMessage(
      "Merges this profile\'s nodes into the aggregate group",
    ),
    "aggregateLastUpdated": m11,
    "aggregateManage": MessageLookupByLibrary.simpleMessage("Manage aggregate"),
    "aggregateMemberAuto": m12,
    "aggregateMemberGroup": m13,
    "aggregateMemberScript": MessageLookupByLibrary.simpleMessage(
      "Member script",
    ),
    "aggregateMemberScriptNote": MessageLookupByLibrary.simpleMessage(
      "Member scripts run only when that profile has script override enabled; node-pool mode does not merge member rules or groups.",
    ),
    "aggregateMembers": MessageLookupByLibrary.simpleMessage("Members"),
    "aggregateMergeGroups": MessageLookupByLibrary.simpleMessage(
      "Merge member groups",
    ),
    "aggregateMergeMemberScripts": MessageLookupByLibrary.simpleMessage(
      "Apply member scripts",
    ),
    "aggregateMergeNodes": MessageLookupByLibrary.simpleMessage(
      "Single aggregate group (including current subscription)",
    ),
    "aggregateMergeRuleProviders": MessageLookupByLibrary.simpleMessage(
      "Merge member rule providers",
    ),
    "aggregateMergeRules": MessageLookupByLibrary.simpleMessage(
      "Merge member rules",
    ),
    "aggregateMode": MessageLookupByLibrary.simpleMessage("Merge mode"),
    "aggregateName": MessageLookupByLibrary.simpleMessage("Aggregate name"),
    "aggregateNew": MessageLookupByLibrary.simpleMessage("New aggregate"),
    "aggregateNoConflicts": MessageLookupByLibrary.simpleMessage(
      "No conflicts",
    ),
    "aggregateNoDiff": MessageLookupByLibrary.simpleMessage("No changes"),
    "aggregateNoMembers": MessageLookupByLibrary.simpleMessage(
      "No subscription has joined the aggregate yet",
    ),
    "aggregateNodePool": MessageLookupByLibrary.simpleMessage("Node pool"),
    "aggregateNodePoolDesc": MessageLookupByLibrary.simpleMessage(
      "Add member nodes to the base subscription\'s groups and keep its rules",
    ),
    "aggregateNodesOffHint": MessageLookupByLibrary.simpleMessage(
      "Off shows separate node selection and automatic selection groups",
    ),
    "aggregateNotCurrent": MessageLookupByLibrary.simpleMessage("Member"),
    "aggregateOverride": MessageLookupByLibrary.simpleMessage(
      "Aggregate override",
    ),
    "aggregateOverrideHint": MessageLookupByLibrary.simpleMessage(
      "Applied after merge and script",
    ),
    "aggregatePrefix": MessageLookupByLibrary.simpleMessage(
      "Aggregate prefix (empty uses the profile name)",
    ),
    "aggregatePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Could not build the effective config",
    ),
    "aggregatePreviewGroups": MessageLookupByLibrary.simpleMessage("Groups"),
    "aggregatePreviewHint": MessageLookupByLibrary.simpleMessage(
      "This is the final config handed to the kernel",
    ),
    "aggregatePreviewLimited": MessageLookupByLibrary.simpleMessage(
      "Some provider content was unavailable from the local cache; this preview is partial.",
    ),
    "aggregatePreviewNodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "aggregatePreviewNote": MessageLookupByLibrary.simpleMessage(
      "Ports, TUN and DNS always come from the current app settings.",
    ),
    "aggregatePreviewOverview": MessageLookupByLibrary.simpleMessage(
      "Overview",
    ),
    "aggregatePreviewRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "aggregatePreviewSensitive": MessageLookupByLibrary.simpleMessage(
      "This YAML contains passwords and keys. Be careful when copying or sharing.",
    ),
    "aggregatePreviewSourceYaml": MessageLookupByLibrary.simpleMessage(
      "Source YAML",
    ),
    "aggregatePreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Effective preview",
    ),
    "aggregatePreviewYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "aggregateProfiles": MessageLookupByLibrary.simpleMessage("Aggregates"),
    "aggregateRename": MessageLookupByLibrary.simpleMessage("Rename aggregate"),
    "aggregateScriptAfter": MessageLookupByLibrary.simpleMessage(
      "After merge (recommended)",
    ),
    "aggregateScriptAfterDesc": MessageLookupByLibrary.simpleMessage(
      "Merge all nodes first, then run the override script once over the combined config",
    ),
    "aggregateScriptBefore": MessageLookupByLibrary.simpleMessage(
      "Before merge",
    ),
    "aggregateScriptOff": MessageLookupByLibrary.simpleMessage(
      "The override script is not enabled",
    ),
    "aggregateScriptSees": m14,
    "aggregateScriptTiming": MessageLookupByLibrary.simpleMessage(
      "Script timing",
    ),
    "aggregateSharedSettings": MessageLookupByLibrary.simpleMessage(
      "Aggregates currently share the same merge settings",
    ),
    "aggregateSkippedProviders": m15,
    "aggregateSourceInUse": m16,
    "aggregateSourceMissing": MessageLookupByLibrary.simpleMessage(
      "Source subscription missing",
    ),
    "aggregateStats": m17,
    "aggregateStatsFailed": MessageLookupByLibrary.simpleMessage(
      "Could not read this profile",
    ),
    "aggregateTitle": MessageLookupByLibrary.simpleMessage(
      "Aggregate profiles",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" ago"),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApps": MessageLookupByLibrary.simpleMessage("All Apps"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("Allocated"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("Allow Bypassing VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Allow specific apps to bypass VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Allow LAN"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Allow LAN access to proxy",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "Already in whitelist",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("Title Buttons"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Always show the title bar buttons in the top-right corner",
    ),
    "amneziaObfsParams": MessageLookupByLibrary.simpleMessage(
      "AmneziaWG 2/3 obfuscation parameters (Jc / Jmin / Jmax / S1 / S2 / H1-H4)",
    ),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "App Access Control",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("App-related settings"),
    "application": MessageLookupByLibrary.simpleMessage("Application"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Modify application settings",
    ),
    "ascending": MessageLookupByLibrary.simpleMessage("Ascending"),
    "authorized": MessageLookupByLibrary.simpleMessage("Authorized"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto Check Updates",
    ),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Check updates on app launch",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Auto-Close Connections",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Close connections when switching nodes",
    ),
    "autoDelayTest": MessageLookupByLibrary.simpleMessage(
      "Auto delay test on start",
    ),
    "autoDelayTestDesc": MessageLookupByLibrary.simpleMessage(
      "After the service starts, run one delay test on the current node or chain",
    ),
    "autoInjectGroups": MessageLookupByLibrary.simpleMessage(
      "Add to policy groups",
    ),
    "autoInjectGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "Add enabled landing proxies to policy groups",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Auto Launch"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Launch on system startup",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Auto Run"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Connect on app launch",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("Auto Scroll"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Auto Set System DNS",
    ),
    "autoSetSystemDnsUnsupported": MessageLookupByLibrary.simpleMessage(
      "Automatic DNS needs systemd-resolved (resolvectl), which this system does not provide.",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto Update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto update interval (min)",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Backup & Restore",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Sync data via WebDAV or locally",
    ),
    "backupCheckDetails": MessageLookupByLibrary.simpleMessage("Check details"),
    "backupDeviceAccess": MessageLookupByLibrary.simpleMessage(
      "Device keys stay local. Reauthorize Mesh and protected WebDAV accounts on a new device.",
    ),
    "backupManualConflict": MessageLookupByLibrary.simpleMessage(
      "Local source conflicts · merging is blocked. Replacing overwrites these sources.",
    ),
    "backupManualRestorable": MessageLookupByLibrary.simpleMessage(
      "Manual sources to restore",
    ),
    "backupManualSkipped": MessageLookupByLibrary.simpleMessage(
      "Not portable · no unique matching node",
    ),
    "backupPartialHint": MessageLookupByLibrary.simpleMessage(
      "Only profiles that pass the checks will be merged. Damaged or missing profiles, aggregates, scripts and other settings will be skipped.",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("Backup password"),
    "backupPreviewValidProfiles": MessageLookupByLibrary.simpleMessage(
      "Preview usable profiles",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Backup Successful"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Core Configuration"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Global core settings",
    ),
    "batchCheckingProgress": m18,
    "batchImportLinks": MessageLookupByLibrary.simpleMessage(
      "Batch import links",
    ),
    "batchImportParseFailed": MessageLookupByLibrary.simpleMessage(
      "No valid node link could be parsed. Please check the format.",
    ),
    "batchImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "Paste node share links or node config (YAML/JSON) here...",
    ),
    "batchImportShareLinks": MessageLookupByLibrary.simpleMessage(
      "Batch import share links",
    ),
    "batchImportSuccess": m19,
    "batchImportSupportHint": MessageLookupByLibrary.simpleMessage(
      "Supports single/multi-line links or YAML/JSON node snippets:",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Battery Optimization",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Request battery optimization whitelist",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "blacklist": MessageLookupByLibrary.simpleMessage("Blacklist"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Blacklist Mode"),
    "blockComment": MessageLookupByLibrary.simpleMessage("Comment"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass Domain"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Active only when System Proxy is on",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Bypass Private Network",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Automatically bypass private network IP addresses",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("Cache Algorithm"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Cache corrupted. Clear it?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Camera Permission Denied",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Camera permission is required to scan QR codes. Please grant it in settings.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Show System Apps",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Deselect All"),
    "cardFollowMain": MessageLookupByLibrary.simpleMessage(
      "Follow main selector",
    ),
    "cardHopValue": m20,
    "cardNodeSelect": MessageLookupByLibrary.simpleMessage("Choose a node"),
    "cardSelect": MessageLookupByLibrary.simpleMessage("Select"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("All"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("China Direct"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("Crypto"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("Developer"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("Gaming Center"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("Social Platforms"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "chainAddRelay": MessageLookupByLibrary.simpleMessage("Add relay server"),
    "chainAddRelayDesc": MessageLookupByLibrary.simpleMessage(
      "Inserts a relay at the end of the chain, before the exit",
    ),
    "chainAvgLatency": MessageLookupByLibrary.simpleMessage("Avg Latency"),
    "chainCreateSupportPackage": MessageLookupByLibrary.simpleMessage(
      "Create Support Package",
    ),
    "chainCreatingPackage": MessageLookupByLibrary.simpleMessage("Creating..."),
    "chainDecisionSupport": MessageLookupByLibrary.simpleMessage(
      "Decision Support",
    ),
    "chainDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "chainDeleteHop": MessageLookupByLibrary.simpleMessage("Remove this hop"),
    "chainDeviceSide": MessageLookupByLibrary.simpleMessage("On device"),
    "chainDiagnosticPackage": MessageLookupByLibrary.simpleMessage(
      "Diagnostic Package",
    ),
    "chainDiagnosticTitle": MessageLookupByLibrary.simpleMessage(
      "Chain Diagnostic",
    ),
    "chainDiagnostics": MessageLookupByLibrary.simpleMessage("Diagnostics"),
    "chainDiagnosticsFailed": MessageLookupByLibrary.simpleMessage(
      "The last probe failed; open for what it actually tested.",
    ),
    "chainDiagnosticsOk": MessageLookupByLibrary.simpleMessage(
      "A probe ran; open for the topology it used.",
    ),
    "chainDialerValue": m21,
    "chainDisabled": MessageLookupByLibrary.simpleMessage("Off"),
    "chainEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "chainEditLanding": MessageLookupByLibrary.simpleMessage(
      "Edit landing proxy",
    ),
    "chainEnabled": MessageLookupByLibrary.simpleMessage("Chain proxy enabled"),
    "chainEnterServer": MessageLookupByLibrary.simpleMessage(
      "Enter the server address first",
    ),
    "chainEnterServerHint": MessageLookupByLibrary.simpleMessage(
      "Enter the server address",
    ),
    "chainEventsLabel": MessageLookupByLibrary.simpleMessage("Events"),
    "chainExportReport": MessageLookupByLibrary.simpleMessage("Export Report"),
    "chainExporting": MessageLookupByLibrary.simpleMessage("Exporting..."),
    "chainFailed": MessageLookupByLibrary.simpleMessage("Failed"),
    "chainFailuresLabel": MessageLookupByLibrary.simpleMessage("Failures"),
    "chainFollowMain": MessageLookupByLibrary.simpleMessage(
      "Follow main selector",
    ),
    "chainGeneratedOn": MessageLookupByLibrary.simpleMessage("Generated on"),
    "chainHealthLabel": MessageLookupByLibrary.simpleMessage("Health"),
    "chainHealthScore": MessageLookupByLibrary.simpleMessage("Health Score"),
    "chainHelpHop": MessageLookupByLibrary.simpleMessage(
      "• Dialer (hop): the first relay the device connects to, carrying the first leg of the route.",
    ),
    "chainHelpMultiHop": MessageLookupByLibrary.simpleMessage(
      "• Multi-hop: traffic is routed in stages through the dialer and the landing node, so the topology stays decoupled.",
    ),
    "chainHelpTitle": MessageLookupByLibrary.simpleMessage(
      "What are the dialer and the landing node?",
    ),
    "chainHopExitNode": MessageLookupByLibrary.simpleMessage(
      "Hop 3 (exit node)",
    ),
    "chainHopIncomplete": MessageLookupByLibrary.simpleMessage(
      "Incomplete three-hop chain: select a relay node and an exit node",
    ),
    "chainHopMode": MessageLookupByLibrary.simpleMessage("Chain Hops"),
    "chainHopModeDesc": MessageLookupByLibrary.simpleMessage(
      "Two hops: entry hop → landing exit. Three hops inserts an additional relay node.",
    ),
    "chainHopNotSelected": MessageLookupByLibrary.simpleMessage("Not selected"),
    "chainHopRelayNode": MessageLookupByLibrary.simpleMessage(
      "Hop 2 (relay node)",
    ),
    "chainHopUnavailable": MessageLookupByLibrary.simpleMessage(
      "Could not read the list of available nodes, so node availability could not be verified",
    ),
    "chainInheritDefault": MessageLookupByLibrary.simpleMessage(
      "Empty uses the global default dialer",
    ),
    "chainIntelAnalytics": MessageLookupByLibrary.simpleMessage(
      "Intelligence Analytics",
    ),
    "chainIpOrDomain": MessageLookupByLibrary.simpleMessage("IP or domain"),
    "chainLandingProxyNone": MessageLookupByLibrary.simpleMessage(
      "Default (none)",
    ),
    "chainMainTargets": MessageLookupByLibrary.simpleMessage(
      "Connectivity to common services",
    ),
    "chainNeedLanding": MessageLookupByLibrary.simpleMessage(
      "Add and enable at least one landing proxy first",
    ),
    "chainNoMatch": MessageLookupByLibrary.simpleMessage(
      "No nodes match the filter",
    ),
    "chainNoResidential": MessageLookupByLibrary.simpleMessage(
      "No landing residential node yet",
    ),
    "chainNodeDeviceApp": MessageLookupByLibrary.simpleMessage("Device app"),
    "chainNodeGroupNodes": MessageLookupByLibrary.simpleMessage("Group nodes"),
    "chainNodeLocal": MessageLookupByLibrary.simpleMessage("Local"),
    "chainNodePreProxy": MessageLookupByLibrary.simpleMessage("Pre-proxy"),
    "chainNodeReliability": MessageLookupByLibrary.simpleMessage(
      "Node Reliability",
    ),
    "chainNodeSubscription": MessageLookupByLibrary.simpleMessage(
      "Subscription node",
    ),
    "chainNoneDirect": MessageLookupByLibrary.simpleMessage(
      "None (use the subscription node directly)",
    ),
    "chainNotProbed": MessageLookupByLibrary.simpleMessage(
      "Not probed yet: the colour reflects configuration, not health",
    ),
    "chainOpenFolder": MessageLookupByLibrary.simpleMessage("Open Folder"),
    "chainOptional": MessageLookupByLibrary.simpleMessage("Optional"),
    "chainPackageReady": MessageLookupByLibrary.simpleMessage("Package Ready"),
    "chainPartialProbe": MessageLookupByLibrary.simpleMessage(
      "Some hops have no result; unprobed nodes stay neutral",
    ),
    "chainPreProxyNone": MessageLookupByLibrary.simpleMessage("Direct (none)"),
    "chainProbeNow": MessageLookupByLibrary.simpleMessage("Probe chain"),
    "chainProbePassed": MessageLookupByLibrary.simpleMessage(
      "Every hop probed cleanly; end-to-end reachability depends on the real request",
    ),
    "chainProbeResult": MessageLookupByLibrary.simpleMessage("Probe results"),
    "chainProbing": MessageLookupByLibrary.simpleMessage("Probing the chain…"),
    "chainProtocolWarning": MessageLookupByLibrary.simpleMessage(
      "Protocol limit: reality / shadowtls / hy2 / tuic often cannot be relayed, and their latency cannot be measured. Use ss / vmess / socks5 for relay exits.",
    ),
    "chainProxy": MessageLookupByLibrary.simpleMessage("Chain Proxy"),
    "chainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Configure an entry hop and a static residential landing IP",
    ),
    "chainReady": MessageLookupByLibrary.simpleMessage("Ready"),
    "chainRelayIndex": m22,
    "chainResetFilter": MessageLookupByLibrary.simpleMessage("Reset filter"),
    "chainResidentialExample": MessageLookupByLibrary.simpleMessage(
      "e.g. US residential 01",
    ),
    "chainResidentialIp": m23,
    "chainSearchNode": MessageLookupByLibrary.simpleMessage("Search nodes"),
    "chainShareLabel": MessageLookupByLibrary.simpleMessage("Share"),
    "chainSpeedTest": MessageLookupByLibrary.simpleMessage("Test"),
    "chainSupportTitle": MessageLookupByLibrary.simpleMessage("Chain Support"),
    "chainTargetNet": MessageLookupByLibrary.simpleMessage("Target network"),
    "chainTimeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "chainTopFailureReason": MessageLookupByLibrary.simpleMessage(
      "Top Failure Reason",
    ),
    "chainTopology": MessageLookupByLibrary.simpleMessage("Live topology"),
    "chainTopologyPreview": MessageLookupByLibrary.simpleMessage(
      "Chain routing topology preview",
    ),
    "changesAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "changesAfterCount": MessageLookupByLibrary.simpleMessage(
      "Compared nodes after update",
    ),
    "changesBeforeCount": MessageLookupByLibrary.simpleMessage(
      "Compared nodes before update",
    ),
    "changesCategoryAlpn": MessageLookupByLibrary.simpleMessage(
      "ALPN configuration changed",
    ),
    "changesCategoryAuthentication": MessageLookupByLibrary.simpleMessage(
      "Authentication configuration changed",
    ),
    "changesCategoryDialer": MessageLookupByLibrary.simpleMessage(
      "Dialer or proxy reference changed",
    ),
    "changesCategoryGrpc": MessageLookupByLibrary.simpleMessage(
      "gRPC configuration changed",
    ),
    "changesCategoryOther": MessageLookupByLibrary.simpleMessage(
      "Node configuration changed",
    ),
    "changesCategoryPort": MessageLookupByLibrary.simpleMessage("Port changed"),
    "changesCategoryProtocol": MessageLookupByLibrary.simpleMessage(
      "Protocol changed",
    ),
    "changesCategoryReality": MessageLookupByLibrary.simpleMessage(
      "Reality configuration changed",
    ),
    "changesCategoryServer": MessageLookupByLibrary.simpleMessage(
      "Server address changed",
    ),
    "changesCategorySni": MessageLookupByLibrary.simpleMessage(
      "SNI configuration changed",
    ),
    "changesCategoryTls": MessageLookupByLibrary.simpleMessage(
      "TLS configuration changed",
    ),
    "changesCategoryTransport": MessageLookupByLibrary.simpleMessage(
      "Transport configuration changed",
    ),
    "changesCategoryUdp": MessageLookupByLibrary.simpleMessage(
      "UDP configuration changed",
    ),
    "changesCategoryWebSocket": MessageLookupByLibrary.simpleMessage(
      "WebSocket configuration changed",
    ),
    "changesEncrypted": MessageLookupByLibrary.simpleMessage(
      "Encrypted configuration: comparison unavailable",
    ),
    "changesFilterScope": m24,
    "changesFirstImport": MessageLookupByLibrary.simpleMessage(
      "First update: no previous baseline",
    ),
    "changesFound": MessageLookupByLibrary.simpleMessage(
      "Subscription nodes changed",
    ),
    "changesGroupOrder": MessageLookupByLibrary.simpleMessage(
      "Policy group order changed",
    ),
    "changesGroups": MessageLookupByLibrary.simpleMessage(
      "Policy groups changed",
    ),
    "changesImpact": MessageLookupByLibrary.simpleMessage("Possible impact"),
    "changesImpactScope": MessageLookupByLibrary.simpleMessage(
      "Static hints only. Saved selections do not confirm the active node or a runtime failure. No selections or rules were changed.",
    ),
    "changesInvalidBaseline": MessageLookupByLibrary.simpleMessage(
      "Previous configuration cannot be compared reliably",
    ),
    "changesManualKept": MessageLookupByLibrary.simpleMessage(
      "Manual nodes retained",
    ),
    "changesManualMatchUnknown": MessageLookupByLibrary.simpleMessage(
      "Some nodes match saved manual nodes, so node totals and changes cannot be confirmed.",
    ),
    "changesMissingBaseline": MessageLookupByLibrary.simpleMessage(
      "Previous configuration is missing; changes are unknown",
    ),
    "changesModified": MessageLookupByLibrary.simpleMessage(
      "Configuration changed",
    ),
    "changesNoMatches": MessageLookupByLibrary.simpleMessage(
      "No matching change details",
    ),
    "changesNoRetainedMatches": MessageLookupByLibrary.simpleMessage(
      "No matches among retained details. Other changes may be outside the detail limit.",
    ),
    "changesNone": MessageLookupByLibrary.simpleMessage("No node changes"),
    "changesOrderOnly": MessageLookupByLibrary.simpleMessage(
      "Only node or policy group order changed",
    ),
    "changesPartial": MessageLookupByLibrary.simpleMessage(
      "Partial comparison: only reliably comparable content is included",
    ),
    "changesPreviousName": m25,
    "changesPrivateNode": MessageLookupByLibrary.simpleMessage("Private node"),
    "changesProviderDefinitions": MessageLookupByLibrary.simpleMessage(
      "Provider definitions changed; their internal nodes were not fetched or compared.",
    ),
    "changesReferences": MessageLookupByLibrary.simpleMessage(
      "Static references may need review",
    ),
    "changesRemoved": MessageLookupByLibrary.simpleMessage("Removed"),
    "changesRenamed": MessageLookupByLibrary.simpleMessage("Renamed"),
    "changesResourceLimit": MessageLookupByLibrary.simpleMessage(
      "Comparison limit reached; changes are unknown",
    ),
    "changesSavedModified": MessageLookupByLibrary.simpleMessage(
      "Saved selections reference changed nodes",
    ),
    "changesSavedRemoved": MessageLookupByLibrary.simpleMessage(
      "Saved selections may reference removed nodes",
    ),
    "changesScope": MessageLookupByLibrary.simpleMessage(
      "Compares reliable inline nodes in the subscription file. Provider contents, scripts, overrides and the running configuration are outside this comparison.",
    ),
    "changesSelectionImpactUnknown": MessageLookupByLibrary.simpleMessage(
      "Saved selection impact could not be confirmed.",
    ),
    "changesSourceChanged": MessageLookupByLibrary.simpleMessage(
      "Source changed; this comparison is no longer current",
    ),
    "changesSyncFound": m26,
    "changesSyncNone": MessageLookupByLibrary.simpleMessage(
      "Sync completed; no node changes",
    ),
    "changesTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription changes",
    ),
    "changesTotals": m27,
    "changesTruncated": m28,
    "changesUnavailable": MessageLookupByLibrary.simpleMessage(
      "Update completed; change comparison is unavailable",
    ),
    "changesView": MessageLookupByLibrary.simpleMessage("View changes"),
    "checkError": MessageLookupByLibrary.simpleMessage("Check Failed"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Timeout"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "Please add a profile first",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Check for Updates"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "Already on the latest version",
    ),
    "checkUpdatePrerelease": MessageLookupByLibrary.simpleMessage("Preview"),
    "checkUpdateStable": MessageLookupByLibrary.simpleMessage("Stable"),
    "checking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "cipher": MessageLookupByLibrary.simpleMessage("Cipher"),
    "cipherLabel": MessageLookupByLibrary.simpleMessage("Cipher"),
    "circle": MessageLookupByLibrary.simpleMessage("Circle"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Clear FakeIP and DNS cache?",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("Clear Cache"),
    "clearData": MessageLookupByLibrary.simpleMessage("Clear Data"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "This operation will reset the application. Please make backups. Are you sure you want to continue?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage(
      "Dangerous Operation",
    ),
    "clearInvalidProxies": MessageLookupByLibrary.simpleMessage(
      "Remove unavailable nodes",
    ),
    "clearedInvalidCount": m29,
    "clipboard": MessageLookupByLibrary.simpleMessage("Clipboard"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Get profile link from clipboard",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Export to Clipboard",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Import from Clipboard",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeAll": MessageLookupByLibrary.simpleMessage("Close All"),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Color Schemes"),
    "colorSourceSystemUnavailable": MessageLookupByLibrary.simpleMessage(
      "Monet colours need Android 12 or newer; this device falls back to the system accent colour",
    ),
    "columns": MessageLookupByLibrary.simpleMessage("Columns"),
    "compatible": MessageLookupByLibrary.simpleMessage("Compatible Mode"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling this mode may limit some features, but provides full Clash support",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage(
      "Concurrency Limit",
    ),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "Parallel requests per batch (up to 50). Use 8–16 on slower devices.",
    ),
    "configAggregateStage": MessageLookupByLibrary.simpleMessage(
      "Aggregate merge",
    ),
    "configAppliedAt": MessageLookupByLibrary.simpleMessage(
      "Last accepted by Core",
    ),
    "configCandidate": MessageLookupByLibrary.simpleMessage("Pending preview"),
    "configConstraints": MessageLookupByLibrary.simpleMessage(
      "Client constraints",
    ),
    "configHistoryChooseSection": MessageLookupByLibrary.simpleMessage(
      "Select at least one changed section.",
    ),
    "configHistoryClear": MessageLookupByLibrary.simpleMessage("Clear history"),
    "configHistoryClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Delete all restore points for this subscription?",
    ),
    "configHistoryCompareVersions": MessageLookupByLibrary.simpleMessage(
      "Compare versions",
    ),
    "configHistoryConflictWarning": MessageLookupByLibrary.simpleMessage(
      "Earlier rules or missing policy groups may affect behavior. Complex rule matching is not simulated.",
    ),
    "configHistoryCreate": MessageLookupByLibrary.simpleMessage(
      "Create restore point",
    ),
    "configHistoryCreated": MessageLookupByLibrary.simpleMessage(
      "Restore point created.",
    ),
    "configHistoryCurrentVersion": MessageLookupByLibrary.simpleMessage(
      "Current version",
    ),
    "configHistoryDelete": MessageLookupByLibrary.simpleMessage(
      "Delete restore point",
    ),
    "configHistoryDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "Delete this restore point?",
    ),
    "configHistoryDescription": MessageLookupByLibrary.simpleMessage(
      "History is scoped to this subscription and keeps only local rules and DNS overrides. Subscription content, providers, and scripts are not stored.",
    ),
    "configHistoryDnsRequiresActive": MessageLookupByLibrary.simpleMessage(
      "DNS can only be restored while this subscription is active.",
    ),
    "configHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "No restore points yet",
    ),
    "configHistoryIdentityChanged": MessageLookupByLibrary.simpleMessage(
      "The subscription changed. Reload history before restoring.",
    ),
    "configHistoryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load configuration history.",
    ),
    "configHistoryNoDifference": MessageLookupByLibrary.simpleMessage(
      "No changes in this section.",
    ),
    "configHistoryOperationBeforeChange": MessageLookupByLibrary.simpleMessage(
      "Before configuration change",
    ),
    "configHistoryOperationManual": MessageLookupByLibrary.simpleMessage(
      "Manual restore point",
    ),
    "configHistoryOperationRestore": MessageLookupByLibrary.simpleMessage(
      "After restore",
    ),
    "configHistoryPreviewImpact": MessageLookupByLibrary.simpleMessage(
      "Only the selected user-managed sections will change. Subscription data, providers, scripts, and Core runtime state are not replaced.",
    ),
    "configHistoryPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Review restore",
    ),
    "configHistoryRestoreSelected": MessageLookupByLibrary.simpleMessage(
      "Restore selected sections",
    ),
    "configHistoryRestoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Selected sections restored.",
    ),
    "configHistorySavedVersion": MessageLookupByLibrary.simpleMessage(
      "Saved version",
    ),
    "configHistoryScriptRulesBlocked": MessageLookupByLibrary.simpleMessage(
      "An active override script controls these rules. Local history cannot replace them.",
    ),
    "configHistorySectionDns": MessageLookupByLibrary.simpleMessage(
      "Local DNS override",
    ),
    "configHistorySectionRules": MessageLookupByLibrary.simpleMessage(
      "Local rules",
    ),
    "configHistorySelectTwoVersions": MessageLookupByLibrary.simpleMessage(
      "Select two versions to compare.",
    ),
    "configHistorySource": MessageLookupByLibrary.simpleMessage("Source"),
    "configHistorySourceAutomatic": MessageLookupByLibrary.simpleMessage(
      "Saved automatically before a change",
    ),
    "configHistorySourceManual": MessageLookupByLibrary.simpleMessage(
      "Created by you",
    ),
    "configHistorySourceRestore": MessageLookupByLibrary.simpleMessage(
      "Configuration restore",
    ),
    "configHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Configuration history",
    ),
    "configPrivateDns": MessageLookupByLibrary.simpleMessage(
      "Private DNS protection",
    ),
    "configTrail": MessageLookupByLibrary.simpleMessage(
      "Configuration sources",
    ),
    "configTrailHint": MessageLookupByLibrary.simpleMessage(
      "Later changes take precedence. Provider contents and script output are not evaluated in preview.",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmClearInvalid": MessageLookupByLibrary.simpleMessage(
      "Remove every residential IP that failed the check?",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("Confirm deletion"),
    "confirmDeleteNodeMsg": m30,
    "confirmImport": MessageLookupByLibrary.simpleMessage("Confirm import"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm password"),
    "connection": MessageLookupByLibrary.simpleMessage("Active"),
    "connectionAdvanced": MessageLookupByLibrary.simpleMessage(
      "Advanced connection info",
    ),
    "connectionAwaitingCheck": MessageLookupByLibrary.simpleMessage(
      "Network not verified yet",
    ),
    "connectionBrowser": MessageLookupByLibrary.simpleMessage(
      "Browser environment",
    ),
    "connectionBrowserRequired": MessageLookupByLibrary.simpleMessage(
      "Requires a browser · not checked",
    ),
    "connectionCheckScope": MessageLookupByLibrary.simpleMessage(
      "Latency and network checks describe the tested path only. The last IP result may precede a node change.",
    ),
    "connectionConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connectionCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Current node",
    ),
    "connectionDetails": MessageLookupByLibrary.simpleMessage(
      "Connection details",
    ),
    "connectionDetectedAt": MessageLookupByLibrary.simpleMessage("Checked at"),
    "connectionDeviceZone": MessageLookupByLibrary.simpleMessage(
      "Device timezone",
    ),
    "connectionDirectScope": MessageLookupByLibrary.simpleMessage(
      "This lookup used the device network directly, not the proxy exit.",
    ),
    "connectionDisabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "connectionDisconnected": MessageLookupByLibrary.simpleMessage(
      "Disconnected",
    ),
    "connectionDns": MessageLookupByLibrary.simpleMessage("DNS resolution"),
    "connectionDnsConfig": MessageLookupByLibrary.simpleMessage(
      "DNS override summary",
    ),
    "connectionDnsLookup": MessageLookupByLibrary.simpleMessage("Look up DNS"),
    "connectionDnsScope": MessageLookupByLibrary.simpleMessage(
      "Only this name, record type and resolver were checked. This is not a DNS leak test.",
    ),
    "connectionDomesticScope": MessageLookupByLibrary.simpleMessage(
      "Domestic lookup result, using the current network rules.",
    ),
    "connectionDownload": MessageLookupByLibrary.simpleMessage(
      "Download speed",
    ),
    "connectionDuration": MessageLookupByLibrary.simpleMessage(
      "Connection duration",
    ),
    "connectionEnabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "connectionEnvironment": MessageLookupByLibrary.simpleMessage(
      "Network environment",
    ),
    "connectionExit": MessageLookupByLibrary.simpleMessage("Network exit"),
    "connectionExitScope": MessageLookupByLibrary.simpleMessage(
      "This is the exit of the lookup request. Other traffic may take different routes in rule mode.",
    ),
    "connectionExitZone": MessageLookupByLibrary.simpleMessage(
      "Estimated exit timezone",
    ),
    "connectionHealth": MessageLookupByLibrary.simpleMessage(
      "Connection health",
    ),
    "connectionKnownTopology": MessageLookupByLibrary.simpleMessage(
      "Configured topology · not a path verification",
    ),
    "connectionLastIp": MessageLookupByLibrary.simpleMessage(
      "Last network detection IP",
    ),
    "connectionLimited": MessageLookupByLibrary.simpleMessage(
      "Connection limited",
    ),
    "connectionNoSelection": MessageLookupByLibrary.simpleMessage(
      "No node selected",
    ),
    "connectionNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "No runtime snapshot",
    ),
    "connectionObserved": MessageLookupByLibrary.simpleMessage(
      "Observed result",
    ),
    "connectionOffsetEstimate": MessageLookupByLibrary.simpleMessage(
      "Estimated from the offset at detection",
    ),
    "connectionOpenDetails": MessageLookupByLibrary.simpleMessage(
      "Open details to review the error",
    ),
    "connectionOperationFailed": MessageLookupByLibrary.simpleMessage(
      "Operation failed",
    ),
    "connectionPathVerified": MessageLookupByLibrary.simpleMessage(
      "Tested path is reachable",
    ),
    "connectionProfileDns": MessageLookupByLibrary.simpleMessage(
      "From profile and scripts; runtime DNS not inspected",
    ),
    "connectionProxyPath": MessageLookupByLibrary.simpleMessage("Proxy path"),
    "connectionRefresh": MessageLookupByLibrary.simpleMessage("Check again"),
    "connectionRegion": MessageLookupByLibrary.simpleMessage("Exit location"),
    "connectionResolvedNode": MessageLookupByLibrary.simpleMessage(
      "Resolved node",
    ),
    "connectionSameZone": MessageLookupByLibrary.simpleMessage(
      "Same current offset",
    ),
    "connectionSource": MessageLookupByLibrary.simpleMessage("Source"),
    "connectionStale": MessageLookupByLibrary.simpleMessage(
      "Previous check · stale",
    ),
    "connectionStatus": MessageLookupByLibrary.simpleMessage(
      "Connection status",
    ),
    "connectionTakeover": MessageLookupByLibrary.simpleMessage(
      "System network takeover",
    ),
    "connectionUntested": MessageLookupByLibrary.simpleMessage("Not checked"),
    "connectionUpload": MessageLookupByLibrary.simpleMessage("Upload speed"),
    "connectionZoneDifference": MessageLookupByLibrary.simpleMessage(
      "Timezone difference",
    ),
    "connectionZoneNote": MessageLookupByLibrary.simpleMessage(
      "Estimated from IP location. Different timezones do not imply a leak.",
    ),
    "connectionZoneUnknown": MessageLookupByLibrary.simpleMessage(
      "Undetermined",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "View active connections",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("Connections Sort"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity:"),
    "contactMe": MessageLookupByLibrary.simpleMessage("Contact Me"),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Content"),
    "continent": MessageLookupByLibrary.simpleMessage("Continent"),
    "controlNextStart": MessageLookupByLibrary.simpleMessage(
      "Service stopped · Applies on next start",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("Control Secret"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API access password",
    ),
    "controllerPortFallback": MessageLookupByLibrary.simpleMessage(
      "Controller port fallback",
    ),
    "controllerPortFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "When 9090 is taken at start-up, this session uses the next free port instead of leaving the switch card unable to reach the core.",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "Copied package name",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Copied to clipboard",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copy Environment Variable",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copy Successful"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreAutoRestart": MessageLookupByLibrary.simpleMessage(
      "The core stopped unexpectedly. Restarting it.",
    ),
    "coreAutoRestartFailed": MessageLookupByLibrary.simpleMessage(
      "The core keeps stopping. Automatic restart has given up.",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("Connected"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Core Info"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Core Status"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("Suspended"),
    "country": MessageLookupByLibrary.simpleMessage("Country"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("Country / Region"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash Test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "Create Empty Group",
    ),
    "createEmptyGroupDesc": MessageLookupByLibrary.simpleMessage(
      "Create a new blank configuration, supporting manual entry and management of self-hosted nodes across all protocols",
    ),
    "createEmptyGroupHint": MessageLookupByLibrary.simpleMessage(
      "After creating a blank group, you can manually add nodes for each protocol or import share links in bulk with one click.",
    ),
    "createGroupFailed": m31,
    "createGroupSuccess": m32,
    "creationTime": MessageLookupByLibrary.simpleMessage("Creation Time"),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "customConfigHintText": MessageLookupByLibrary.simpleMessage(
      "Enter or paste a complete node YAML or JSON config snippet here:",
    ),
    "customConfigLabel": MessageLookupByLibrary.simpleMessage(
      "Custom config (YAML / JSON)",
    ),
    "customConfigNode": MessageLookupByLibrary.simpleMessage(
      "Custom config node",
    ),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Custom Dashboard Title",
    ),
    "customLandingProxyName": MessageLookupByLibrary.simpleMessage(
      "Custom landing node name",
    ),
    "customNodesDefaultName": MessageLookupByLibrary.simpleMessage(
      "Custom Nodes",
    ),
    "customPreProxyName": MessageLookupByLibrary.simpleMessage(
      "Custom pre-proxy node name",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage(
      "Custom Rule Switch",
    ),
    "customUrl": MessageLookupByLibrary.simpleMessage("Custom URL"),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("Dark Icon"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage(
      "Manually switch dark app icon",
    ),
    "dashboard": MessageLookupByLibrary.simpleMessage("Home"),
    "davOldKeyNotRemoved": MessageLookupByLibrary.simpleMessage(
      "Saved, but the old WebDAV password could not be removed from the keychain.",
    ),
    "davProtectPassword": MessageLookupByLibrary.simpleMessage(
      "Store password in this device’s keychain",
    ),
    "davVaultAddress": MessageLookupByLibrary.simpleMessage(
      "Use an address without embedded credentials, query or fragment.",
    ),
    "davVaultUnavailable": MessageLookupByLibrary.simpleMessage(
      "Cannot verify access to the keychain. Unlock it and retry.",
    ),
    "days": m33,
    "dedicatedGroup": MessageLookupByLibrary.simpleMessage(
      "Create a dedicated chain proxy group",
    ),
    "dedicatedGroupDesc": MessageLookupByLibrary.simpleMessage(
      "Adds a standalone 「🔗 链式代理」 policy group card on the proxies page",
    ),
    "defaultDialerProxy": MessageLookupByLibrary.simpleMessage(
      "Default Entry Hop",
    ),
    "defaultDialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Entry node or policy group that landing proxies use by default (a selector group is recommended)",
    ),
    "defaultGateway": MessageLookupByLibrary.simpleMessage("Default Gateway"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default Nameserver",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Used to resolve DNS servers",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("Default Sort"),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("Delay Animation"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Customize animation during delay testing",
    ),
    "delaySort": MessageLookupByLibrary.simpleMessage("Sort by Delay"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m34,
    "deleteNode": MessageLookupByLibrary.simpleMessage("Delete node"),
    "deleteTip": m35,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("Delete Forwarding"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Fluxora is based on the powerful and flexible Mihomo (Clash.Meta) proxy kernel, dedicated to a superior user experience. Our vision: Clear routes, calm control",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("Descending"),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Destination GeoIP",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "Destination IP ASN",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Details"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Third-party API result (for reference only)",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer Mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "diagnosticAdvice": MessageLookupByLibrary.simpleMessage(
      "Diagnostic advice",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Enable Dialer IP4P Conversion",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Enable dialer IP4P address conversion feature",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "directConnection": MessageLookupByLibrary.simpleMessage("DIRECT (no hop)"),
    "directNameserver": MessageLookupByLibrary.simpleMessage(
      "Direct Nameserver",
    ),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Used to resolve direct domains",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "Direct DNS Follows Policy",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("Disable QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC to resolve specific network issues",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Disclaimer"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "This free open-source software is for non-commercial learning and personal use only. Proxy services are independent of this software. By agreeing, you acknowledge this; otherwise, please exit.",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "New Version Available",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("New Version Found"),
    "dnsConfigApplied": MessageLookupByLibrary.simpleMessage(
      "DNS configuration saved and applied",
    ),
    "dnsConfigChanged": MessageLookupByLibrary.simpleMessage(
      "DNS settings changed while editing. Reopen the editor before saving.",
    ),
    "dnsConfigDiscard": MessageLookupByLibrary.simpleMessage(
      "Discard unsaved DNS changes?",
    ),
    "dnsConfigEditor": MessageLookupByLibrary.simpleMessage(
      "DNS configuration",
    ),
    "dnsConfigInvalidField": m36,
    "dnsConfigRollbackFailed": MessageLookupByLibrary.simpleMessage(
      "Could not restore the previous DNS configuration. Check the settings before reconnecting.",
    ),
    "dnsConfigSaved": MessageLookupByLibrary.simpleMessage(
      "DNS configuration saved. It will apply when DNS override and the service are enabled.",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS-related settings"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS Hijack"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Redirect DNS queries to internal DNS module",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS Mode"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Do you want to pass",
    ),
    "domain": MessageLookupByLibrary.simpleMessage("Organization / Domain"),
    "domainCancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "domainChainHealthy": MessageLookupByLibrary.simpleMessage(
      "The whole chain is ready.",
    ),
    "domainChainInterrupted": MessageLookupByLibrary.simpleMessage(
      "The chain was interrupted before all hops connected.",
    ),
    "domainChainNodeMissing": MessageLookupByLibrary.simpleMessage(
      "A relay or exit node in the chain is missing.",
    ),
    "domainChainNotSelected": MessageLookupByLibrary.simpleMessage(
      "The chain proxy was not selected. The previous configuration was restored.",
    ),
    "domainCheckEntry": MessageLookupByLibrary.simpleMessage(
      "Checking entry node connectivity…",
    ),
    "domainCheckExit": MessageLookupByLibrary.simpleMessage(
      "Checking exit node connectivity…",
    ),
    "domainCheckFailedHopsHint": MessageLookupByLibrary.simpleMessage(
      "Check the affected nodes using the troubleshooting hints for each hop.",
    ),
    "domainCheckRelay": MessageLookupByLibrary.simpleMessage(
      "Checking relay connectivity…",
    ),
    "domainChooseRelay": MessageLookupByLibrary.simpleMessage(
      "Select a relay node.",
    ),
    "domainColoAms": MessageLookupByLibrary.simpleMessage(
      "Amsterdam, Netherlands",
    ),
    "domainColoBkk": MessageLookupByLibrary.simpleMessage("Bangkok, Thailand"),
    "domainColoCdg": MessageLookupByLibrary.simpleMessage("Paris, France"),
    "domainColoDfw": MessageLookupByLibrary.simpleMessage(
      "Dallas, United States",
    ),
    "domainColoFra": MessageLookupByLibrary.simpleMessage("Frankfurt, Germany"),
    "domainColoHkg": MessageLookupByLibrary.simpleMessage("Hong Kong"),
    "domainColoHnd": MessageLookupByLibrary.simpleMessage(
      "Tokyo Haneda, Japan",
    ),
    "domainColoIad": MessageLookupByLibrary.simpleMessage(
      "Washington, United States",
    ),
    "domainColoIcn": MessageLookupByLibrary.simpleMessage(
      "Seoul Incheon, South Korea",
    ),
    "domainColoJfk": MessageLookupByLibrary.simpleMessage(
      "New York, United States",
    ),
    "domainColoKix": MessageLookupByLibrary.simpleMessage("Osaka, Japan"),
    "domainColoKul": MessageLookupByLibrary.simpleMessage(
      "Kuala Lumpur, Malaysia",
    ),
    "domainColoLax": MessageLookupByLibrary.simpleMessage(
      "Los Angeles, United States",
    ),
    "domainColoLhr": MessageLookupByLibrary.simpleMessage(
      "London, United Kingdom",
    ),
    "domainColoMel": MessageLookupByLibrary.simpleMessage(
      "Melbourne, Australia",
    ),
    "domainColoNrt": MessageLookupByLibrary.simpleMessage(
      "Tokyo Narita, Japan",
    ),
    "domainColoOrd": MessageLookupByLibrary.simpleMessage(
      "Chicago, United States",
    ),
    "domainColoSea": MessageLookupByLibrary.simpleMessage(
      "Seattle, United States",
    ),
    "domainColoSfo": MessageLookupByLibrary.simpleMessage(
      "San Francisco, United States",
    ),
    "domainColoSin": MessageLookupByLibrary.simpleMessage("Singapore"),
    "domainColoSjc": MessageLookupByLibrary.simpleMessage(
      "San Jose, United States",
    ),
    "domainColoSyd": MessageLookupByLibrary.simpleMessage("Sydney, Australia"),
    "domainColoTpe": MessageLookupByLibrary.simpleMessage("Taipei, Taiwan"),
    "domainConfigRestoreIncomplete": m37,
    "domainConfigRestored": m38,
    "domainConfigSaveFailed": m39,
    "domainConnectionFailed": m40,
    "domainDecisionMonitor": MessageLookupByLibrary.simpleMessage(
      "Monitor Closely",
    ),
    "domainDecisionMonitorHint": MessageLookupByLibrary.simpleMessage(
      "The chain has latency spikes or scattered failures. No single affected node has been identified.",
    ),
    "domainDecisionNodeHint": m41,
    "domainDecisionOptimal": MessageLookupByLibrary.simpleMessage(
      "System Optimal",
    ),
    "domainDecisionOptimalHint": MessageLookupByLibrary.simpleMessage(
      "The chain proxy is operating smoothly.",
    ),
    "domainDecisionPause": MessageLookupByLibrary.simpleMessage(
      "Pause Chain Proxy",
    ),
    "domainDecisionPauseHint": MessageLookupByLibrary.simpleMessage(
      "The chain is experiencing critical instability. Consider pausing it to restore basic connectivity.",
    ),
    "domainDecisionReplaceEntry": MessageLookupByLibrary.simpleMessage(
      "Replace entry node",
    ),
    "domainDecisionReplaceExit": MessageLookupByLibrary.simpleMessage(
      "Replace exit node",
    ),
    "domainDecisionReplaceRelay": MessageLookupByLibrary.simpleMessage(
      "Replace relay node",
    ),
    "domainDirectProbeCaveat": m42,
    "domainDuplicateNode": MessageLookupByLibrary.simpleMessage(
      "A chain cannot use the same node more than once.",
    ),
    "domainDynamicExitUnsupported": MessageLookupByLibrary.simpleMessage(
      "Dynamic provider nodes cannot be used as batch exits yet. Select a specific node.",
    ),
    "domainEntryCheckHint": MessageLookupByLibrary.simpleMessage(
      "Check the entry server and your local network connection.",
    ),
    "domainEntryGroupCoversAll": MessageLookupByLibrary.simpleMessage(
      "The entry group includes every node. Select a separate entry group or use the chain proxy entry.",
    ),
    "domainEntryHealthy": MessageLookupByLibrary.simpleMessage(
      "The entry is reachable.",
    ),
    "domainEntryIpHidden": MessageLookupByLibrary.simpleMessage(
      "The entry forwards later traffic through an encrypted tunnel. Its exit traffic is not decrypted or observed here.",
    ),
    "domainEntryRole": MessageLookupByLibrary.simpleMessage("Entry node"),
    "domainEntryUnavailable": m43,
    "domainExitCheckHint": MessageLookupByLibrary.simpleMessage(
      "Check the exit node and account credentials, or select another exit.",
    ),
    "domainExitFailed": MessageLookupByLibrary.simpleMessage(
      "The exit node failed; the chain cannot reach the internet.",
    ),
    "domainExitGroupOverlaps": MessageLookupByLibrary.simpleMessage(
      "The exit group overlaps with entry nodes. Select a separate exit group or a single node.",
    ),
    "domainExitHealthy": MessageLookupByLibrary.simpleMessage(
      "The exit is reachable.",
    ),
    "domainExitIpSeeFinal": MessageLookupByLibrary.simpleMessage(
      "This is the last hop. See the final chain exit observation below for its public IP.",
    ),
    "domainExitRole": MessageLookupByLibrary.simpleMessage("Exit node"),
    "domainExplicitHops": MessageLookupByLibrary.simpleMessage(
      "Select a specific node for every hop in a multi-hop chain.",
    ),
    "domainFinalExit": MessageLookupByLibrary.simpleMessage("Final chain exit"),
    "domainFixUpstream": m44,
    "domainGoogleCheckFailed": m45,
    "domainGoogleConnected": MessageLookupByLibrary.simpleMessage(
      "Google is reachable.",
    ),
    "domainGoogleRedirect": MessageLookupByLibrary.simpleMessage(
      "Google returned a redirect.",
    ),
    "domainGoogleRegionalRedirect": MessageLookupByLibrary.simpleMessage(
      "Google returned a regional redirect.",
    ),
    "domainGroupStaticFilter": m46,
    "domainHealthChecking": MessageLookupByLibrary.simpleMessage(
      "Checking connectivity to the target services.",
    ),
    "domainHealthHealthy": MessageLookupByLibrary.simpleMessage(
      "All tested services are reachable.",
    ),
    "domainHealthLimited": MessageLookupByLibrary.simpleMessage(
      "Basic connectivity works; some targets timed out.",
    ),
    "domainHealthUnavailable": MessageLookupByLibrary.simpleMessage(
      "Connection or authentication failed.",
    ),
    "domainHealthUntested": MessageLookupByLibrary.simpleMessage(
      "Availability has not been checked.",
    ),
    "domainHop1Entry": MessageLookupByLibrary.simpleMessage(
      "Hop 1 (entry / relay)",
    ),
    "domainHop2Exit": MessageLookupByLibrary.simpleMessage("Hop 2 (exit)"),
    "domainHop2Relay": MessageLookupByLibrary.simpleMessage("Hop 2 (relay)"),
    "domainHop3Exit": MessageLookupByLibrary.simpleMessage("Hop 3 (exit)"),
    "domainHopBlockedChain": m47,
    "domainHopRequired": m48,
    "domainHopReserved": m49,
    "domainHopUnavailable": m50,
    "domainHopsDuplicate": m51,
    "domainIndependentProbeRequired": MessageLookupByLibrary.simpleMessage(
      "Independent extraction is unsupported (a separate loopback probe is required)",
    ),
    "domainInsightBoth": MessageLookupByLibrary.simpleMessage(
      "Critical latency spike and failure burst detected.",
    ),
    "domainInsightFailures": MessageLookupByLibrary.simpleMessage(
      "Sudden burst of failures detected.",
    ),
    "domainInsightInsufficient": MessageLookupByLibrary.simpleMessage(
      "Insufficient data for correlation",
    ),
    "domainInsightLatency": MessageLookupByLibrary.simpleMessage(
      "Sudden latency degradation detected.",
    ),
    "domainInsightNoCorrelation": MessageLookupByLibrary.simpleMessage(
      "No strong failure correlations found.",
    ),
    "domainInsightNodeCorrelation": m52,
    "domainInternalTunnel": MessageLookupByLibrary.simpleMessage(
      "Not directly observable (internal tunnel transport)",
    ),
    "domainIpBlockedByChain": MessageLookupByLibrary.simpleMessage(
      "The chain is interrupted; the exit IP cannot be probed.",
    ),
    "domainIpNoData": MessageLookupByLibrary.simpleMessage(
      "The public IP service returned no valid data.",
    ),
    "domainIpNotProbed": MessageLookupByLibrary.simpleMessage(
      "The public IP was not probed.",
    ),
    "domainIpObserved": MessageLookupByLibrary.simpleMessage(
      "The public exit IP was observed through the complete chain tunnel.",
    ),
    "domainIpUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "The chain transport works, but the public IP source did not return valid data.",
    ),
    "domainIpUnavailableTransportOk": m53,
    "domainLandingEntryMissing": m54,
    "domainLegacyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "The legacy three-hop configuration is incomplete. It was kept unchanged; check the entry, relay, and exit.",
    ),
    "domainLegacyChainMigrationFailed": MessageLookupByLibrary.simpleMessage(
      "Could not convert the legacy chain. The original configuration was kept.",
    ),
    "domainName": MessageLookupByLibrary.simpleMessage("Domain"),
    "domainNameCollision": m55,
    "domainNoEntryDirectFallback": MessageLookupByLibrary.simpleMessage(
      "The entry node list is empty. Automatic fallback to a direct connection is not allowed.",
    ),
    "domainNoExit": MessageLookupByLibrary.simpleMessage(
      "No exit node is configured.",
    ),
    "domainNoExitRelayWorks": MessageLookupByLibrary.simpleMessage(
      "No exit node is configured. The chain is reachable up to the relay.",
    ),
    "domainNodeAuthFailed": m56,
    "domainNodeHandshakeFailed": m57,
    "domainNodeMissing": m58,
    "domainNodeTimeout": m59,
    "domainNotTested": MessageLookupByLibrary.simpleMessage("Not tested"),
    "domainObserved": MessageLookupByLibrary.simpleMessage("Observed"),
    "domainProbeCancelled": MessageLookupByLibrary.simpleMessage(
      "The check was cancelled.",
    ),
    "domainProbeCompleted": MessageLookupByLibrary.simpleMessage(
      "Check completed",
    ),
    "domainProbeException": m60,
    "domainProbeTopologyInvalid": m61,
    "domainProfileNoNodes": MessageLookupByLibrary.simpleMessage(
      "The profile has no usable nodes, so its chain cannot be applied.",
    ),
    "domainProfileNodeMissing": m62,
    "domainProviderMissing": m63,
    "domainProxyCycle": m64,
    "domainRelayCheckHint": MessageLookupByLibrary.simpleMessage(
      "Check the relay node and its configuration, or select another relay.",
    ),
    "domainRelayHealthy": MessageLookupByLibrary.simpleMessage(
      "The relay is reachable.",
    ),
    "domainRelayIpHidden": MessageLookupByLibrary.simpleMessage(
      "Relay traffic stays inside the tunnel, so its exit IP cannot be observed separately.",
    ),
    "domainRelayRole": MessageLookupByLibrary.simpleMessage("Relay node"),
    "domainRequestNoResponse": MessageLookupByLibrary.simpleMessage(
      "The request timed out or received no response.",
    ),
    "domainResidentialAuthFailed": MessageLookupByLibrary.simpleMessage(
      "The proxy rejected authentication. Check the credentials and provider access permissions.",
    ),
    "domainResidentialCertificateError": MessageLookupByLibrary.simpleMessage(
      "TLS handshake or certificate verification failed.",
    ),
    "domainResidentialHosted": MessageLookupByLibrary.simpleMessage(
      "The proxy works; the IP data source classifies its exit as a data center or proxy.",
    ),
    "domainResidentialInvalidInput": MessageLookupByLibrary.simpleMessage(
      "Invalid address, port, or credentials. SOCKS5 usernames and passwords must each contain 1–255 UTF-8 bytes.",
    ),
    "domainResidentialInvalidResponse": MessageLookupByLibrary.simpleMessage(
      "The exit IP service returned an invalid response. Try again later.",
    ),
    "domainResidentialMismatch": MessageLookupByLibrary.simpleMessage(
      "The proxy works, but the exit IP differs from the expected IP.",
    ),
    "domainResidentialProtocolError": MessageLookupByLibrary.simpleMessage(
      "The proxy returned an invalid protocol response. Check the protocol and port.",
    ),
    "domainResidentialTargetFailed": MessageLookupByLibrary.simpleMessage(
      "The proxy could not connect to the test target.",
    ),
    "domainResidentialTimeout": MessageLookupByLibrary.simpleMessage(
      "The check timed out. Check the network or try again later.",
    ),
    "domainResidentialUnreachable": MessageLookupByLibrary.simpleMessage(
      "The connection failed or was closed by the peer. The check could not finish.",
    ),
    "domainResidentialUnsupported": MessageLookupByLibrary.simpleMessage(
      "This check supports SOCKS5 and HTTP Basic. Use the core node test for other protocols.",
    ),
    "domainResidentialUsable": MessageLookupByLibrary.simpleMessage(
      "The proxy works; its exit IP was retrieved over HTTPS.",
    ),
    "domainRetryAttempt": m65,
    "domainRetryFailed": m66,
    "domainRetryWait": m67,
    "domainTargetAmazon": MessageLookupByLibrary.simpleMessage(
      "International shopping and payments",
    ),
    "domainTargetCloudflare": MessageLookupByLibrary.simpleMessage(
      "Basic network and CDN connectivity",
    ),
    "domainTargetGoogle": MessageLookupByLibrary.simpleMessage(
      "Google Search and core services",
    ),
    "domainTargetOpenai": MessageLookupByLibrary.simpleMessage(
      "ChatGPT and language model services",
    ),
    "domainTargetTiktok": MessageLookupByLibrary.simpleMessage(
      "Short videos and social media",
    ),
    "domainTargetYoutube": MessageLookupByLibrary.simpleMessage(
      "4K streaming and audio/video transport",
    ),
    "domainTargetsLimited": m68,
    "domainTargetsReachable": MessageLookupByLibrary.simpleMessage(
      "The test targets are reachable. Account access and residential IP attribution still need separate checks.",
    ),
    "domainTargetsUnreachable": MessageLookupByLibrary.simpleMessage(
      "None of the targets are reachable. Check the entry and exit proxies; test the account and exit in the editor.",
    ),
    "domainThreeHop": MessageLookupByLibrary.simpleMessage("Three-hop mode"),
    "domainTooManyChains": MessageLookupByLibrary.simpleMessage(
      "The exit group would generate too many chains. Use a smaller group or a single node.",
    ),
    "domainTopologyValid": MessageLookupByLibrary.simpleMessage(
      "The chain topology is valid.",
    ),
    "domainTransportOkHint": MessageLookupByLibrary.simpleMessage(
      "Proxy transport works. To view the public IP, check access to the IP lookup service.",
    ),
    "domainTwoHop": MessageLookupByLibrary.simpleMessage("Two-hop mode"),
    "domainUnavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "domainUnconfigured": MessageLookupByLibrary.simpleMessage(
      "Not configured",
    ),
    "domainUpstreamFailed": MessageLookupByLibrary.simpleMessage(
      "An upstream hop failed, so an end-to-end connection cannot be established.",
    ),
    "domainUpstreamInterrupted": m69,
    "domainWaitUpstream": MessageLookupByLibrary.simpleMessage(
      "Waiting for upstream checks…",
    ),
    "domainWarning": MessageLookupByLibrary.simpleMessage("Warning"),
    "domainWarpApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Could not apply the WARP configuration. Retry.",
    ),
    "domainWarpCheckFailed": m70,
    "domainWarpDirectHint": MessageLookupByLibrary.simpleMessage(
      "Connect to WARP directly from the current network, without an entry proxy.",
    ),
    "domainWarpEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "The WARP entry node list is empty.",
    ),
    "domainWarpEntryInvalid": m71,
    "domainWarpNameConflict": MessageLookupByLibrary.simpleMessage(
      "A generated WARP name conflicts with the existing configuration.",
    ),
    "domainWarpNeedConfig": MessageLookupByLibrary.simpleMessage(
      "Generate a WARP configuration first.",
    ),
    "domainWarpRegistrationHttp": m72,
    "domainWarpRegistrationInvalid": MessageLookupByLibrary.simpleMessage(
      "The WARP registration response was incomplete. The original configuration was kept.",
    ),
    "domainWarpRegistrationTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP registration timed out. Check the network and retry.",
    ),
    "domainWarpServiceRequired": MessageLookupByLibrary.simpleMessage(
      "Start the service before probing WARP.",
    ),
    "domainWarpStartFirst": MessageLookupByLibrary.simpleMessage(
      "Start the service and enable WARP first.",
    ),
    "domainWarpTunnelFailed": MessageLookupByLibrary.simpleMessage(
      "The WARP tunnel could not connect.",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("Double Bounce"),
    "downLabel": MessageLookupByLibrary.simpleMessage("Down"),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadAndInstall": MessageLookupByLibrary.simpleMessage(
      "Download and install",
    ),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("Doze Support"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "Sync with system Doze mode",
    ),
    "duplicateNodeSkipped": MessageLookupByLibrary.simpleMessage(
      "Skipped duplicate node names (landing proxies must be unique)",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("Edit Forwarding"),
    "emptyLandingTip": MessageLookupByLibrary.simpleMessage(
      "No residential landing nodes yet. Paste in the common formats used by major residential IP providers (IPRoyal, LunaProxy, Oxylabs and others) to import them in one click.",
    ),
    "emptyTip": m73,
    "enableChainProxy": MessageLookupByLibrary.simpleMessage(
      "Enable Chain Proxy",
    ),
    "enableChainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Relay through an entry node to reach the landing proxy, bypassing network restrictions while keeping a real residential exit",
    ),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage(
      "Crash Analytics",
    ),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "Upload crash logs when needed",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("Enable Override"),
    "enableProfileChain": MessageLookupByLibrary.simpleMessage(
      "Enable chained proxy for this subscription group",
    ),
    "enableProfileChainDesc": MessageLookupByLibrary.simpleMessage(
      "Supports pre-proxy relay hopping and final landing exit configuration",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("Tray Speed"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Display upload and download rates in the menu bar",
    ),
    "enableUdpForwarding": MessageLookupByLibrary.simpleMessage(
      "Enable UDP forwarding",
    ),
    "enableUdpOverTcp": MessageLookupByLibrary.simpleMessage(
      "UDP over TCP (UoT)",
    ),
    "encryptBackup": MessageLookupByLibrary.simpleMessage("Encrypt backup"),
    "encryptBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Encrypt the backup content with AES-256-GCM. The password is not stored; if lost, the backup cannot be restored",
    ),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "NAT Enhancement",
    ),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling Endpoint-Independent NAT feature may slightly degrade performance. It is recommended to enable it only if necessary and you are familiar with it.",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "Optimize UDP/P2P application experience",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "exclude": MessageLookupByLibrary.simpleMessage("Hide recent task card"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("Exclude China"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "Allow China QUIC traffic instead of blocking all",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "Hides only the recent task card. VPN and service notifications stay active. Reopen from the app icon.",
    ),
    "existsTip": m74,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "expand": MessageLookupByLibrary.simpleMessage("Standard"),
    "experimental": MessageLookupByLibrary.simpleMessage("Experimental"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Use with caution",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Expiration Time"),
    "expired": MessageLookupByLibrary.simpleMessage("Expired"),
    "export": MessageLookupByLibrary.simpleMessage("Export"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export File"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export Logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Successful"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "External Controller",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Control core via online port",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("External Link"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "External Resources",
    ),
    "extraBackupInvalidProfile": MessageLookupByLibrary.simpleMessage(
      "A profile failed configuration preflight.",
    ),
    "extraBackupInvalidSettingsSchema": MessageLookupByLibrary.simpleMessage(
      "Saved settings do not match a supported schema.",
    ),
    "extraBackupMissingAggregateSource": MessageLookupByLibrary.simpleMessage(
      "An aggregate source profile is missing.",
    ),
    "extraBackupMissingBackground": MessageLookupByLibrary.simpleMessage(
      "The custom page background is missing.",
    ),
    "extraBackupMissingChainProfile": MessageLookupByLibrary.simpleMessage(
      "A chain refers to a missing profile.",
    ),
    "extraBackupMissingCurrentAggregate": MessageLookupByLibrary.simpleMessage(
      "The selected aggregate is missing.",
    ),
    "extraBackupMissingCurrentProfile": MessageLookupByLibrary.simpleMessage(
      "The selected profile is not in this backup.",
    ),
    "extraBackupMissingCurrentScript": MessageLookupByLibrary.simpleMessage(
      "The selected script is missing.",
    ),
    "extraBackupMissingDecryptionKey": MessageLookupByLibrary.simpleMessage(
      "An encrypted profile has no saved decryption key.",
    ),
    "extraBackupMissingLocalProvider": MessageLookupByLibrary.simpleMessage(
      "A local file provider is not included at its required path.",
    ),
    "extraBackupMissingOverrideProfile": MessageLookupByLibrary.simpleMessage(
      "Local node overrides refer to a missing profile.",
    ),
    "extraBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "A profile body is missing.",
    ),
    "extraBackupMissingScript": MessageLookupByLibrary.simpleMessage(
      "A script body is missing; full restore is unavailable.",
    ),
    "extraBrandAqua": MessageLookupByLibrary.simpleMessage("Aqua"),
    "extraBrandBlueNight": MessageLookupByLibrary.simpleMessage("Blue night"),
    "extraBrandClassic": MessageLookupByLibrary.simpleMessage("Classic"),
    "extraBrandMinimalF": MessageLookupByLibrary.simpleMessage("Minimal F"),
    "extraBrandOfficial": MessageLookupByLibrary.simpleMessage("Official"),
    "extraBrandOrbitF": MessageLookupByLibrary.simpleMessage("Orbit F"),
    "extraBrandOutlineF": MessageLookupByLibrary.simpleMessage("Outline F"),
    "extraBrandPremium": MessageLookupByLibrary.simpleMessage("Premium"),
    "extraBrandSky": MessageLookupByLibrary.simpleMessage("Sky"),
    "extraBrandSpeed": MessageLookupByLibrary.simpleMessage("Speed"),
    "extraBrandSunset": MessageLookupByLibrary.simpleMessage("Sunset"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("Fading Circle"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("Fading Four"),
    "failover": MessageLookupByLibrary.simpleMessage("Failover"),
    "failoverEnableFirst": MessageLookupByLibrary.simpleMessage(
      "Enable chain proxy first",
    ),
    "failoverFailed": m75,
    "failoverInProgress": MessageLookupByLibrary.simpleMessage("Failing over…"),
    "failoverManualHint": MessageLookupByLibrary.simpleMessage(
      "Switch to a backup candidate manually when the chain fails",
    ),
    "failoverNoCandidates": MessageLookupByLibrary.simpleMessage(
      "No backup candidates configured yet",
    ),
    "failoverNoCandidatesAdvice": MessageLookupByLibrary.simpleMessage(
      "Add a backup candidate for at least one role above, then try again",
    ),
    "failoverSuccess": m76,
    "failoverTrigger": MessageLookupByLibrary.simpleMessage("Fail over now"),
    "failoverTriggerReason": MessageLookupByLibrary.simpleMessage(
      "User triggered failover manually",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "FakeIP Filter Mode",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Specify FakeIP filter mode",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP Filter"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP Range"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 Range"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Fallback Concurrent",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Query default DNS and Fallback synchronously",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Usually offshore DNS",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback Filter"),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM Optimization"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Enhance FCM connection stability",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "FCM connection and support depend on the device itself, the results are for reference only. Due to system permission reasons, you need to disable \"Allow bypass VPN\" in settings to get accurate results",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "fieldAbuse": MessageLookupByLibrary.simpleMessage("Abuse Reports"),
    "fieldAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "fieldBlocklists": MessageLookupByLibrary.simpleMessage("Blocklists"),
    "fieldMarkers": MessageLookupByLibrary.simpleMessage("Risk Markers"),
    "fieldNativeType": MessageLookupByLibrary.simpleMessage("Native IP"),
    "fieldScenarios": MessageLookupByLibrary.simpleMessage("Scenario Scores"),
    "fieldScore": MessageLookupByLibrary.simpleMessage("Purity Score"),
    "fieldUnknownNotes": MessageLookupByLibrary.simpleMessage("Unknowns"),
    "fieldUsageType": MessageLookupByLibrary.simpleMessage("Usage Type"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Upload profile file"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "File modified. Save changes?",
    ),
    "filterAll": MessageLookupByLibrary.simpleMessage("All"),
    "filterError": MessageLookupByLibrary.simpleMessage(
      "Unavailable / not checked",
    ),
    "filterHealthy": MessageLookupByLibrary.simpleMessage("Working only"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Filter System Apps",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find Process"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Enable process matching",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("Flagged"),
    "followMainSelector": MessageLookupByLibrary.simpleMessage(
      "Follow the current selector group (recommended)",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Font"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Force DNS Mapping",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Force mapping DNS results to connections",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Force Sniff Domain"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "Force kernel garbage collection? Experimental, use with caution.",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage(
      "Force Garbage Collection",
    ),
    "formatError": MessageLookupByLibrary.simpleMessage(
      "Please check the format",
    ),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4 Columns"),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Fruit Salad"),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalCardCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Keep the core listening on the loopback address when external control is off.",
    ),
    "generalCardCoreTitle": MessageLookupByLibrary.simpleMessage(
      "Keep the local controller on",
    ),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Modify global settings",
    ),
    "generalKeepService": MessageLookupByLibrary.simpleMessage(
      "Keep the service up when restarting the core",
    ),
    "generalKeepServiceDesc": MessageLookupByLibrary.simpleMessage(
      "Off: the service follows the core and the notification briefly shows disconnected",
    ),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "Generate from Age private key",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("Generate"),
    "geoData": MessageLookupByLibrary.simpleMessage("GeoData"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO Low Memory"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Use GEO low memory loader",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO Load"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP Code"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("Original Rules"),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Download Now"),
    "groupName": MessageLookupByLibrary.simpleMessage("Group Name"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("Font Fix"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "Use built-in font to fix display issues",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Cache modifications?",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Connectivity Check"),
    "healthCheckAll": MessageLookupByLibrary.simpleMessage("Full Check"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Node health check timeout",
    ),
    "healthError": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "healthHealthy": MessageLookupByLibrary.simpleMessage("Working"),
    "healthReport": MessageLookupByLibrary.simpleMessage(
      "Residential IP Connectivity Report",
    ),
    "healthUntested": MessageLookupByLibrary.simpleMessage("Not checked"),
    "healthWarning": MessageLookupByLibrary.simpleMessage("Partially limited"),
    "heapObjects": MessageLookupByLibrary.simpleMessage("Heap objects"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Hide timed-out nodes",
    ),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "Leave out nodes whose last delay test timed out",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("High Priority"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Increase priority of main process and core process",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage(
      "High Refresh Rate",
    ),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "Enable highest refresh rate support",
    ),
    "hop": MessageLookupByLibrary.simpleMessage("Hop"),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "Append hosts to current config",
    ),
    "hotkeyBindingFailed": MessageLookupByLibrary.simpleMessage(
      "Shortcut unavailable. Check for a conflict or desktop restrictions.",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("Hotkey Conflict"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Hotkey Management",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Control app via keyboard",
    ),
    "hours": m77,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage(
      "HTTP Port Sniffing",
    ),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP Forwarding"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Enable ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("Icon"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage(
      "Icon Configuration",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon Style"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFailed": MessageLookupByLibrary.simpleMessage("Import failed"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from File"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("Import from Code"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importShareLinks": MessageLookupByLibrary.simpleMessage(
      "Import share links",
    ),
    "importSuccessCount": m78,
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Never Expires"),
    "inheritDefaultDialer": MessageLookupByLibrary.simpleMessage(
      "Inherit the global default hop",
    ),
    "init": MessageLookupByLibrary.simpleMessage("Init"),
    "injectionAuto": MessageLookupByLibrary.simpleMessage("Automatic"),
    "injectionCustom": MessageLookupByLibrary.simpleMessage("Custom"),
    "injectionGroups": MessageLookupByLibrary.simpleMessage("Target groups"),
    "injectionGroupsHint": MessageLookupByLibrary.simpleMessage(
      "Applies to this profile only. Clear the selection and confirm to skip adding proxies to policy groups.",
    ),
    "injectionNone": MessageLookupByLibrary.simpleMessage("None"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Enter a valid hotkey",
    ),
    "inputProxyTextHint": MessageLookupByLibrary.simpleMessage(
      "Paste residential IP details, e.g.\n198.51.100.1:8000:username:password\nor socks5://user:pass@198.51.100.1:8000\nSupports pasting multiple lines at once.",
    ),
    "installPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Allow Fluxora to install apps in system settings, then try again",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("Install Time"),
    "installerHelperStateUnknown": MessageLookupByLibrary.simpleMessage(
      "Setup stopped because it could not read the existing Fluxora helper service configuration. No files were copied.",
    ),
    "installerLegacyHelperDetected": m79,
    "installerManagedHelperDetected": MessageLookupByLibrary.simpleMessage(
      "This installer cannot upgrade the existing protected Fluxora helper service. Setup stopped before copying files.\n\nExisting service binary:",
    ),
    "installerRemoveUserDataPrompt": MessageLookupByLibrary.simpleMessage(
      "Do you want to remove all user data?\n\nThis will remove:\n• Configuration files\n• Profiles and subscriptions\n• Settings and preferences\n• Registry entries\n\nThis action cannot be undone.",
    ),
    "installerShuttingDownRunningApp": m80,
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Smart Select"),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Interval"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage(
      "Intranet & Gateway",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Local IP"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "Invalid IP or CIDR format",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP Address"),
    "ipCheckCoreNotReady": MessageLookupByLibrary.simpleMessage(
      "Could not reach the IP lookup service",
    ),
    "ipCheckTimeout": MessageLookupByLibrary.simpleMessage(
      "IP lookup timed out. Try again.",
    ),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("Toggle Display"),
    "ipInfoFieldsTitle": MessageLookupByLibrary.simpleMessage(
      "Information shown",
    ),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage(
      "Hide IP Display",
    ),
    "ipRiskAbuse": MessageLookupByLibrary.simpleMessage("Abuse reports"),
    "ipRiskBlocklists": MessageLookupByLibrary.simpleMessage("Blocklists"),
    "ipRiskBogon": MessageLookupByLibrary.simpleMessage("Bogon"),
    "ipRiskEnable": MessageLookupByLibrary.simpleMessage("Enable lookup"),
    "ipRiskFactors": MessageLookupByLibrary.simpleMessage("Score Factors"),
    "ipRiskFailed": MessageLookupByLibrary.simpleMessage("Lookup failed"),
    "ipRiskFieldsTitle": MessageLookupByLibrary.simpleMessage(
      "Customise Fields",
    ),
    "ipRiskHosting": MessageLookupByLibrary.simpleMessage("Hosting/DC"),
    "ipRiskIntel": MessageLookupByLibrary.simpleMessage("IP Risk Intel"),
    "ipRiskLimits": MessageLookupByLibrary.simpleMessage(
      "What this data cannot tell",
    ),
    "ipRiskMobile": MessageLookupByLibrary.simpleMessage("Mobile"),
    "ipRiskNativeType": MessageLookupByLibrary.simpleMessage("Native IP"),
    "ipRiskNoPublicReport": MessageLookupByLibrary.simpleMessage(
      "IPure has no report available without authorization for this address.",
    ),
    "ipRiskNotFlagged": MessageLookupByLibrary.simpleMessage("Not flagged"),
    "ipRiskOpenReport": MessageLookupByLibrary.simpleMessage(
      "Open full report",
    ),
    "ipRiskPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Your IP is sent to IPure / IPQuery for this lookup.",
    ),
    "ipRiskProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipRiskPublicReportNote": MessageLookupByLibrary.simpleMessage(
      "Public risk indicators are available. Purity and scenario scores are not provided.",
    ),
    "ipRiskRateLimited": MessageLookupByLibrary.simpleMessage(
      "Query limit reached. Try again later.",
    ),
    "ipRiskRelay": MessageLookupByLibrary.simpleMessage("Relay"),
    "ipRiskScenarios": MessageLookupByLibrary.simpleMessage("Scenario Scores"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("Source Purity Score"),
    "ipRiskSearchEngineBot": MessageLookupByLibrary.simpleMessage("Search bot"),
    "ipRiskStale": MessageLookupByLibrary.simpleMessage(
      "Stale — not real-time",
    ),
    "ipRiskTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipRiskUnknownNotes": MessageLookupByLibrary.simpleMessage(
      "Unknown Limits",
    ),
    "ipRiskVerdict": MessageLookupByLibrary.simpleMessage("Assessment"),
    "ipRiskVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP/CIDR"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Enable IPv6 traffic routing",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Allow IPv6 inbound",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("ISP"),
    "itemsCount": m81,
    "jcLabel": MessageLookupByLibrary.simpleMessage("Jc (junk packet count)"),
    "juicityPassword": MessageLookupByLibrary.simpleMessage(
      "Juicity password (fill UUID above)",
    ),
    "just": MessageLookupByLibrary.simpleMessage("Just now"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP keep-alive interval",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "lanShareAddress": MessageLookupByLibrary.simpleMessage(
      "LAN Share Address",
    ),
    "landingProxies": MessageLookupByLibrary.simpleMessage(
      "Residential Landing Nodes",
    ),
    "landingProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ Manually enter landing node name...",
    ),
    "landingProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "None (use subscription node as final exit)",
    ),
    "landingProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "The subscription node acts as the pre-proxy hop, and this node becomes the final exit. Useful for hiding airport IPs, chaining WARP to avoid blocking, and unlocking AI and streaming.",
    ),
    "landingProxySectionTitle": MessageLookupByLibrary.simpleMessage(
      "2. Landing proxy",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("Last edited"),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("Left Click"),
    "legacyBackup": MessageLookupByLibrary.simpleMessage("Legacy backup"),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("Originals Only"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("Wrap Lines"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup data locally",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("Local File"),
    "localIpLabel": MessageLookupByLibrary.simpleMessage("Local IP"),
    "localProxyOnly": MessageLookupByLibrary.simpleMessage("Local proxy only"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data from file",
    ),
    "locate": MessageLookupByLibrary.simpleMessage("Locate"),
    "log": MessageLookupByLibrary.simpleMessage("Log"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Log Level"),
    "logcat": MessageLookupByLibrary.simpleMessage("Log Capture"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Show log capture entry",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("View captured logs"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs Test"),
    "loopback": MessageLookupByLibrary.simpleMessage("Loopback Unlock"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "UWP loopback unlocking tool",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage(
      "Loopback Protection",
    ),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "Block loopback traffic from network errors",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Loose"),
    "manualAddNode": MessageLookupByLibrary.simpleMessage("Manually add node"),
    "manualEntry": MessageLookupByLibrary.simpleMessage("Manual entry"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("Refresh IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("Maximize"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("Connectivity Test"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "Show colored icons by default",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage(
      "Connectivity Test Details",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "Display Settings",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "Show more IP details",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "Misc Settings",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Select up to 4 items to pin on the widget",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "Auto refresh on node change",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "You can select up to 4 items",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("Unlocked"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "Memory & Runtime",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.",
    ),
    "meshAddress": MessageLookupByLibrary.simpleMessage(
      "Local IPv4/CIDR (optional)",
    ),
    "meshAdvertiseTags": MessageLookupByLibrary.simpleMessage(
      "Advertise tags (optional)",
    ),
    "meshAdvertiseTagsHint": MessageLookupByLibrary.simpleMessage(
      "Use tag:name, one per line or separated by commas.",
    ),
    "meshApproval": MessageLookupByLibrary.simpleMessage(
      "Awaiting administrator approval",
    ),
    "meshAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key (optional)"),
    "meshBackupBlocked": MessageLookupByLibrary.simpleMessage(
      "Settings or subscriptions may contain secrets. Enable backup encryption before exporting.",
    ),
    "meshBindingInvalid": MessageLookupByLibrary.simpleMessage(
      "Binding unavailable in the current profile. Edit the subscription or group selection.",
    ),
    "meshCleanupPending": MessageLookupByLibrary.simpleMessage(
      "Identity cleanup is pending. It resumes after Core accepts the next configuration.",
    ),
    "meshClearKey": MessageLookupByLibrary.simpleMessage("Remove saved key"),
    "meshConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "Delete this local node and its bindings?",
    ),
    "meshConfirmReset": MessageLookupByLibrary.simpleMessage(
      "Replace this device identity and clear its credentials? You may need to request access again.",
    ),
    "meshConnected": MessageLookupByLibrary.simpleMessage("Joined Tailnet"),
    "meshConnecting": MessageLookupByLibrary.simpleMessage("Connecting"),
    "meshControlUrl": MessageLookupByLibrary.simpleMessage(
      "Control server (HTTPS)",
    ),
    "meshCreate": MessageLookupByLibrary.simpleMessage("Add mesh node"),
    "meshCredentialError": MessageLookupByLibrary.simpleMessage(
      "Check your key and unlock secure storage, then retry.",
    ),
    "meshDenied": MessageLookupByLibrary.simpleMessage(
      "Access denied by controller",
    ),
    "meshDevices": MessageLookupByLibrary.simpleMessage("Devices"),
    "meshDisconnected": MessageLookupByLibrary.simpleMessage("Disconnected"),
    "meshDnsNote": MessageLookupByLibrary.simpleMessage(
      "Use Tailnet IPs. System Private DNS is preserved; MagicDNS takeover is disabled.",
    ),
    "meshDuplicate": MessageLookupByLibrary.simpleMessage("Duplicate node"),
    "meshEasyInvalid": MessageLookupByLibrary.simpleMessage(
      "Check the network name, key, IPv4 and fixed TCP peer.",
    ),
    "meshEasyNote": MessageLookupByLibrary.simpleMessage(
      "One encrypted TCP peer at a fixed IPv4 address. No listeners or UDP peers.",
    ),
    "meshEmpty": MessageLookupByLibrary.simpleMessage(
      "Choose a network for your first local node.",
    ),
    "meshEnabled": MessageLookupByLibrary.simpleMessage("Enable this node"),
    "meshExit": MessageLookupByLibrary.simpleMessage("Fixed exit node"),
    "meshExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "The fixed exit node is unavailable. Choose an available exit or use Tailnet only.",
    ),
    "meshFailed": MessageLookupByLibrary.simpleMessage("Connection failed"),
    "meshFront": MessageLookupByLibrary.simpleMessage("Upstream proxy"),
    "meshGroups": MessageLookupByLibrary.simpleMessage("Bound policy groups"),
    "meshHostname": MessageLookupByLibrary.simpleMessage("Device name"),
    "meshInvalid": MessageLookupByLibrary.simpleMessage(
      "Check the name, HTTPS server, subnet ranges and binding.",
    ),
    "meshJoin": MessageLookupByLibrary.simpleMessage("Join network"),
    "meshJoined": MessageLookupByLibrary.simpleMessage("Joined network"),
    "meshKeepKey": MessageLookupByLibrary.simpleMessage(
      "Leave blank to keep the saved key.",
    ),
    "meshLeave": MessageLookupByLibrary.simpleMessage("Leave network"),
    "meshLogin": MessageLookupByLibrary.simpleMessage("Sign in"),
    "meshLogout": MessageLookupByLibrary.simpleMessage("Sign out"),
    "meshNeedsLogin": MessageLookupByLibrary.simpleMessage("Sign-in required"),
    "meshNetworkId": MessageLookupByLibrary.simpleMessage(
      "Network ID (16 hex digits)",
    ),
    "meshNetworkName": MessageLookupByLibrary.simpleMessage("Network name"),
    "meshNetworkRoutes": MessageLookupByLibrary.simpleMessage("Network routes"),
    "meshNetworkSecret": MessageLookupByLibrary.simpleMessage("Network secret"),
    "meshNoCore": MessageLookupByLibrary.simpleMessage(
      "Start the service to check protocol support.",
    ),
    "meshNoDevices": MessageLookupByLibrary.simpleMessage(
      "No devices available",
    ),
    "meshNoExit": MessageLookupByLibrary.simpleMessage("Tailnet only"),
    "meshNoFront": MessageLookupByLibrary.simpleMessage("No upstream proxy"),
    "meshNodeId": MessageLookupByLibrary.simpleMessage("Node ID"),
    "meshOffline": MessageLookupByLibrary.simpleMessage("Offline"),
    "meshOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "meshOpenLogin": MessageLookupByLibrary.simpleMessage("Open sign-in page"),
    "meshOperationFailed": MessageLookupByLibrary.simpleMessage(
      "Operation failed. Check the binding, upstream proxy and authentication, then retry.",
    ),
    "meshPeer": MessageLookupByLibrary.simpleMessage("Fixed TCP peer"),
    "meshPeers": MessageLookupByLibrary.simpleMessage("Peers"),
    "meshProfileCount": m82,
    "meshReset": MessageLookupByLibrary.simpleMessage("Reset identity"),
    "meshRoutes": MessageLookupByLibrary.simpleMessage(
      "Allowed subnet CIDRs (one per line)",
    ),
    "meshRoutesNote": MessageLookupByLibrary.simpleMessage(
      "Optional. No system routes are added. Only the listed subnet destinations may use this node.",
    ),
    "meshScope": MessageLookupByLibrary.simpleMessage(
      "Joined does not mean every device is reachable. Your current proxy mode and rules still apply.",
    ),
    "meshSingleActive": MessageLookupByLibrary.simpleMessage(
      "Enabling this node disables the current mesh node. Continue?",
    ),
    "meshStartService": MessageLookupByLibrary.simpleMessage(
      "Start the Fluxora service to connect.",
    ),
    "meshTailnetNote": MessageLookupByLibrary.simpleMessage(
      "Sign in or use an Auth Key. A fixed exit node is optional.",
    ),
    "meshTimeout": MessageLookupByLibrary.simpleMessage(
      "The operation timed out. You can retry manually.",
    ),
    "meshTitle": MessageLookupByLibrary.simpleMessage("Mesh networking"),
    "meshUnsupported": MessageLookupByLibrary.simpleMessage(
      "This Core build does not support this protocol.",
    ),
    "meshWaitingPeer": MessageLookupByLibrary.simpleMessage("Waiting for peer"),
    "meshZeroInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid 16-digit hexadecimal network ID.",
    ),
    "meshZeroNote": MessageLookupByLibrary.simpleMessage(
      "Join by network ID. The controller may require approval. No system adapter is created.",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("Message Test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimize"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("Minimize on Exit"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Override default exit behavior",
    ),
    "minutes": m83,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "months": m84,
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("More IP Information"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameSort": MessageLookupByLibrary.simpleMessage("Sort by Name"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Nameserver"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Used to resolve domains",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Nameserver Policy",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Specify domain-specific nameservers",
    ),
    "nativeAbout": MessageLookupByLibrary.simpleMessage("About Fluxora"),
    "nativeBringAllFront": MessageLookupByLibrary.simpleMessage(
      "Bring All to Front",
    ),
    "nativeCapitalize": MessageLookupByLibrary.simpleMessage("Capitalize"),
    "nativeCheckDocument": MessageLookupByLibrary.simpleMessage(
      "Check Document Now",
    ),
    "nativeCheckGrammar": MessageLookupByLibrary.simpleMessage(
      "Check Grammar With Spelling",
    ),
    "nativeCheckTyping": MessageLookupByLibrary.simpleMessage(
      "Check Spelling While Typing",
    ),
    "nativeCloseWindow": MessageLookupByLibrary.simpleMessage("Close Window"),
    "nativeCorrectSpelling": MessageLookupByLibrary.simpleMessage(
      "Correct Spelling Automatically",
    ),
    "nativeDataDetectors": MessageLookupByLibrary.simpleMessage(
      "Data Detectors",
    ),
    "nativeFind": MessageLookupByLibrary.simpleMessage("Find"),
    "nativeFindNext": MessageLookupByLibrary.simpleMessage("Find Next"),
    "nativeFindPrevious": MessageLookupByLibrary.simpleMessage("Find Previous"),
    "nativeFindReplace": MessageLookupByLibrary.simpleMessage(
      "Find and Replace…",
    ),
    "nativeFindSelection": MessageLookupByLibrary.simpleMessage(
      "Use Selection for Find",
    ),
    "nativeFullScreen": MessageLookupByLibrary.simpleMessage(
      "Enter Full Screen",
    ),
    "nativeHelp": MessageLookupByLibrary.simpleMessage("Help"),
    "nativeHide": MessageLookupByLibrary.simpleMessage("Hide Fluxora"),
    "nativeHideOthers": MessageLookupByLibrary.simpleMessage("Hide Others"),
    "nativeJumpSelection": MessageLookupByLibrary.simpleMessage(
      "Jump to Selection",
    ),
    "nativeLowerCase": MessageLookupByLibrary.simpleMessage("Make Lower Case"),
    "nativePasteMatch": MessageLookupByLibrary.simpleMessage(
      "Paste and Match Style",
    ),
    "nativeQuit": MessageLookupByLibrary.simpleMessage("Quit Fluxora"),
    "nativeServices": MessageLookupByLibrary.simpleMessage("Services"),
    "nativeShowAll": MessageLookupByLibrary.simpleMessage("Show All"),
    "nativeShowSpelling": MessageLookupByLibrary.simpleMessage(
      "Show Spelling and Grammar",
    ),
    "nativeShowSubstitutions": MessageLookupByLibrary.simpleMessage(
      "Show Substitutions",
    ),
    "nativeSmartCopy": MessageLookupByLibrary.simpleMessage("Smart Copy/Paste"),
    "nativeSmartDashes": MessageLookupByLibrary.simpleMessage("Smart Dashes"),
    "nativeSmartLinks": MessageLookupByLibrary.simpleMessage("Smart Links"),
    "nativeSmartQuotes": MessageLookupByLibrary.simpleMessage("Smart Quotes"),
    "nativeSpeech": MessageLookupByLibrary.simpleMessage("Speech"),
    "nativeSpelling": MessageLookupByLibrary.simpleMessage("Spelling"),
    "nativeSpellingGrammar": MessageLookupByLibrary.simpleMessage(
      "Spelling and Grammar",
    ),
    "nativeStartSpeaking": MessageLookupByLibrary.simpleMessage(
      "Start Speaking",
    ),
    "nativeStopSpeaking": MessageLookupByLibrary.simpleMessage("Stop Speaking"),
    "nativeSubstitutions": MessageLookupByLibrary.simpleMessage(
      "Substitutions",
    ),
    "nativeTextReplacement": MessageLookupByLibrary.simpleMessage(
      "Text Replacement",
    ),
    "nativeTransformations": MessageLookupByLibrary.simpleMessage(
      "Transformations",
    ),
    "nativeUpperCase": MessageLookupByLibrary.simpleMessage("Make Upper Case"),
    "nativeView": MessageLookupByLibrary.simpleMessage("View"),
    "nativeWindow": MessageLookupByLibrary.simpleMessage("Window"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "Haptic Feedback",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "Vibrate on navigation tab switch",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("Active"),
    "navTools": MessageLookupByLibrary.simpleMessage("More"),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "networkDesc": MessageLookupByLibrary.simpleMessage(
      "Modify network-related settings",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage("Network"),
    "networkDetectionUrl": MessageLookupByLibrary.simpleMessage(
      "Network Detection URL",
    ),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "Network error, please try again later",
    ),
    "networkEvidenceCaptureNewRequest": MessageLookupByLibrary.simpleMessage(
      "Start a new request in the app to view a new connection.",
    ),
    "networkEvidenceChainFailed": MessageLookupByLibrary.simpleMessage(
      "The chain probe reported a failure.",
    ),
    "networkEvidenceCode": MessageLookupByLibrary.simpleMessage(
      "Evidence code",
    ),
    "networkEvidenceDirect": MessageLookupByLibrary.simpleMessage(
      "The observed route uses DIRECT.",
    ),
    "networkEvidenceInsufficient": MessageLookupByLibrary.simpleMessage(
      "Available evidence does not confirm this connection\'s route.",
    ),
    "networkEvidenceNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "No connection snapshot was captured.",
    ),
    "networkEvidenceObserved": MessageLookupByLibrary.simpleMessage(
      "A connection path was observed; end-to-end reachability is unverified.",
    ),
    "networkEvidenceRejected": MessageLookupByLibrary.simpleMessage(
      "The observed policy rejected this connection.",
    ),
    "networkEvidenceReviewRule": MessageLookupByLibrary.simpleMessage(
      "If unexpected, review the matched rule.",
    ),
    "networkEvidenceSummary": MessageLookupByLibrary.simpleMessage(
      "Network evidence",
    ),
    "networkEvidenceTags": MessageLookupByLibrary.simpleMessage(
      "Evidence tags",
    ),
    "networkEvidenceTimeout": MessageLookupByLibrary.simpleMessage(
      "The chain probe timed out.",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("Network Fix"),
    "networkFixClearFlag": MessageLookupByLibrary.simpleMessage(
      "Clear local flag",
    ),
    "networkFixConfirm": MessageLookupByLibrary.simpleMessage(
      "Change Windows connectivity checks for all users? DNS and web probes, timers and polling settings persist after exit. Turning this off restores only values Fluxora still controls.",
    ),
    "networkFixDenied": MessageLookupByLibrary.simpleMessage(
      "Administrator permission was denied or cancelled.",
    ),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "Fix system network globe icon issue",
    ),
    "networkFixExternal": MessageLookupByLibrary.simpleMessage(
      "Changes made outside Fluxora were preserved.",
    ),
    "networkFixNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "No saved originals. Windows settings were left unchanged.",
    ),
    "networkFixRecovery": MessageLookupByLibrary.simpleMessage(
      "Settings changed or were only partly applied. Restore the remaining changes before retrying.",
    ),
    "networkFixUnverified": MessageLookupByLibrary.simpleMessage(
      "Could not verify Windows connectivity settings.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("Interface"),
    "networkLabel": MessageLookupByLibrary.simpleMessage("Network"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("Network Match"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "Enter IP, CIDR or Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network Speed"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "Speed in Notification",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Show speed and subscription info in notification bar",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Network Type"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Neutral"),
    "noAnimation": MessageLookupByLibrary.simpleMessage("Default"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "No backup file found",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("No Data"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("No Hotkeys"),
    "noIcon": MessageLookupByLibrary.simpleMessage("No Icon"),
    "noInfo": MessageLookupByLibrary.simpleMessage("No Info"),
    "noInvalidProxies": MessageLookupByLibrary.simpleMessage(
      "There are no unavailable nodes right now",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("No more info"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No Network"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("No Network App"),
    "noNodesInGroup": MessageLookupByLibrary.simpleMessage(
      "No nodes in this group yet",
    ),
    "noNodesInGroupHint": MessageLookupByLibrary.simpleMessage(
      "Tap \"Manually add node\" at the bottom right or \"Batch import links\" at the top right",
    ),
    "noProfileInEffect": MessageLookupByLibrary.simpleMessage(
      "No config in effect",
    ),
    "noProxy": MessageLookupByLibrary.simpleMessage("No Proxy"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Please create or add a valid profile",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("No Resolve"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("No Status"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("No usage data"),
    "nodeAdded": m85,
    "nodeAllProtocols": MessageLookupByLibrary.simpleMessage("All protocols"),
    "nodeCleanUnavailable": MessageLookupByLibrary.simpleMessage(
      "Clean unavailable configs",
    ),
    "nodeCleanUnavailableConfirm": m86,
    "nodeCleanUnavailableNone": MessageLookupByLibrary.simpleMessage(
      "No failed nodes to clean",
    ),
    "nodeCleanupDifferent": MessageLookupByLibrary.simpleMessage(
      "Same endpoint, different settings kept",
    ),
    "nodeCleanupFailures": MessageLookupByLibrary.simpleMessage(
      "Requires two consecutive failed tests",
    ),
    "nodeCleanupIdentical": MessageLookupByLibrary.simpleMessage(
      "Identical except for the name",
    ),
    "nodeCleanupKeep": MessageLookupByLibrary.simpleMessage("Keep"),
    "nodeCleanupProtected": MessageLookupByLibrary.simpleMessage(
      "Kept due to references or ambiguous names",
    ),
    "nodeCleanupRenewal": MessageLookupByLibrary.simpleMessage(
      "Cleanup affects this local profile. The subscription may restore its nodes on the next update.",
    ),
    "nodeClearResults": MessageLookupByLibrary.simpleMessage(
      "Clear test results",
    ),
    "nodeDelayAmbiguous": MessageLookupByLibrary.simpleMessage(
      "Ambiguous source · not recorded",
    ),
    "nodeDelayEmpty": MessageLookupByLibrary.simpleMessage(
      "No tests for this target",
    ),
    "nodeDelayHistory": MessageLookupByLibrary.simpleMessage(
      "Test history · last 30 min",
    ),
    "nodeDelayInconclusive": MessageLookupByLibrary.simpleMessage(
      "No confirmed result",
    ),
    "nodeDelayMedian": MessageLookupByLibrary.simpleMessage("Median"),
    "nodeDelaySamples": MessageLookupByLibrary.simpleMessage("Samples"),
    "nodeDeleteDuplicates": MessageLookupByLibrary.simpleMessage(
      "Delete duplicate servers",
    ),
    "nodeDeleteNoChange": MessageLookupByLibrary.simpleMessage(
      "No nodes were removed (the profile file did not change)",
    ),
    "nodeDeleted": m87,
    "nodeDeletedCount": m88,
    "nodeDetailCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "nodeDetailClose": MessageLookupByLibrary.simpleMessage("Close"),
    "nodeDetailCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "nodeDetailCopyConfig": MessageLookupByLibrary.simpleMessage("Copy config"),
    "nodeDetailEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "nodeDetailEditTitle": m89,
    "nodeDetailMissing": MessageLookupByLibrary.simpleMessage(
      "No original config for this node - it may come from a group or have been replaced by a subscription update",
    ),
    "nodeDetailModified": MessageLookupByLibrary.simpleMessage("Modified"),
    "nodeDetailRestore": MessageLookupByLibrary.simpleMessage(
      "Restore original",
    ),
    "nodeDetailRestored": MessageLookupByLibrary.simpleMessage(
      "Restored the original config; restart the core to apply",
    ),
    "nodeDetailSave": MessageLookupByLibrary.simpleMessage("Save"),
    "nodeDetailSaved": MessageLookupByLibrary.simpleMessage(
      "Saved; restart the core to apply",
    ),
    "nodeDuplicatesDelete": m90,
    "nodeDuplicatesFound": m91,
    "nodeDuplicatesNone": MessageLookupByLibrary.simpleMessage(
      "No duplicate servers",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("Node Exclusion"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "Match node names, e.g. HK|Hong Kong. Use (?i) for case-insensitive matching; leave blank to show all. Subscription data is preserved.",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|Hong Kong|🇭🇰",
    ),
    "nodeExport": MessageLookupByLibrary.simpleMessage("Export nodes"),
    "nodeExportDone": MessageLookupByLibrary.simpleMessage(
      "Copied to clipboard",
    ),
    "nodeExportEmpty": MessageLookupByLibrary.simpleMessage("Nothing selected"),
    "nodeExportTitle": MessageLookupByLibrary.simpleMessage("Exported links"),
    "nodeManagement": m92,
    "nodeName": MessageLookupByLibrary.simpleMessage("Node Name"),
    "nodeNameHint": m93,
    "nodeNameLabel": MessageLookupByLibrary.simpleMessage("Node name"),
    "nodeNoMatches": MessageLookupByLibrary.simpleMessage("No matching nodes"),
    "nodeOnlyFailed": MessageLookupByLibrary.simpleMessage("Failed only"),
    "nodeProtocol": MessageLookupByLibrary.simpleMessage("Node protocol"),
    "nodeProviderReadOnly": MessageLookupByLibrary.simpleMessage(
      "Managed by the subscription provider. View and export here; edit or remove nodes at the source.",
    ),
    "nodeQualityHistory": MessageLookupByLibrary.simpleMessage(
      "Node quality · 7 days",
    ),
    "nodeSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search name or server",
    ),
    "nodeSelectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "nodeSortDefault": MessageLookupByLibrary.simpleMessage("Default order"),
    "nodeSortDelay": MessageLookupByLibrary.simpleMessage("By latency"),
    "nodeSortName": MessageLookupByLibrary.simpleMessage("By name"),
    "nodeSortProtocol": MessageLookupByLibrary.simpleMessage("By protocol"),
    "nodeStandaloneUnsupported": MessageLookupByLibrary.simpleMessage(
      "Core X does not support standalone ShadowTLS or Juicity. Keep ShadowTLS nested in a supported node. Nothing was imported.",
    ),
    "nodeTestAll": MessageLookupByLibrary.simpleMessage("Test all"),
    "nodeTestCancel": MessageLookupByLibrary.simpleMessage("Cancel test"),
    "nodeTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "Apply this profile before running URL tests",
    ),
    "nodeTestingProgress": m94,
    "nodeUnsupportedLegacy": MessageLookupByLibrary.simpleMessage(
      "Unsupported standalone protocol. Correct the profile or remove this node.",
    ),
    "nodeUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "Update current subscription",
    ),
    "none": MessageLookupByLibrary.simpleMessage("None"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("Not Recommended"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Current proxy group cannot be selected.",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("Not Unlocked"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "High Priority",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Adjust current notification bar to foreground high priority",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("Use NTP time service"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("Update Interval"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("Port"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("Server"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Enable NTP time service",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "No profile. Please add one.",
    ),
    "nullTip": m95,
    "numberTip": m96,
    "obfsModeLabel": MessageLookupByLibrary.simpleMessage("Obfs mode"),
    "obfsNoneOff": MessageLookupByLibrary.simpleMessage("None (off)"),
    "officialCommunity": MessageLookupByLibrary.simpleMessage(
      "Official community",
    ),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1 Column"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("Online Panel"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Icon Only"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage(
      "Third-Party Apps Only",
    ),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Proxy Traffic Only",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Only record proxy traffic",
    ),
    "open": MessageLookupByLibrary.simpleMessage("Open"),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Open Zashboard"),
    "openGateway": MessageLookupByLibrary.simpleMessage("Open Gateway"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Open Settings"),
    "openSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "Open subscription website",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("Organization / ASN"),
    "optionalDashboardDescription": MessageLookupByLibrary.simpleMessage(
      "Downloaded the first time you open the web dashboard. A saved copy remains available offline.",
    ),
    "optionalMrsDescription": MessageLookupByLibrary.simpleMessage(
      "Optional offline rules. Download in advance to use bundle-backed rules without a network connection.",
    ),
    "optionalResourceFailed": MessageLookupByLibrary.simpleMessage(
      "Download failed. Check your connection and retry.",
    ),
    "optionalResourceReady": MessageLookupByLibrary.simpleMessage(
      "Downloaded · available offline",
    ),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Other Contributors (Random Order)",
    ),
    "otherSettings": MessageLookupByLibrary.simpleMessage("Enhanced Tools"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Modify enhanced tool settings",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound Mode"),
    "override": MessageLookupByLibrary.simpleMessage("Override"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Override proxy configurations",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Override Destination",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Override destination with sniffed result",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Override DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s DNS settings",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "Override Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Experimental settings",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Inactive in script mode",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("Override NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s NTP settings",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage(
      "Override Original Rules",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("Override Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Sniffer settings",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("Override Config"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("Override Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Override profile\'s Tunnel settings",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Permission denied. Cannot access app list.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Permission to access installed apps is required. Grant now?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Palette"),
    "parseNoValidNode": MessageLookupByLibrary.simpleMessage(
      "No valid proxy information found. Please check the format.",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Parse Pure IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Parse pure IP connections",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordAuth": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pasteFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Paste from Clipboard",
    ),
    "peerPublicKey": MessageLookupByLibrary.simpleMessage("Peer public key"),
    "pickerLatency": MessageLookupByLibrary.simpleMessage("Latency"),
    "pickerName": MessageLookupByLibrary.simpleMessage("Name"),
    "pickerNoDelay": MessageLookupByLibrary.simpleMessage(
      "No latency yet - sorting by name until a node is tested",
    ),
    "pickerProbing": MessageLookupByLibrary.simpleMessage("Probing latency…"),
    "pickerSmart": MessageLookupByLibrary.simpleMessage("Smart"),
    "pin": MessageLookupByLibrary.simpleMessage("Pin"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Please bind WebDAV",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "Please close System Proxy first",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "Please close TUN first",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter the admin password",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "Please upload a file",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Please upload a valid QR code",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portFallback": MessageLookupByLibrary.simpleMessage("Port Fallback"),
    "portFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Use another port when the configured one is already taken",
    ),
    "portFallbackNotice": m97,
    "portFallbackNoticeSwitch": MessageLookupByLibrary.simpleMessage(
      "Notify on port fallback",
    ),
    "portFallbackNoticeSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Tell me when a busy port was swapped for this session",
    ),
    "portLabel": MessageLookupByLibrary.simpleMessage("Port"),
    "portTip": m98,
    "powerSwitch": MessageLookupByLibrary.simpleMessage("Power"),
    "preProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ Manually enter pre-proxy node name...",
    ),
    "preProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "None (connect directly to subscription node)",
    ),
    "preProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "Before traffic enters the subscription node, it first tunnels through the pre-proxy node. Useful for rescuing blocked nodes.",
    ),
    "preProxySectionTitle": MessageLookupByLibrary.simpleMessage(
      "1. Pre-proxy",
    ),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Prioritize DoH HTTP/3",
    ),
    "preparingInstall": MessageLookupByLibrary.simpleMessage(
      "Preparing the installer",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("Press a key"),
    "preventDnsLeak": MessageLookupByLibrary.simpleMessage("Prevent DNS leak"),
    "preventDnsLeakDesc": MessageLookupByLibrary.simpleMessage(
      "Keeps DNS inside the tunnel and replaces router or ISP resolvers with public DoH, so the local network never sees your domains.",
    ),
    "preventWebRtcLeak": MessageLookupByLibrary.simpleMessage(
      "Prevent WebRTC real IP leaks",
    ),
    "preventWebRtcLeakDesc": MessageLookupByLibrary.simpleMessage(
      "Blocks STUN/TURN probes to stop real public IP exposure, keeping overseas accounts and cross-border e-commerce safe",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "Private / LAN IP Address",
    ),
    "privateKey": MessageLookupByLibrary.simpleMessage("Private key"),
    "processNamesHint": MessageLookupByLibrary.simpleMessage(
      "One package or process name per line",
    ),
    "processNamesInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a package or process name on each line, without commas or control characters.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("Profile & Rules"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter a valid interval"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Please enter update interval"),
    "profileChainChoose": MessageLookupByLibrary.simpleMessage("Choose a node"),
    "profileChainDeferredNode": MessageLookupByLibrary.simpleMessage(
      "Dynamic configuration; checked when applied",
    ),
    "profileChainDialogTitle": m99,
    "profileChainDisabledHint": MessageLookupByLibrary.simpleMessage(
      "Selections are kept; the chain will not be enabled",
    ),
    "profileChainDraftPreview": MessageLookupByLibrary.simpleMessage(
      "Draft route",
    ),
    "profileChainEditorTitle": MessageLookupByLibrary.simpleMessage(
      "Proxy chain settings",
    ),
    "profileChainEmpty": MessageLookupByLibrary.simpleMessage(
      "No nodes in this profile. Check its configuration first.",
    ),
    "profileChainEnableHint": MessageLookupByLibrary.simpleMessage(
      "Use the selected entry and exit",
    ),
    "profileChainEnableTitle": MessageLookupByLibrary.simpleMessage(
      "Enable this profile’s chain",
    ),
    "profileChainGlobalOverride": MessageLookupByLibrary.simpleMessage(
      "Global chain is enabled; these profile settings will be retained",
    ),
    "profileChainInactive": MessageLookupByLibrary.simpleMessage("Off"),
    "profileChainInvalidPath": MessageLookupByLibrary.simpleMessage(
      "The route has conflicting references. Check the selected nodes.",
    ),
    "profileChainLandingRole": MessageLookupByLibrary.simpleMessage(
      "Exit proxy",
    ),
    "profileChainLoading": MessageLookupByLibrary.simpleMessage(
      "Reading profile nodes…",
    ),
    "profileChainMissingNode": MessageLookupByLibrary.simpleMessage(
      "This node is no longer in the profile. Select another.",
    ),
    "profileChainPolicy": MessageLookupByLibrary.simpleMessage("Policy group"),
    "profileChainPreRole": MessageLookupByLibrary.simpleMessage("Entry proxy"),
    "profileChainProxies": MessageLookupByLibrary.simpleMessage(
      "Pre and landing proxies",
    ),
    "profileChainSaved": MessageLookupByLibrary.simpleMessage(
      "Pre-proxy and landing proxy settings saved",
    ),
    "profileChainSaving": MessageLookupByLibrary.simpleMessage(
      "Saving and applying…",
    ),
    "profileChainUnsaved": MessageLookupByLibrary.simpleMessage("Unsaved"),
    "profileChainWarpEntry": MessageLookupByLibrary.simpleMessage("WARP entry"),
    "profileChainWarpExit": MessageLookupByLibrary.simpleMessage("WARP exit"),
    "profileChainWarpMissing": MessageLookupByLibrary.simpleMessage(
      "Set up a WARP key first",
    ),
    "profileDragSort": MessageLookupByLibrary.simpleMessage(
      "Drag cards to sort",
    ),
    "profileDragSortHint": MessageLookupByLibrary.simpleMessage(
      "Hold and drag a card. Changes are saved automatically.",
    ),
    "profileFallbackFailed": MessageLookupByLibrary.simpleMessage(
      "The previous config could not be restored either",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Profile modified. Disable auto-update?",
    ),
    "profileImportFailed": m100,
    "profileManageNodes": MessageLookupByLibrary.simpleMessage(
      "Manage / add nodes",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a profile name",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "Profile parse error",
    ),
    "profileSkipCertVerifyHint": MessageLookupByLibrary.simpleMessage(
      "Only for this subscription download. The connection may be insecure.",
    ),
    "profileSortDone": MessageLookupByLibrary.simpleMessage("Done"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please enter a profile URL",
    ),
    "profileUserAgent": MessageLookupByLibrary.simpleMessage(
      "Subscription User-Agent",
    ),
    "profileUserAgentHint": MessageLookupByLibrary.simpleMessage(
      "Default (Fluxora)",
    ),
    "profileUserAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Use a single line of printable ASCII characters.",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profile Sorting"),
    "progress": MessageLookupByLibrary.simpleMessage("Progress"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "protocol": MessageLookupByLibrary.simpleMessage("Proxy Protocol"),
    "providerImportInterrupted": MessageLookupByLibrary.simpleMessage(
      "Import was interrupted. The original file is in .provider-recovery under the app data directory. Reload the profile and check the provider.",
    ),
    "providerImportUnsupported": MessageLookupByLibrary.simpleMessage(
      "Only verifiable text providers can be imported. The original file was not replaced.",
    ),
    "providerImportUnverified": MessageLookupByLibrary.simpleMessage(
      "Could not verify the update. Reload the profile and check the provider.",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Providers"),
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("Province / City"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Proxy Settings"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Proxy Chains"),
    "proxyCheckAuthNotRequired": MessageLookupByLibrary.simpleMessage(
      "Authentication: not required; password was not verified",
    ),
    "proxyCheckAuthRejected": MessageLookupByLibrary.simpleMessage(
      "Authentication: rejected",
    ),
    "proxyCheckAuthUnknown": MessageLookupByLibrary.simpleMessage(
      "Authentication: not verified",
    ),
    "proxyCheckAuthVerified": MessageLookupByLibrary.simpleMessage(
      "Authentication: credentials accepted",
    ),
    "proxyCheckCurrentRoute": MessageLookupByLibrary.simpleMessage(
      "Current connection",
    ),
    "proxyCheckCurrentRouteHint": MessageLookupByLibrary.simpleMessage(
      "Reaches this proxy through the running rules, then verifies its credentials and HTTPS exit. This does not test each configured hop.",
    ),
    "proxyCheckDirect": MessageLookupByLibrary.simpleMessage(
      "Direct connection",
    ),
    "proxyCheckDirectHint": MessageLookupByLibrary.simpleMessage(
      "Tests these credentials and the HTTPS exit directly, without using the entry hop.",
    ),
    "proxyCheckExit": MessageLookupByLibrary.simpleMessage("Exit IP"),
    "proxyCheckInvalidAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a valid server and port (1–65535).",
    ),
    "proxyCheckResidentialUnknown": MessageLookupByLibrary.simpleMessage(
      "Residential classification: not verified by the IP data source",
    ),
    "proxyCheckStartService": MessageLookupByLibrary.simpleMessage(
      "Start the service before testing through the current connection.",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy Group"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("Proxy Groups"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("Proxy Nameserver"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Used to resolve proxy nodes",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("Proxy Port"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Set the Clash listening port",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy Providers"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Proxy Providers",
    ),
    "pskKey": MessageLookupByLibrary.simpleMessage("PSK pre-shared key"),
    "pulse": MessageLookupByLibrary.simpleMessage("Pulse"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Pure Black Mode"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR Code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan QR code to get profile",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC ECN",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC Explicit Congestion Notification",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC GSO",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "Disable QUIC Generic Segmentation Offload",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage(
      "QUIC Port Sniffing",
    ),
    "quickControlApplication": MessageLookupByLibrary.simpleMessage(
      "Open Fluxora",
    ),
    "quickControlCancelStart": MessageLookupByLibrary.simpleMessage(
      "Cancel connection",
    ),
    "quickControlConfirmStop": MessageLookupByLibrary.simpleMessage(
      "Confirm before stopping",
    ),
    "quickControlDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Diagnostics",
    ),
    "quickControlInApp": MessageLookupByLibrary.simpleMessage(
      "Opens inside Fluxora on this platform.",
    ),
    "quickControlLegacyClick": MessageLookupByLibrary.simpleMessage(
      "Keep existing behaviour",
    ),
    "quickControlLinuxMenu": MessageLookupByLibrary.simpleMessage(
      "Your desktop environment controls tray clicks. Use the menu or this page to open quick control.",
    ),
    "quickControlMenu": MessageLookupByLibrary.simpleMessage("Native menu"),
    "quickControlMoreNodes": MessageLookupByLibrary.simpleMessage(
      "More nodes…",
    ),
    "quickControlProxyUnavailable": MessageLookupByLibrary.simpleMessage(
      "System proxy switching is unavailable in this platform backend.",
    ),
    "quickControlRestore": MessageLookupByLibrary.simpleMessage(
      "Restore quick control defaults",
    ),
    "quickControlSettings": MessageLookupByLibrary.simpleMessage(
      "Quick control settings",
    ),
    "quickControlShowDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Show connection diagnostics",
    ),
    "quickControlShowMode": MessageLookupByLibrary.simpleMessage(
      "Show proxy mode",
    ),
    "quickControlShowNode": MessageLookupByLibrary.simpleMessage(
      "Show node switching",
    ),
    "quickControlShowProxy": MessageLookupByLibrary.simpleMessage(
      "Show system proxy",
    ),
    "quickControlShowSpeed": MessageLookupByLibrary.simpleMessage(
      "Show live traffic",
    ),
    "quickControlShowTun": MessageLookupByLibrary.simpleMessage(
      "Show TUN switch",
    ),
    "quickControlStopQuestion": MessageLookupByLibrary.simpleMessage(
      "Stop the current connection?",
    ),
    "quickControlTileLongPress": MessageLookupByLibrary.simpleMessage(
      "Open quick control on tile long press",
    ),
    "quickControlTileLongPressDescription":
        MessageLookupByLibrary.simpleMessage(
          "Off opens the Fluxora app instead.",
        ),
    "quickControlTitle": MessageLookupByLibrary.simpleMessage("Quick control"),
    "quickControlUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The system has not confirmed the change. Check connection details.",
    ),
    "quickControlUnknown": MessageLookupByLibrary.simpleMessage(
      "Not confirmed",
    ),
    "quickImport": MessageLookupByLibrary.simpleMessage("Smart Quick Import"),
    "quickImportDesc": MessageLookupByLibrary.simpleMessage(
      "One-click import from IP:port:user:password, links and other common formats",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("Quick Response"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Disconnect on network change (WiFi/Mobile)",
    ),
    "quickSwitch": MessageLookupByLibrary.simpleMessage("Quick switch"),
    "r28AccessType": MessageLookupByLibrary.simpleMessage(
      "Reported network types",
    ),
    "r28After": MessageLookupByLibrary.simpleMessage("After"),
    "r28Background": MessageLookupByLibrary.simpleMessage("Background"),
    "r28Before": MessageLookupByLibrary.simpleMessage("Before"),
    "r28Bluetooth": MessageLookupByLibrary.simpleMessage("Bluetooth"),
    "r28Caution": MessageLookupByLibrary.simpleMessage(
      "A network type does not confirm Internet access or VPN traffic capture.",
    ),
    "r28Checks": MessageLookupByLibrary.simpleMessage(
      "Existing checks to review",
    ),
    "r28ClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Clear the network event history for this app session?",
    ),
    "r28Concurrent": MessageLookupByLibrary.simpleMessage(
      "Changes in the same time window",
    ),
    "r28ConfigChange": MessageLookupByLibrary.simpleMessage(
      "Configuration generation changed",
    ),
    "r28ConnectionChange": MessageLookupByLibrary.simpleMessage(
      "Connection check changed",
    ),
    "r28Correlation": MessageLookupByLibrary.simpleMessage(
      "Evidence correlation",
    ),
    "r28Detached": MessageLookupByLibrary.simpleMessage("Detached"),
    "r28DirectlyObserved": MessageLookupByLibrary.simpleMessage(
      "Directly observed",
    ),
    "r28DnsChange": MessageLookupByLibrary.simpleMessage("DNS state changed"),
    "r28DnsFailure": MessageLookupByLibrary.simpleMessage(
      "Private DNS refresh failed",
    ),
    "r28Empty": MessageLookupByLibrary.simpleMessage(
      "No network changes recorded in this session.",
    ),
    "r28Ethernet": MessageLookupByLibrary.simpleMessage("Ethernet"),
    "r28EvidenceLevel": MessageLookupByLibrary.simpleMessage("Evidence level"),
    "r28EvidenceSource": MessageLookupByLibrary.simpleMessage(
      "Evidence source",
    ),
    "r28Facts": MessageLookupByLibrary.simpleMessage("Observed facts"),
    "r28FilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "r28FilterDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "r28FilterFailures": MessageLookupByLibrary.simpleMessage("Failures"),
    "r28FilterNetwork": MessageLookupByLibrary.simpleMessage("Network"),
    "r28FilterRecovery": MessageLookupByLibrary.simpleMessage("Recovery"),
    "r28FilterTunnel": MessageLookupByLibrary.simpleMessage("VPN / tunnel"),
    "r28Foreground": MessageLookupByLibrary.simpleMessage("Foreground"),
    "r28Hidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "r28HistoryLimit": MessageLookupByLibrary.simpleMessage(
      "Session-only history · up to 200 events",
    ),
    "r28Inactive": MessageLookupByLibrary.simpleMessage("Inactive"),
    "r28Inconclusive": MessageLookupByLibrary.simpleMessage("Inconclusive"),
    "r28Initial": MessageLookupByLibrary.simpleMessage("Initial observation"),
    "r28LifecycleChange": MessageLookupByLibrary.simpleMessage(
      "App lifecycle changed",
    ),
    "r28Missing": MessageLookupByLibrary.simpleMessage("Missing evidence"),
    "r28Mobile": MessageLookupByLibrary.simpleMessage("Mobile network"),
    "r28NetworkChange": MessageLookupByLibrary.simpleMessage(
      "Network access changed",
    ),
    "r28NetworkTypes": MessageLookupByLibrary.simpleMessage("Network types"),
    "r28NoCause": MessageLookupByLibrary.simpleMessage(
      "Timing alone does not prove cause.",
    ),
    "r28NoNetwork": MessageLookupByLibrary.simpleMessage("No network"),
    "r28NoProbe": MessageLookupByLibrary.simpleMessage(
      "No additional network checks are started.",
    ),
    "r28NodeTest": MessageLookupByLibrary.simpleMessage("Node check recorded"),
    "r28NotComparable": MessageLookupByLibrary.simpleMessage(
      "Not comparable: evidence is missing, stale, or belongs to another network revision.",
    ),
    "r28NotMeasured": MessageLookupByLibrary.simpleMessage("Not observed"),
    "r28OtherNetwork": MessageLookupByLibrary.simpleMessage("Other network"),
    "r28Overview": MessageLookupByLibrary.simpleMessage("Current environment"),
    "r28Possible": MessageLookupByLibrary.simpleMessage("Possible relation"),
    "r28Record": MessageLookupByLibrary.simpleMessage("Record session events"),
    "r28RecordOff": MessageLookupByLibrary.simpleMessage(
      "Event recording is off.",
    ),
    "r28SafeReport": MessageLookupByLibrary.simpleMessage(
      "The report includes event categories and safe status codes only. It omits network identifiers, addresses, hostnames, and raw errors.",
    ),
    "r28ServiceChange": MessageLookupByLibrary.simpleMessage(
      "Service state changed",
    ),
    "r28SessionChange": MessageLookupByLibrary.simpleMessage(
      "Runtime session changed",
    ),
    "r28SourceAndroid": MessageLookupByLibrary.simpleMessage(
      "Android VPN callback",
    ),
    "r28SourceClient": MessageLookupByLibrary.simpleMessage("Fluxora client"),
    "r28SourceConnectivity": MessageLookupByLibrary.simpleMessage(
      "System connectivity",
    ),
    "r28SourceCore": MessageLookupByLibrary.simpleMessage("Core status"),
    "r28SourceDetection": MessageLookupByLibrary.simpleMessage(
      "Existing network detection",
    ),
    "r28SystemReported": MessageLookupByLibrary.simpleMessage(
      "Reported by system",
    ),
    "r28TimedOut": MessageLookupByLibrary.simpleMessage("Timed out"),
    "r28Timeline": MessageLookupByLibrary.simpleMessage("Recent changes"),
    "r28Title": MessageLookupByLibrary.simpleMessage("Network environment"),
    "r28TunnelChange": MessageLookupByLibrary.simpleMessage(
      "VPN or tunnel state changed",
    ),
    "r28Uncertain": MessageLookupByLibrary.simpleMessage("Uncertain"),
    "r28Unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "r28UnknownNetwork": MessageLookupByLibrary.simpleMessage(
      "Unknown network",
    ),
    "r28Vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "r28Wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Rainbow"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("Real-time Speed"),
    "realityPublicKey": MessageLookupByLibrary.simpleMessage(
      "REALITY public key",
    ),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("Reclaimable"),
    "recovery": MessageLookupByLibrary.simpleMessage("Restore"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Restore All Data"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage(
      "Restore Profiles Only",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Recovery Strategy",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "Restore Successful",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir Port"),
    "redo": MessageLookupByLibrary.simpleMessage("Redo"),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("Refresh App List"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "Refresh the app list?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("RegExp"),
    "relativeDaysAgo": m101,
    "relativeHoursAgo": m102,
    "relativeMinutesAgo": m103,
    "relativeMonthsAgo": m104,
    "relativeYearsAgo": m105,
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup data to WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Remote Destination",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Restore data from WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "rename": MessageLookupByLibrary.simpleMessage("Rename"),
    "replace": MessageLookupByLibrary.simpleMessage("Replace"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Replace All"),
    "request": MessageLookupByLibrary.simpleMessage("Request"),
    "requests": MessageLookupByLibrary.simpleMessage("Requests"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage(
      "View recent request logs",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("Reset Icon Cache"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to reset?",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Resources"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "External resource info",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect Rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS connections follow Rules",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Restart"),
    "restartApp": MessageLookupByLibrary.simpleMessage("Restart App"),
    "restartCore": MessageLookupByLibrary.simpleMessage("Restart core"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Manually restart the core?",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Restart the core? Active connections will briefly drop.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("Restart Core"),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "Restart TUN for changes to take effect",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restore"),
    "retest": MessageLookupByLibrary.simpleMessage("Check again"),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("Right Click"),
    "roleEntry": MessageLookupByLibrary.simpleMessage("Entry node"),
    "roleExit": MessageLookupByLibrary.simpleMessage("Landing exit"),
    "roleRelay": MessageLookupByLibrary.simpleMessage("Relay node"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("Rotating Circle"),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleConflict": MessageLookupByLibrary.simpleMessage(
      "Duplicate, invalid or shadowed rule",
    ),
    "ruleContextChanged": MessageLookupByLibrary.simpleMessage(
      "Cannot confirm the active configuration. Reopen the connection or check overrides.",
    ),
    "ruleExactHint": MessageLookupByLibrary.simpleMessage(
      "Only this target. Earlier rules may take precedence. Check a new connection after applying.",
    ),
    "ruleFirst": MessageLookupByLibrary.simpleMessage("First in local rules"),
    "ruleFromConnection": MessageLookupByLibrary.simpleMessage(
      "Create an exact rule",
    ),
    "ruleHitsUnavailable": MessageLookupByLibrary.simpleMessage(
      "No unique rule or reliable counter",
    ),
    "ruleLast": MessageLookupByLibrary.simpleMessage("Last in local rules"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Rule Name"),
    "ruleNoReceipt": MessageLookupByLibrary.simpleMessage(
      "No verified active configuration. Only the current profile can be reviewed.",
    ),
    "ruleObservedExact": MessageLookupByLibrary.simpleMessage(
      "New connection matches the saved rule and group",
    ),
    "ruleProviderWarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Some rule-sets were not loaded",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule Providers"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Rule Providers",
    ),
    "ruleScriptOwner": MessageLookupByLibrary.simpleMessage(
      "A script or aggregate controls these rules. Review its overrides first.",
    ),
    "ruleStatsRead": MessageLookupByLibrary.simpleMessage(
      "Read rule hits for this configuration",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule Target"),
    "rulesCount": MessageLookupByLibrary.simpleMessage("Rules"),
    "runTime": MessageLookupByLibrary.simpleMessage("Uptime"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("Runtime Config"),
    "runtimeHopDelay": MessageLookupByLibrary.simpleMessage("Node probe"),
    "runtimeIpDelay": MessageLookupByLibrary.simpleMessage("IP lookup time"),
    "runtimeRoutePending": MessageLookupByLibrary.simpleMessage(
      "Route not observed yet",
    ),
    "safeReport": MessageLookupByLibrary.simpleMessage("Diagnostic summary"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAndApply": MessageLookupByLibrary.simpleMessage("Save and apply"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Save changes?"),
    "saveNode": MessageLookupByLibrary.simpleMessage("Save node"),
    "saveTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to save?",
    ),
    "scenarioAi": MessageLookupByLibrary.simpleMessage("AI Services"),
    "scenarioEcommerce": MessageLookupByLibrary.simpleMessage("E-commerce"),
    "scenarioEmail": MessageLookupByLibrary.simpleMessage("Email"),
    "scenarioGaming": MessageLookupByLibrary.simpleMessage("Gaming"),
    "scenarioSocial": MessageLookupByLibrary.simpleMessage("Social Sign-up"),
    "scenarioStreaming": MessageLookupByLibrary.simpleMessage("Streaming"),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "Global override script config",
    ),
    "scriptSyncRejected": MessageLookupByLibrary.simpleMessage(
      "No valid script was received. The previous script was kept.",
    ),
    "scriptUrlNotAScript": MessageLookupByLibrary.simpleMessage(
      "This link returned a web page, not a script file. On GitHub, use the Raw link.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "seconds": MessageLookupByLibrary.simpleMessage("Seconds"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "Secret copied to clipboard",
    ),
    "securityLabel": MessageLookupByLibrary.simpleMessage("Security/TLS"),
    "securityNonePlain": MessageLookupByLibrary.simpleMessage(
      "None (plaintext)",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select All"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "Select Backup Version",
    ),
    "selected": MessageLookupByLibrary.simpleMessage("Selected"),
    "selectedCountTitle": m106,
    "serverAddress": MessageLookupByLibrary.simpleMessage("Server Address"),
    "serverAddressHint": MessageLookupByLibrary.simpleMessage("IP or domain"),
    "serverAddressLabel": MessageLookupByLibrary.simpleMessage(
      "Server address",
    ),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Please enter the server address",
    ),
    "serviceReady": MessageLookupByLibrary.simpleMessage("Service Ready"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("Service Running"),
    "setSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "Set quick link",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage(
      "Show Hidden Items",
    ),
    "showMenu": MessageLookupByLibrary.simpleMessage("Open Menu"),
    "showPanel": MessageLookupByLibrary.simpleMessage("Show Window"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("Linkage Switch"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Display independent switch button on the homepage",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("Compact"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Silent Launch"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start in the background",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Skip certificate verification",
    ),
    "skipCertVerifyDesc": MessageLookupByLibrary.simpleMessage(
      "Fixes self-signed certificate or TLS handshake errors",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Skip Domain"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Skip Destination IP",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "Skip Local Authentication",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "Allow local machine to access proxy without credentials",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("Skip Source IP"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("Smart Auto-Stop"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "Stop VPN on specific networks",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Smart Auto-Stop running",
    ),
    "smartCheckFailed": m107,
    "smartCheckNow": MessageLookupByLibrary.simpleMessage("Check now"),
    "smartChecking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("Smart Delay"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Launch after network connected",
    ),
    "smartNeedCurrent": MessageLookupByLibrary.simpleMessage(
      "Set this node as the current route before checking",
    ),
    "smartNoData": MessageLookupByLibrary.simpleMessage("No data"),
    "smartNoScore": MessageLookupByLibrary.simpleMessage("No score"),
    "smartRecheck": MessageLookupByLibrary.simpleMessage("Check again"),
    "smartSetAsCurrent": MessageLookupByLibrary.simpleMessage(
      "Set as current route, then check",
    ),
    "smartSuspect": MessageLookupByLibrary.simpleMessage(
      "Possibly unavailable",
    ),
    "snellVersion": MessageLookupByLibrary.simpleMessage("Snell version"),
    "sniHint": MessageLookupByLibrary.simpleMessage(
      "Leave blank to default to the server address",
    ),
    "sniLabel": MessageLookupByLibrary.simpleMessage(
      "SNI (ServerName / camouflage domain)",
    ),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "One address per line",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "Modify domain sniffer config",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "One domain per line",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("Ports"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("Status"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Enable Sniffer service",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks Port"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Special Proxy"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Special Rules"),
    "specificDialerProxy": MessageLookupByLibrary.simpleMessage(
      "Specify a dedicated hop",
    ),
    "spinningLines": MessageLookupByLibrary.simpleMessage("Spinning Lines"),
    "stCopied": MessageLookupByLibrary.simpleMessage("Copied"),
    "stCopy": MessageLookupByLibrary.simpleMessage("Copy"),
    "stJitter": MessageLookupByLibrary.simpleMessage("jitter"),
    "stLatency": MessageLookupByLibrary.simpleMessage("Latency"),
    "stPhaseDone": MessageLookupByLibrary.simpleMessage("Test complete"),
    "stPhaseDownload": MessageLookupByLibrary.simpleMessage(
      "Testing download...",
    ),
    "stPhaseFailed": MessageLookupByLibrary.simpleMessage("Test failed"),
    "stPhaseLatency": MessageLookupByLibrary.simpleMessage(
      "Measuring latency...",
    ),
    "stPhaseUpload": MessageLookupByLibrary.simpleMessage("Testing upload..."),
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack Mode"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startTest": MessageLookupByLibrary.simpleMessage("Delay Test"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting..."),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Uses system DNS when disabled",
    ),
    "stillUsingProfile": m108,
    "stop": MessageLookupByLibrary.simpleMessage("Stop"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("Store Fix"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Fix Play Store download issues",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Strict Route"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Use TUN strict routing mode",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "subRule": MessageLookupByLibrary.simpleMessage("Sub Rule"),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "subscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "Subscription website",
    ),
    "subscriptionWebsiteFromSubscription": MessageLookupByLibrary.simpleMessage(
      "From subscription",
    ),
    "subscriptionWebsiteHelp": MessageLookupByLibrary.simpleMessage(
      "Opens in your system browser. Fluxora does not read the page.",
    ),
    "subscriptionWebsiteInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter a valid http/https URL",
    ),
    "subscriptionWebsiteLabel": MessageLookupByLibrary.simpleMessage(
      "Display name (optional)",
    ),
    "subscriptionWebsiteLabelHint": MessageLookupByLibrary.simpleMessage(
      "Website / Renew",
    ),
    "subscriptionWebsiteManual": MessageLookupByLibrary.simpleMessage("Manual"),
    "subscriptionWebsiteOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Could not open browser",
    ),
    "subscriptionWebsiteSuggested": MessageLookupByLibrary.simpleMessage(
      "Use subscription domain",
    ),
    "subscriptionWebsiteTrustDesc": MessageLookupByLibrary.simpleMessage(
      "This link comes from your subscription. Confirm the domain before opening.",
    ),
    "subscriptionWebsiteTrustRemember": MessageLookupByLibrary.simpleMessage(
      "Don\'t ask again for this site",
    ),
    "subscriptionWebsiteTrustTitle": MessageLookupByLibrary.simpleMessage(
      "Open subscription website?",
    ),
    "subscriptionWebsiteUrl": MessageLookupByLibrary.simpleMessage(
      "Quick link",
    ),
    "success": MessageLookupByLibrary.simpleMessage("Success"),
    "switchCard": MessageLookupByLibrary.simpleMessage("Switch card"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("Switch"),
    "switchProfileFailed": MessageLookupByLibrary.simpleMessage(
      "Switch Subscription Failed",
    ),
    "switchProxy": MessageLookupByLibrary.simpleMessage("Switch"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage(
      "Get Domestic IP",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "syncAll": MessageLookupByLibrary.simpleMessage("Sync All"),
    "syncAllSucceeded": m109,
    "syncCompletedWithSkips": MessageLookupByLibrary.simpleMessage(
      "Sync completed with skipped subscriptions",
    ),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "Sync animation to other pages",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("Sync Failed"),
    "syncIssueAuth": MessageLookupByLibrary.simpleMessage(
      "Server rejected authentication or permission",
    ),
    "syncIssueFormat": MessageLookupByLibrary.simpleMessage(
      "Invalid subscription response or configuration",
    ),
    "syncIssueIo": MessageLookupByLibrary.simpleMessage(
      "File could not be read or written",
    ),
    "syncIssueNetwork": MessageLookupByLibrary.simpleMessage(
      "Connection failed",
    ),
    "syncIssueRateLimited": MessageLookupByLibrary.simpleMessage(
      "Server rate limit reached",
    ),
    "syncIssueServer": MessageLookupByLibrary.simpleMessage("Server error"),
    "syncIssueTimeout": MessageLookupByLibrary.simpleMessage(
      "Request timed out",
    ),
    "syncIssueTls": MessageLookupByLibrary.simpleMessage(
      "TLS or certificate error",
    ),
    "syncIssueUnknown": MessageLookupByLibrary.simpleMessage(
      "Could not sync this subscription",
    ),
    "syncItemLabel": m110,
    "syncNotApplied": MessageLookupByLibrary.simpleMessage(
      "Updating a subscription file does not confirm that the running configuration has been applied.",
    ),
    "syncNothingToUpdate": MessageLookupByLibrary.simpleMessage(
      "No subscriptions need updating",
    ),
    "syncProgress": m111,
    "syncProgressTitle": MessageLookupByLibrary.simpleMessage(
      "Syncing subscriptions",
    ),
    "syncResultTitle": MessageLookupByLibrary.simpleMessage(
      "Subscription sync",
    ),
    "syncRetryFailed": MessageLookupByLibrary.simpleMessage(
      "Retry failed only",
    ),
    "syncSensitiveLabel": MessageLookupByLibrary.simpleMessage(
      "Private subscription",
    ),
    "syncShared": MessageLookupByLibrary.simpleMessage("Shared update"),
    "syncSkippedBusy": MessageLookupByLibrary.simpleMessage(
      "Another update is in progress; result not available",
    ),
    "syncSkippedLocal": MessageLookupByLibrary.simpleMessage(
      "Local configuration — no remote update",
    ),
    "syncSourceChanged": MessageLookupByLibrary.simpleMessage(
      "Subscription source changed; start a new sync",
    ),
    "syncSourceRemoved": MessageLookupByLibrary.simpleMessage(
      "Subscription removed",
    ),
    "syncSummary": m112,
    "syncUpdated": MessageLookupByLibrary.simpleMessage(
      "Subscription file updated",
    ),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemApp": MessageLookupByLibrary.simpleMessage("System App"),
    "systemDns": MessageLookupByLibrary.simpleMessage("System DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("System Font"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System Proxy"),
    "systemProxyActualOff": MessageLookupByLibrary.simpleMessage(
      "The system proxy is actually off",
    ),
    "systemProxyActualOn": MessageLookupByLibrary.simpleMessage(
      "The system proxy is actually on",
    ),
    "systemProxyActualStatus": MessageLookupByLibrary.simpleMessage(
      "Actual system status",
    ),
    "systemProxyChecking": MessageLookupByLibrary.simpleMessage(
      "Checking the actual system status…",
    ),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("Set system proxy"),
    "systemProxyMismatchOff": MessageLookupByLibrary.simpleMessage(
      "The system proxy is still on",
    ),
    "systemProxyMismatchOn": MessageLookupByLibrary.simpleMessage(
      "The setting requests the proxy on, but the system proxy is not actually on",
    ),
    "systemProxyUnknown": MessageLookupByLibrary.simpleMessage(
      "Cannot determine the system proxy status",
    ),
    "systemProxyUnsupported": MessageLookupByLibrary.simpleMessage(
      "This platform does not support system proxy status detection",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP Concurrent"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Allow concurrent TCP connections",
    ),
    "telegramChannel": MessageLookupByLibrary.simpleMessage("Telegram channel"),
    "telegramGroup": MessageLookupByLibrary.simpleMessage("Telegram group"),
    "testAll": MessageLookupByLibrary.simpleMessage("Test All"),
    "testCurrentProxy": MessageLookupByLibrary.simpleMessage(
      "Test connectivity",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test URL"),
    "testing": MessageLookupByLibrary.simpleMessage("Testing"),
    "testingHealth": MessageLookupByLibrary.simpleMessage("Checking…"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text Scaling"),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme Color"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Set theme color and icon",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme Mode"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("Three Bounce"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3 Columns"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("Three In Out"),
    "tight": MessageLookupByLibrary.simpleMessage("Compact"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("Timeout"),
    "tip": MessageLookupByLibrary.simpleMessage("Tip"),
    "titleColor": MessageLookupByLibrary.simpleMessage("Title colour"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "Title is too long, maximum 20 characters supported",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS Port Sniffing"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tolerateRuleProviderErrors": MessageLookupByLibrary.simpleMessage(
      "Ignore rule-set load failures",
    ),
    "tolerateRuleProviderErrorsDesc": MessageLookupByLibrary.simpleMessage(
      "Apply the config even if some rule-sets failed to download. When off, any rule-set failure rejects the whole config",
    ),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Tonal Spot"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("Max 5 rules allowed"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "topologyClient": MessageLookupByLibrary.simpleMessage("This device"),
    "topologyHop": MessageLookupByLibrary.simpleMessage("Entry hop"),
    "topologyLanding": MessageLookupByLibrary.simpleMessage(
      "Residential landing",
    ),
    "topologyRelay": MessageLookupByLibrary.simpleMessage("Relay node"),
    "topologyTarget": MessageLookupByLibrary.simpleMessage("Target service"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Total Traffic"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "trafficIdentityHint": MessageLookupByLibrary.simpleMessage(
      "Only recorded app traffic is counted. Missing process data cannot be attributed later. Settings affect new connections.",
    ),
    "trafficKnownBytes": MessageLookupByLibrary.simpleMessage("Identified"),
    "trafficScopeLedger": MessageLookupByLibrary.simpleMessage(
      "Recorded app connections, including direct traffic. The proxy-only switch uses a different counter.",
    ),
    "trafficSinceStart": MessageLookupByLibrary.simpleMessage(
      "Since this session started",
    ),
    "trafficUnknownBytes": MessageLookupByLibrary.simpleMessage("Unidentified"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic Usage"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Tray Click Behavior",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("Tray Enhancement"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "Control proxy groups in system tray menu",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("Invert Tray Icon"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "Invert the current tray icon color",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "Please try manual refresh",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunActualOff": MessageLookupByLibrary.simpleMessage(
      "The system TUN is actually disabled",
    ),
    "tunActualOn": MessageLookupByLibrary.simpleMessage(
      "The system TUN is actually enabled",
    ),
    "tunActualStatus": MessageLookupByLibrary.simpleMessage(
      "Actual TUN status",
    ),
    "tunChecking": MessageLookupByLibrary.simpleMessage(
      "Checking the actual TUN status…",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "Use TUN to take over device traffic",
    ),
    "tunDnsMode": MessageLookupByLibrary.simpleMessage("System DNS mode"),
    "tunDnsModeDefault": MessageLookupByLibrary.simpleMessage(
      "Follow core default",
    ),
    "tunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "How the core configures system DNS under TUN.",
    ),
    "tunDnsModeDisabled": MessageLookupByLibrary.simpleMessage(
      "Do not touch system DNS",
    ),
    "tunDnsModeHijack": MessageLookupByLibrary.simpleMessage(
      "Also intercept DNS sent to other interfaces",
    ),
    "tunDnsModeNative": MessageLookupByLibrary.simpleMessage(
      "Set TUN address as system DNS",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.",
    ),
    "tunMismatchOff": MessageLookupByLibrary.simpleMessage(
      "TUN is still enabled",
    ),
    "tunMismatchOn": MessageLookupByLibrary.simpleMessage(
      "The setting requests TUN on, but the system TUN is not actually enabled",
    ),
    "tunUnknown": MessageLookupByLibrary.simpleMessage(
      "Cannot determine the actual TUN status",
    ),
    "tunUnsupported": MessageLookupByLibrary.simpleMessage(
      "This platform does not report the actual TUN status",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN Virtual Network Adapter",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Tunnel"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("Listen Address"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Use traffic forwarding tunnel",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage("Forwarding List"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("Network Protocol"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("e.g.: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("Proxy Name"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: proxy (optional)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("Target Address"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "e.g.: 114.114.114.114:53",
    ),
    "tvConfigName": MessageLookupByLibrary.simpleMessage(
      "Config name (optional)",
    ),
    "tvInvalidRequest": MessageLookupByLibrary.simpleMessage(
      "The request could not be processed.",
    ),
    "tvLocalFile": MessageLookupByLibrary.simpleMessage("Local config file"),
    "tvNameHint": MessageLookupByLibrary.simpleMessage(
      "Left empty, it is detected automatically",
    ),
    "tvNeedUrl": MessageLookupByLibrary.simpleMessage(
      "Enter the subscription link first",
    ),
    "tvPairConfirm": MessageLookupByLibrary.simpleMessage(
      "Import this profile only if you sent it from your phone.",
    ),
    "tvPairInstructions": MessageLookupByLibrary.simpleMessage(
      "On your phone, open Fluxora → Add profile → Scan. This code is valid once for 2 minutes.",
    ),
    "tvPairLimits": MessageLookupByLibrary.simpleMessage(
      "Send an HTTPS link or a YAML profile up to 1 MiB. Only scan a code shown on your own TV.",
    ),
    "tvPairNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "TV import was not confirmed. Check the TV before trying again.",
    ),
    "tvPairSending": MessageLookupByLibrary.simpleMessage(
      "Confirm the import on your TV.",
    ),
    "tvPickFile": MessageLookupByLibrary.simpleMessage(
      "Choose a .yaml / .yml config",
    ),
    "tvPushConfig": MessageLookupByLibrary.simpleMessage("🚀 Send config file"),
    "tvPushConnectFailed": MessageLookupByLibrary.simpleMessage(
      "❌ Failed - cannot reach the TV:",
    ),
    "tvPushDoneAuto": MessageLookupByLibrary.simpleMessage(
      "✅ Sent to the TV. It is importing the config now…",
    ),
    "tvPushDoneFile": MessageLookupByLibrary.simpleMessage(
      "✅ Config file sent to the TV",
    ),
    "tvPushFailed": MessageLookupByLibrary.simpleMessage("❌ Failed:"),
    "tvPushSubtitle": MessageLookupByLibrary.simpleMessage(
      "Send a configuration to Android TV",
    ),
    "tvPushTitle": MessageLookupByLibrary.simpleMessage("Fluxora config push"),
    "tvPushToTv": MessageLookupByLibrary.simpleMessage("🚀 Send to TV"),
    "tvPushing": MessageLookupByLibrary.simpleMessage("Sending…"),
    "tvReadFailed": MessageLookupByLibrary.simpleMessage(
      "❌ Could not read the file",
    ),
    "tvReadingPushing": MessageLookupByLibrary.simpleMessage(
      "Reading and sending…",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "Or enter directly in phone browser:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "No available LAN detected, please check Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "Ensure phone and TV are on the same Wi-Fi network",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "Scan the QR code with a supported camera or browser",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Paste subscription URL or upload profile on the webpage and push",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "Profile received, importing...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "Waiting for profile from phone...",
    ),
    "tvSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "tvSubscriptionUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Subscription link (URL)",
    ),
    "tvUrlHint": MessageLookupByLibrary.simpleMessage(
      "Paste a Clash Meta subscription link (https://…)",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2 Columns"),
    "udpForwarding": MessageLookupByLibrary.simpleMessage("UDP Forwarding"),
    "udpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Turn this off if the residential IP does not support UDP and causes errors",
    ),
    "uiAConfigCouldNotBeParsedAReliable": MessageLookupByLibrary.simpleMessage(
      "A config could not be parsed; a reliable diff is unavailable.",
    ),
    "uiAISearch": MessageLookupByLibrary.simpleMessage("AI search"),
    "uiASetWithThisNameAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "A set with this name already exists",
    ),
    "uiAddHomeScreenShortcut": MessageLookupByLibrary.simpleMessage(
      "Add home screen shortcut",
    ),
    "uiAdvancedCapabilities": MessageLookupByLibrary.simpleMessage(
      "Advanced capabilities",
    ),
    "uiAggregateSourceUnreadable": MessageLookupByLibrary.simpleMessage(
      "Could not read this source subscription",
    ),
    "uiAliasTarget": MessageLookupByLibrary.simpleMessage("Alias target"),
    "uiAllSources": MessageLookupByLibrary.simpleMessage("All sources"),
    "uiAllTypes": MessageLookupByLibrary.simpleMessage("All types"),
    "uiAndroidPrivateDNS": MessageLookupByLibrary.simpleMessage(
      "Android Private DNS",
    ),
    "uiAndroidServiceInitFailed": MessageLookupByLibrary.simpleMessage(
      "The Android VPN service did not finish initializing.",
    ),
    "uiAndroidServiceUnavailable": MessageLookupByLibrary.simpleMessage(
      "The Android VPN service is unavailable. Reconnect and try again.",
    ),
    "uiAndroidVpnScopeUnknown": MessageLookupByLibrary.simpleMessage(
      "This traffic record does not expose an Android package identity, so VPN inclusion cannot be confirmed.",
    ),
    "uiAnswers": m113,
    "uiAnyProtocol": MessageLookupByLibrary.simpleMessage("Any protocol"),
    "uiAppAttributionThisPeriod": MessageLookupByLibrary.simpleMessage(
      "App attribution this period",
    ),
    "uiAppIcons": MessageLookupByLibrary.simpleMessage("App icons"),
    "uiAppIdentitySuppliedByCoreCurrentInstallationIs":
        MessageLookupByLibrary.simpleMessage(
          "App identity supplied by Core; current installation is not verified.",
        ),
    "uiAppInformation": MessageLookupByLibrary.simpleMessage("App information"),
    "uiAppQueriesUseThisProviderWithoutFallbackOnly": m114,
    "uiAppRanking": MessageLookupByLibrary.simpleMessage("App ranking"),
    "uiAppUsage": MessageLookupByLibrary.simpleMessage("App usage"),
    "uiAppearanceControls": MessageLookupByLibrary.simpleMessage(
      "Appearance & controls",
    ),
    "uiAppearancePreview": MessageLookupByLibrary.simpleMessage(
      "Appearance preview",
    ),
    "uiApplicationData": MessageLookupByLibrary.simpleMessage(
      "Application & data",
    ),
    "uiApplicationIdentityUnavailable": MessageLookupByLibrary.simpleMessage(
      "Application identity unavailable",
    ),
    "uiApplicationNetworkActivity": MessageLookupByLibrary.simpleMessage(
      "Application network activity",
    ),
    "uiApplicationNumber": m115,
    "uiApplicationSource": MessageLookupByLibrary.simpleMessage(
      "Application / source",
    ),
    "uiApplyChangesTheLauncherIconYourLauncherMay":
        MessageLookupByLibrary.simpleMessage(
          "Apply changes the launcher icon. Your launcher may refresh later.",
        ),
    "uiApplyIcon": MessageLookupByLibrary.simpleMessage("Apply icon"),
    "uiApplyingConfiguration": MessageLookupByLibrary.simpleMessage(
      "Applying configuration",
    ),
    "uiAutoHideNavigationBar": MessageLookupByLibrary.simpleMessage(
      "Auto-hide navigation bar",
    ),
    "uiAutomaticLockCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Automatic · lock current node",
    ),
    "uiAutomaticallySelected": MessageLookupByLibrary.simpleMessage(
      "Automatically selected",
    ),
    "uiAvailable": MessageLookupByLibrary.simpleMessage("Available"),
    "uiAvailableRecords": MessageLookupByLibrary.simpleMessage(
      "Available records",
    ),
    "uiBackToRanking": MessageLookupByLibrary.simpleMessage("Back to ranking"),
    "uiBackgroundBlur": MessageLookupByLibrary.simpleMessage("Background blur"),
    "uiBackgroundLensingAndEdgeDepth": MessageLookupByLibrary.simpleMessage(
      "Background lensing and edge depth",
    ),
    "uiBackgroundShade": MessageLookupByLibrary.simpleMessage(
      "Background shade",
    ),
    "uiBackupContents": MessageLookupByLibrary.simpleMessage("Backup contents"),
    "uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep":
        MessageLookupByLibrary.simpleMessage(
          "Backups contain subscription credentials, passwords and scripts. Keep them private; a lost password cannot be recovered.",
        ),
    "uiBlurTintAndHighlights": MessageLookupByLibrary.simpleMessage(
      "Blur, tint and highlights",
    ),
    "uiBrandIdentity": MessageLookupByLibrary.simpleMessage("Brand identity"),
    "uiBudgetMayNotReachThisCycle": MessageLookupByLibrary.simpleMessage(
      "At this rate, the budget may not be reached this cycle.",
    ),
    "uiBudgetRemaining": MessageLookupByLibrary.simpleMessage(
      "Budget remaining",
    ),
    "uiBuiltInIconSets": MessageLookupByLibrary.simpleMessage(
      "Built-in icon sets",
    ),
    "uiBuiltInServices": MessageLookupByLibrary.simpleMessage(
      "Built-in services",
    ),
    "uiCache": MessageLookupByLibrary.simpleMessage("Cache"),
    "uiCache2": m116,
    "uiCacheLifetimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Cache lifetime unavailable",
    ),
    "uiCached": MessageLookupByLibrary.simpleMessage("Cached"),
    "uiCameraError": MessageLookupByLibrary.simpleMessage("Camera error"),
    "uiCameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "The camera could not be initialized.",
    ),
    "uiCancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "uiCandidate": MessageLookupByLibrary.simpleMessage("Candidate"),
    "uiCannotReadSavedConfiguration": MessageLookupByLibrary.simpleMessage(
      "Cannot read saved configuration",
    ),
    "uiCardOpacity": MessageLookupByLibrary.simpleMessage("Card opacity"),
    "uiCardPreview": MessageLookupByLibrary.simpleMessage("Card preview"),
    "uiCategory": MessageLookupByLibrary.simpleMessage("Category"),
    "uiChainDefault204": MessageLookupByLibrary.simpleMessage(
      "Default 204 endpoint",
    ),
    "uiChainExitSource": m117,
    "uiChainFailedHop": MessageLookupByLibrary.simpleMessage("Failed hop"),
    "uiChainIpUnavailable": MessageLookupByLibrary.simpleMessage(
      "Not obtained",
    ),
    "uiChainLandingHelp": MessageLookupByLibrary.simpleMessage(
      "• Landing node: the exit that opens the connection after the relay hops. The destination sees this exit node’s network characteristics.",
    ),
    "uiChainLandingList": MessageLookupByLibrary.simpleMessage(
      "Landing node list",
    ),
    "uiChainLatencySummary": m118,
    "uiChainParsedNodes": m119,
    "uiChainProbeTarget": MessageLookupByLibrary.simpleMessage("Probe target"),
    "uiChainSegmentFailed": m120,
    "uiChainStartHealthCheck": m121,
    "uiChainThreeHopMode": MessageLookupByLibrary.simpleMessage(
      "Three-hop mode",
    ),
    "uiChainTwoHopMode": MessageLookupByLibrary.simpleMessage("Two-hop mode"),
    "uiChangeGroupIcon": MessageLookupByLibrary.simpleMessage(
      "Change group icon",
    ),
    "uiChangeImage": MessageLookupByLibrary.simpleMessage("Change image"),
    "uiChanges": m122,
    "uiChanges2": MessageLookupByLibrary.simpleMessage("Changes"),
    "uiCheckThatTheFileExistsIsReadableAnd":
        MessageLookupByLibrary.simpleMessage(
          "Check that the file exists, is readable and is no larger than 16 MiB.",
        ),
    "uiCheckedWhenThisTrafficPageRefreshesInThe":
        MessageLookupByLibrary.simpleMessage(
          "Checked when this traffic page refreshes in the foreground. Reminders appear in the app. No timely background or screen-off delivery is promised. Incomplete records suppress quota alerts.",
        ),
    "uiCheckingConnection": MessageLookupByLibrary.simpleMessage(
      "Checking connection…",
    ),
    "uiChooseImage": MessageLookupByLibrary.simpleMessage("Choose image"),
    "uiClarity": MessageLookupByLibrary.simpleMessage("Clarity"),
    "uiClassic": MessageLookupByLibrary.simpleMessage("Classic"),
    "uiClearAppRecords": MessageLookupByLibrary.simpleMessage(
      "Clear app records",
    ),
    "uiClearCustomIcons": MessageLookupByLibrary.simpleMessage(
      "Clear custom icons",
    ),
    "uiClearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "uiClearThisApp": MessageLookupByLibrary.simpleMessage("Clear this app"),
    "uiClearTrafficHistory": MessageLookupByLibrary.simpleMessage(
      "Clear traffic history",
    ),
    "uiClearsDayWeekMonthAndAllTimeHistory":
        MessageLookupByLibrary.simpleMessage(
          "Clears day, week, month and all-time history. Session counters, app records and the connection stay unchanged.",
        ),
    "uiClearsReminderSettingsAndDeliveryMarkersAndTurns":
        MessageLookupByLibrary.simpleMessage(
          "Clears reminder settings and delivery markers, and turns reminders off. Traffic history is kept.",
        ),
    "uiCloseConnection": MessageLookupByLibrary.simpleMessage(
      "Close connection",
    ),
    "uiCloseTestContinues": MessageLookupByLibrary.simpleMessage(
      "Close; test continues",
    ),
    "uiClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "uiCollapseNavigation": MessageLookupByLibrary.simpleMessage(
      "Collapse navigation",
    ),
    "uiColourStudio": MessageLookupByLibrary.simpleMessage("Colour studio"),
    "uiComparisonUnavailable": MessageLookupByLibrary.simpleMessage(
      "Comparison unavailable",
    ),
    "uiCompatibleLensOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "Compatible lens on this device",
    ),
    "uiCompleteRecordsObservedTrafficOnly":
        MessageLookupByLibrary.simpleMessage(
          "Complete records: observed traffic only",
        ),
    "uiCompleteWithinTheIncludedScope": MessageLookupByLibrary.simpleMessage(
      "Complete within the included scope",
    ),
    "uiConfigBuiltinNameAdvice": MessageLookupByLibrary.simpleMessage(
      "Use a distinct name to avoid ambiguous policy references.",
    ),
    "uiConfigBuiltinNameMessage": MessageLookupByLibrary.simpleMessage(
      "This name overlaps a built-in policy.",
    ),
    "uiConfigDnsEnableTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Use true or false without quotes.",
    ),
    "uiConfigDnsEnableTypeMessage": MessageLookupByLibrary.simpleMessage(
      "The DNS enable field must be a boolean.",
    ),
    "uiConfigDnsListEntryAdvice": MessageLookupByLibrary.simpleMessage(
      "Check each resolver address or filter entry.",
    ),
    "uiConfigDnsListEntryMessage": MessageLookupByLibrary.simpleMessage(
      "DNS list entries must be non-empty text.",
    ),
    "uiConfigDnsNameserverEmptyAdvice": MessageLookupByLibrary.simpleMessage(
      "Review the DNS overrides and Core defaults before applying.",
    ),
    "uiConfigDnsNameserverEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "DNS is enabled without an explicit nameserver.",
    ),
    "uiConfigDuplicateNameAdvice": MessageLookupByLibrary.simpleMessage(
      "Use a unique name for each node and group, and update its references.",
    ),
    "uiConfigDuplicateNameAt": m123,
    "uiConfigDuplicateNameMessage": MessageLookupByLibrary.simpleMessage(
      "This node or group name is already defined.",
    ),
    "uiConfigDynamicMembersAdvice": MessageLookupByLibrary.simpleMessage(
      "Check the actual members after applying the configuration.",
    ),
    "uiConfigDynamicMembersMessage": MessageLookupByLibrary.simpleMessage(
      "The final members depend on runtime expansion and filters.",
    ),
    "uiConfigEffectiveConfigPartialAdvice":
        MessageLookupByLibrary.simpleMessage(
          "Review those settings separately; this is not the final Core configuration.",
        ),
    "uiConfigEffectiveConfigPartialMessage":
        MessageLookupByLibrary.simpleMessage(
          "This candidate excludes runtime, aggregate and platform patches.",
        ),
    "uiConfigEmptyConfigAdvice": MessageLookupByLibrary.simpleMessage(
      "Confirm that this is intentional before applying it.",
    ),
    "uiConfigEmptyConfigMessage": MessageLookupByLibrary.simpleMessage(
      "The configuration is empty.",
    ),
    "uiConfigEmptyGroupAdvice": MessageLookupByLibrary.simpleMessage(
      "Add nodes, groups or a provider to the group.",
    ),
    "uiConfigEmptyGroupMessage": MessageLookupByLibrary.simpleMessage(
      "The proxy group has no member source.",
    ),
    "uiConfigEncryptedInputAdvice": MessageLookupByLibrary.simpleMessage(
      "Keep the decryption key with the backup; structural checks need a decrypted candidate.",
    ),
    "uiConfigEncryptedInputMessage": MessageLookupByLibrary.simpleMessage(
      "This saved profile is encrypted and was not decrypted during review.",
    ),
    "uiConfigEntryMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "Provide a name, type and settings for this entry.",
    ),
    "uiConfigEntryMappingMessage": MessageLookupByLibrary.simpleMessage(
      "An entry must be a mapping.",
    ),
    "uiConfigGroupTypeUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Confirm that the installed Core supports this type.",
    ),
    "uiConfigGroupTypeUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "This proxy group type is not covered by local checks.",
    ),
    "uiConfigInputLimitAdvice": MessageLookupByLibrary.simpleMessage(
      "Split the configuration or reduce its size before review.",
    ),
    "uiConfigInputLimitMessage": MessageLookupByLibrary.simpleMessage(
      "The configuration exceeds the 16 MiB review limit.",
    ),
    "uiConfigIssuePosition": m124,
    "uiConfigLanWithoutAuthAdvice": MessageLookupByLibrary.simpleMessage(
      "Review the bind address and authentication settings.",
    ),
    "uiConfigLanWithoutAuthMessage": MessageLookupByLibrary.simpleMessage(
      "LAN access is enabled without proxy authentication.",
    ),
    "uiConfigListTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Replace the value with a YAML list or remove the optional field.",
    ),
    "uiConfigListTypeMessage": MessageLookupByLibrary.simpleMessage(
      "This field must be a list.",
    ),
    "uiConfigMappingTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Use named entries with their settings.",
    ),
    "uiConfigMappingTypeMessage": MessageLookupByLibrary.simpleMessage(
      "This field must be a mapping.",
    ),
    "uiConfigMissingProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Add the provider definition or remove this reference.",
    ),
    "uiConfigMissingProviderMessage": MessageLookupByLibrary.simpleMessage(
      "The referenced proxy provider is not defined.",
    ),
    "uiConfigMissingReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "Check the name spelling or add the missing target.",
    ),
    "uiConfigMissingReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "The referenced node or group is not defined.",
    ),
    "uiConfigMissingRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Add the rule provider definition or correct the reference.",
    ),
    "uiConfigMissingRuleProviderMessage": MessageLookupByLibrary.simpleMessage(
      "The referenced rule provider is not defined.",
    ),
    "uiConfigMissingSubRuleAdvice": MessageLookupByLibrary.simpleMessage(
      "Add the sub-rule definition or correct the reference.",
    ),
    "uiConfigMissingSubRuleMessage": MessageLookupByLibrary.simpleMessage(
      "The referenced sub-rule is not defined.",
    ),
    "uiConfigPortRangeAdvice": MessageLookupByLibrary.simpleMessage(
      "Set a valid endpoint port.",
    ),
    "uiConfigPortRangeMessage": MessageLookupByLibrary.simpleMessage(
      "The port must be an integer from 1 to 65535.",
    ),
    "uiConfigProviderMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "Provide a provider type and its source.",
    ),
    "uiConfigProviderMappingMessage": MessageLookupByLibrary.simpleMessage(
      "A provider must be a mapping.",
    ),
    "uiConfigProviderReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage(
          "Check the name and provider contents; the reference cannot yet be marked invalid.",
        ),
    "uiConfigProviderReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "This reference is absent locally and may come from a provider.",
        ),
    "uiConfigProviderUnloadedAdvice": MessageLookupByLibrary.simpleMessage(
      "Check the provider contents separately; this review does not download them.",
    ),
    "uiConfigProviderUnloadedMessage": MessageLookupByLibrary.simpleMessage(
      "Provider contents and runtime node expansion were not loaded.",
    ),
    "uiConfigReferenceCycleAdvice": MessageLookupByLibrary.simpleMessage(
      "Remove one of the references to break the cycle.",
    ),
    "uiConfigReferenceCycleMessage": MessageLookupByLibrary.simpleMessage(
      "Node, group or sub-rule references form a cycle.",
    ),
    "uiConfigReferenceTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Select an existing node, group or built-in policy.",
    ),
    "uiConfigReferenceTypeMessage": MessageLookupByLibrary.simpleMessage(
      "A policy reference must be non-empty text.",
    ),
    "uiConfigRelayProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Review the actual chain before use.",
    ),
    "uiConfigRelayProviderMessage": MessageLookupByLibrary.simpleMessage(
      "Provider updates may change the number and order of relay hops.",
    ),
    "uiConfigRemovedProxyTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Remove this node or replace it with a supported protocol. Standard WireGuard remains supported.",
    ),
    "uiConfigRemovedProxyTypeMessage": MessageLookupByLibrary.simpleMessage(
      "This proxy type was removed from Fluxora.",
    ),
    "uiConfigRequiredTextAdvice": MessageLookupByLibrary.simpleMessage(
      "Supply a non-empty text value.",
    ),
    "uiConfigRequiredTextMessage": MessageLookupByLibrary.simpleMessage(
      "A required text field is missing or empty.",
    ),
    "uiConfigReview": MessageLookupByLibrary.simpleMessage("Config review"),
    "uiConfigReviewSummary": m125,
    "uiConfigRootMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "Use a YAML mapping or a JSON object at the document root.",
    ),
    "uiConfigRootMappingMessage": MessageLookupByLibrary.simpleMessage(
      "The configuration root must be a mapping with text keys.",
    ),
    "uiConfigRuleActionUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Confirm Core support; no target was inferred for this rule.",
    ),
    "uiConfigRuleActionUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "The local parser does not recognize this rule action.",
    ),
    "uiConfigRuleAliasConflictAdvice": MessageLookupByLibrary.simpleMessage(
      "Keep one rules field so the rule source is unambiguous.",
    ),
    "uiConfigRuleAliasConflictMessage": MessageLookupByLibrary.simpleMessage(
      "Both legacy and current rule fields are present.",
    ),
    "uiConfigRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Provide the rule provider type, behavior and source.",
    ),
    "uiConfigRuleTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Provide a supported rule action, matching value and target.",
    ),
    "uiConfigRuleTypeMessage": MessageLookupByLibrary.simpleMessage(
      "A rule must be non-empty text.",
    ),
    "uiConfigRuleValueAdvice": MessageLookupByLibrary.simpleMessage(
      "Supply the domain, network, condition or provider required by this rule.",
    ),
    "uiConfigRuleValueMessage": MessageLookupByLibrary.simpleMessage(
      "The rule is missing its matching value.",
    ),
    "uiConfigRuntimeNotVerifiedAdvice": MessageLookupByLibrary.simpleMessage(
      "After explicitly applying the configuration, verify the actual Core and provider behavior.",
    ),
    "uiConfigRuntimeNotVerifiedMessage": MessageLookupByLibrary.simpleMessage(
      "Read-only preflight does not prove runtime success.",
    ),
    "uiConfigScriptNotExecutedAdvice": MessageLookupByLibrary.simpleMessage(
      "This candidate is partial; the final script output has not been verified.",
    ),
    "uiConfigScriptNotExecutedMessage": MessageLookupByLibrary.simpleMessage(
      "An active script was not executed during review.",
    ),
    "uiConfigScriptReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage(
          "Check the script output before confirming this reference.",
        ),
    "uiConfigScriptReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "The reference may be generated by an active script that was not run.",
        ),
    "uiConfigSelfReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "Remove the self-reference.",
    ),
    "uiConfigSelfReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "This policy references itself.",
    ),
    "uiConfigSubRuleListAdvice": MessageLookupByLibrary.simpleMessage(
      "Replace this value with a rule list.",
    ),
    "uiConfigSubRuleListMessage": MessageLookupByLibrary.simpleMessage(
      "A sub-rule must contain a list of rules.",
    ),
    "uiConfigSyntaxAdvice": MessageLookupByLibrary.simpleMessage(
      "Check indentation, quotes, brackets and duplicate mapping keys.",
    ),
    "uiConfigSyntaxMessage": MessageLookupByLibrary.simpleMessage(
      "The YAML or JSON document could not be parsed.",
    ),
    "uiConfigTlsVerificationDisabledAdvice":
        MessageLookupByLibrary.simpleMessage(
          "Enable certificate verification when the server supports it.",
        ),
    "uiConfigTlsVerificationDisabledMessage":
        MessageLookupByLibrary.simpleMessage(
          "TLS certificate verification is disabled.",
        ),
    "uiConfigUnsupportedDocumentAdvice": MessageLookupByLibrary.simpleMessage(
      "Use plain mappings, lists and scalar values without recursive aliases.",
    ),
    "uiConfigUnsupportedDocumentMessage": MessageLookupByLibrary.simpleMessage(
      "The document contains unsupported or recursive values.",
    ),
    "uiConfigurationQueued": MessageLookupByLibrary.simpleMessage(
      "Configuration queued",
    ),
    "uiConfirmRestore": MessageLookupByLibrary.simpleMessage("Confirm restore"),
    "uiConfirmingWritesLocalConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "Confirming writes local configuration.",
        ),
    "uiConnectOverThisNetworkWithoutAProxyHop":
        MessageLookupByLibrary.simpleMessage(
          "Connect over this network without a proxy hop",
        ),
    "uiConnectionActiveStatus": MessageLookupByLibrary.simpleMessage("Active"),
    "uiConnectionBasics": MessageLookupByLibrary.simpleMessage(
      "Connection basics",
    ),
    "uiConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "Connection closed",
    ),
    "uiConnectionPath": MessageLookupByLibrary.simpleMessage("Connection path"),
    "uiConnectionRouting": MessageLookupByLibrary.simpleMessage(
      "Connection & routing",
    ),
    "uiConnectionsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Connections unavailable",
    ),
    "uiControllerAccessWasDenied": MessageLookupByLibrary.simpleMessage(
      "Controller access was denied (403).",
    ),
    "uiControllerAuthenticationFailedCheckTheActiveControllerSecret":
        MessageLookupByLibrary.simpleMessage(
          "Controller authentication failed (401). Check the active controller secret.",
        ),
    "uiControllerAuthenticationFailedReconnectTheServiceAndRetry":
        MessageLookupByLibrary.simpleMessage(
          "Controller authentication failed. Reconnect the service and retry.",
        ),
    "uiCopyAllResults": MessageLookupByLibrary.simpleMessage(
      "Copy all results",
    ),
    "uiCoreDirectoryUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unable to prepare the core configuration directory.",
    ),
    "uiCoreRouting": MessageLookupByLibrary.simpleMessage("Core routing"),
    "uiCouldNotCopyTryAgain": MessageLookupByLibrary.simpleMessage(
      "Could not copy. Try again.",
    ),
    "uiCouldNotImportTheIcon": MessageLookupByLibrary.simpleMessage(
      "Could not import the icon",
    ),
    "uiCouldNotLoadQureIconSet": MessageLookupByLibrary.simpleMessage(
      "Could not load Qure icon set",
    ),
    "uiCouldNotLoadRulesRetry": MessageLookupByLibrary.simpleMessage(
      "Could not load rules · Retry",
    ),
    "uiCouldNotReachTheControllerCheckThatThe":
        MessageLookupByLibrary.simpleMessage(
          "Could not reach the controller. Check that the core is still running.",
        ),
    "uiCouldNotReadCoreHistoryCheckTheService":
        MessageLookupByLibrary.simpleMessage(
          "Could not read core history. Check the service and retry.",
        ),
    "uiCouldNotRemoveSet": MessageLookupByLibrary.simpleMessage(
      "Could not remove set",
    ),
    "uiCouldNotSavePleaseRetry": MessageLookupByLibrary.simpleMessage(
      "Could not save. Please retry.",
    ),
    "uiCouldNotUseTheImageOrSaveSettings": MessageLookupByLibrary.simpleMessage(
      "Could not use the image or save settings. Choose an image under 20 MB and check available storage.",
    ),
    "uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis":
        MessageLookupByLibrary.simpleMessage(
          "Counts traffic through Fluxora, including direct connections. This is not device-wide usage, carrier billing or subscription balance.\n\nApp shares use observed app traffic. Unidentified traffic stays unknown; shared identities are grouped. Pauses, unexpected exits and date changes can leave partial records.\n\nStored locally without destinations and excluded from configuration backups. Local daily records are kept for 13 months, hourly records for 45 days, and all-time totals are retained.",
        ),
    "uiCoverageAccuracy": MessageLookupByLibrary.simpleMessage(
      "Coverage & accuracy",
    ),
    "uiCreateApplicationRule": MessageLookupByLibrary.simpleMessage(
      "Create an application rule",
    ),
    "uiCropIcon": MessageLookupByLibrary.simpleMessage("Crop icon"),
    "uiCsv": MessageLookupByLibrary.simpleMessage("CSV"),
    "uiCurrentNodeNotInFilter": MessageLookupByLibrary.simpleMessage(
      "The current node is not in the filtered results.",
    ),
    "uiCurrentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "The current node is no longer available. Select another node.",
    ),
    "uiCurrentPeriod": MessageLookupByLibrary.simpleMessage("Current period"),
    "uiCurrentProfile": MessageLookupByLibrary.simpleMessage("Current profile"),
    "uiCustomIcon": MessageLookupByLibrary.simpleMessage("Custom icon"),
    "uiDNSIsDisabledInTheCurrentCoreConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "DNS is disabled in the current core configuration.",
        ),
    "uiDNSLookup": MessageLookupByLibrary.simpleMessage("DNS lookup"),
    "uiDNSOverride": MessageLookupByLibrary.simpleMessage("DNS override"),
    "uiDNSQuery": MessageLookupByLibrary.simpleMessage("DNS query"),
    "uiDNSRespondedWithNoRecordsOfThisType":
        MessageLookupByLibrary.simpleMessage(
          "DNS responded with no records of this type. Try IPv4, IPv6 or another record type.",
        ),
    "uiDNSResponseError": MessageLookupByLibrary.simpleMessage(
      "DNS response error",
    ),
    "uiDNSServer": MessageLookupByLibrary.simpleMessage("DNS server"),
    "uiDailyUsage": MessageLookupByLibrary.simpleMessage("Daily usage"),
    "uiDay": MessageLookupByLibrary.simpleMessage("Day"),
    "uiDaysThisMonth": MessageLookupByLibrary.simpleMessage("Days this month"),
    "uiDedicatedMonochromeFControlledByTraySettings":
        MessageLookupByLibrary.simpleMessage(
          "Dedicated monochrome F, controlled by tray settings.",
        ),
    "uiDefaultProfile": MessageLookupByLibrary.simpleMessage("Default profile"),
    "uiDefaultSize": MessageLookupByLibrary.simpleMessage("Default size"),
    "uiDepth": MessageLookupByLibrary.simpleMessage("Depth"),
    "uiDevelopmentPreview": MessageLookupByLibrary.simpleMessage(
      "Development preview",
    ),
    "uiDirectWARP": MessageLookupByLibrary.simpleMessage("Direct WARP"),
    "uiDisplayFilters": MessageLookupByLibrary.simpleMessage(
      "Display & filters",
    ),
    "uiDisplayIsLimitedTotalChanges": m126,
    "uiDisplayMaterial": MessageLookupByLibrary.simpleMessage(
      "Display & material",
    ),
    "uiDownloadShare": MessageLookupByLibrary.simpleMessage("Download share"),
    "uiDragToPreview": MessageLookupByLibrary.simpleMessage("Drag to preview"),
    "uiDuration": MessageLookupByLibrary.simpleMessage("Duration"),
    "uiEDNSOptions": MessageLookupByLibrary.simpleMessage("EDNS options"),
    "uiEditorDraft": MessageLookupByLibrary.simpleMessage("Editor draft"),
    "uiEnableAppRecording": MessageLookupByLibrary.simpleMessage(
      "Enable app recording",
    ),
    "uiEnableReminder": MessageLookupByLibrary.simpleMessage("Enable reminder"),
    "uiEnableToSeeUsageByApp": MessageLookupByLibrary.simpleMessage(
      "Enable to see usage by app",
    ),
    "uiEnableTrafficStatistics": MessageLookupByLibrary.simpleMessage(
      "Enable traffic statistics",
    ),
    "uiEnterAPositiveQuotaAStartDayFrom": MessageLookupByLibrary.simpleMessage(
      "Enter a positive quota, a start day from 1–31 and at least one threshold.",
    ),
    "uiEnterAUDPTCPDoHDoTOrDoQ": MessageLookupByLibrary.simpleMessage(
      "Enter a UDP, TCP, DoH, DoT or DoQ resolver, without credentials, query parameters or configuration fragments.",
    ),
    "uiEnterAValidDomainNameIncludingIDNOr":
        MessageLookupByLibrary.simpleMessage(
          "Enter a valid domain name, including IDN or Punycode.",
        ),
    "uiEnterAValidHTTPSURL": MessageLookupByLibrary.simpleMessage(
      "Enter a valid HTTP(S) URL",
    ),
    "uiEnterAValidPortOrPortRange": MessageLookupByLibrary.simpleMessage(
      "Enter a valid port or port range",
    ),
    "uiError": MessageLookupByLibrary.simpleMessage("Error"),
    "uiErrorAgeKeyGeneration": MessageLookupByLibrary.simpleMessage(
      "Could not generate the AGE key pair.",
    ),
    "uiErrorAndroidStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Android did not confirm that the VPN service stopped.",
    ),
    "uiErrorBackupAmbiguousEntry": MessageLookupByLibrary.simpleMessage(
      "The backup contains an ambiguous or unsupported ZIP entry.",
    ),
    "uiErrorBackupChecksum": MessageLookupByLibrary.simpleMessage(
      "A backup file failed its checksum check.",
    ),
    "uiErrorBackupContentsLimit": MessageLookupByLibrary.simpleMessage(
      "Backup contents exceed the supported size limit.",
    ),
    "uiErrorBackupDamaged": MessageLookupByLibrary.simpleMessage(
      "The backup is damaged or has an invalid structure.",
    ),
    "uiErrorBackupEmptyOrTooLarge": MessageLookupByLibrary.simpleMessage(
      "The backup is empty or exceeds 128 MiB.",
    ),
    "uiErrorBackupEntryCount": MessageLookupByLibrary.simpleMessage(
      "The backup contains an invalid number of entries.",
    ),
    "uiErrorBackupEntrySize": MessageLookupByLibrary.simpleMessage(
      "A backup entry exceeds its declared size.",
    ),
    "uiErrorBackupExpandedLimit": MessageLookupByLibrary.simpleMessage(
      "The expanded backup exceeds the supported size limits.",
    ),
    "uiErrorBackupIdentity": m127,
    "uiErrorBackupIncomplete": MessageLookupByLibrary.simpleMessage(
      "The backup is incomplete or contains invalid references. Nothing was restored.",
    ),
    "uiErrorBackupIntegrity": MessageLookupByLibrary.simpleMessage(
      "Backup integrity verification failed.",
    ),
    "uiErrorBackupInvalidScriptList": MessageLookupByLibrary.simpleMessage(
      "The backup script list is invalid.",
    ),
    "uiErrorBackupInvalidZipEntry": MessageLookupByLibrary.simpleMessage(
      "The backup contains an invalid ZIP entry.",
    ),
    "uiErrorBackupItemLimit": m128,
    "uiErrorBackupLimit": m129,
    "uiErrorBackupManifest": MessageLookupByLibrary.simpleMessage(
      "The backup manifest does not match its files.",
    ),
    "uiErrorBackupMetadata": m130,
    "uiErrorBackupMissingConfig": MessageLookupByLibrary.simpleMessage(
      "The backup is missing config.json.",
    ),
    "uiErrorBackupMultipleProfiles": MessageLookupByLibrary.simpleMessage(
      "A profile has more than one body.",
    ),
    "uiErrorBackupRequiredScript": MessageLookupByLibrary.simpleMessage(
      "A required script body is missing.",
    ),
    "uiErrorBackupSettingsObject": MessageLookupByLibrary.simpleMessage(
      "Backup settings must be a JSON object.",
    ),
    "uiErrorBackupUnsafePath": MessageLookupByLibrary.simpleMessage(
      "This backup contains an unsafe path.",
    ),
    "uiErrorBackupUnsupportedFormat": MessageLookupByLibrary.simpleMessage(
      "The backup format or schema version is not supported.",
    ),
    "uiErrorChangeLauncherIcon": MessageLookupByLibrary.simpleMessage(
      "Could not change the launcher icon.",
    ),
    "uiErrorCompressedResponse": MessageLookupByLibrary.simpleMessage(
      "The compressed response is invalid or incomplete.",
    ),
    "uiErrorControllerEndpoint": MessageLookupByLibrary.simpleMessage(
      "The local controller address is invalid. Check the controller settings.",
    ),
    "uiErrorCoreConfigNotApplied": MessageLookupByLibrary.simpleMessage(
      "The core configuration was not applied.",
    ),
    "uiErrorCoreConfigSetup": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm configuration setup.",
    ),
    "uiErrorCoreConfigUpdate": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm the configuration update.",
    ),
    "uiErrorCoreDestroyed": MessageLookupByLibrary.simpleMessage(
      "The core service has already been destroyed.",
    ),
    "uiErrorCoreGroupsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Core proxy groups are unavailable.",
    ),
    "uiErrorCoreInitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The core did not acknowledge initialization.",
    ),
    "uiErrorCoreListenerStop": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm listener shutdown.",
    ),
    "uiErrorCoreNodeSelection": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm node selection.",
    ),
    "uiErrorCoreReadyTimeout": m131,
    "uiErrorCoreStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The core did not confirm shutdown.",
    ),
    "uiErrorCoreSubscriptionRead": MessageLookupByLibrary.simpleMessage(
      "The core did not return the subscription configuration.",
    ),
    "uiErrorCoreSyncUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The core did not acknowledge state synchronization.",
    ),
    "uiErrorCoreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "The core transport is disconnected.",
    ),
    "uiErrorCoreTransportStopping": MessageLookupByLibrary.simpleMessage(
      "The core transport is shutting down.",
    ),
    "uiErrorDavAuthentication": MessageLookupByLibrary.simpleMessage(
      "Authentication failed. Check your username and password.",
    ),
    "uiErrorDavMissingBackup": MessageLookupByLibrary.simpleMessage(
      "The backup file was not found on the server.",
    ),
    "uiErrorDavNetwork": MessageLookupByLibrary.simpleMessage(
      "Network connection failed. Check your Internet connection and WebDAV server address.",
    ),
    "uiErrorDavOperation": m132,
    "uiErrorDavPermission": MessageLookupByLibrary.simpleMessage(
      "Access denied. Check your account permissions.",
    ),
    "uiErrorDavStorage": MessageLookupByLibrary.simpleMessage(
      "Server storage is full. Free up space on your WebDAV server.",
    ),
    "uiErrorDavStoreUnconfirmed": m133,
    "uiErrorDavTimeout": MessageLookupByLibrary.simpleMessage(
      "The operation timed out. Check your network connection or try again later.",
    ),
    "uiErrorDelayEmpty": MessageLookupByLibrary.simpleMessage(
      "The core returned an empty delay response.",
    ),
    "uiErrorIconCollectionCount": MessageLookupByLibrary.simpleMessage(
      "You can import up to 8 icon collections.",
    ),
    "uiErrorIconCollectionFormat": MessageLookupByLibrary.simpleMessage(
      "The icon collection needs a name and an icons list with name and url fields.",
    ),
    "uiErrorIconCollectionStorage": MessageLookupByLibrary.simpleMessage(
      "Resolve the saved icon collection error before importing another collection.",
    ),
    "uiErrorIconCollectionTooLarge": MessageLookupByLibrary.simpleMessage(
      "Icon collections must be 2 MiB or smaller.",
    ),
    "uiErrorIconCollectionTotal": MessageLookupByLibrary.simpleMessage(
      "Imported icon collections must total 8 MiB or less.",
    ),
    "uiErrorIconCount": MessageLookupByLibrary.simpleMessage(
      "An icon collection must contain 1–10,000 icons.",
    ),
    "uiErrorIconEntry": MessageLookupByLibrary.simpleMessage(
      "Each icon needs a valid name and an HTTP(S) URL.",
    ),
    "uiErrorIconUrl": MessageLookupByLibrary.simpleMessage(
      "Enter an HTTP or HTTPS URL without embedded credentials.",
    ),
    "uiErrorLauncherIconResponse": MessageLookupByLibrary.simpleMessage(
      "The system returned an invalid launcher icon response.",
    ),
    "uiErrorLegacyBackupMetadata": MessageLookupByLibrary.simpleMessage(
      "Legacy backup database metadata could not be read.",
    ),
    "uiErrorLegacyBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "The legacy backup is missing a required profile.",
    ),
    "uiErrorMacCoreAuthorization": m134,
    "uiErrorMrsNotCached": m135,
    "uiErrorNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "The local node overrides are invalid.",
    ),
    "uiErrorPreviousCoreRunning": MessageLookupByLibrary.simpleMessage(
      "The previous core instance has not been confirmed stopped. A new instance was not started.",
    ),
    "uiErrorPrivateDnsHostnameInvalid": MessageLookupByLibrary.simpleMessage(
      "Android Private DNS supplied an invalid hostname. Check the Private DNS setting and retry.",
    ),
    "uiErrorPrivateDnsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android Private DNS is unavailable. Reconnect the network and retry while keeping Private DNS enabled.",
    ),
    "uiErrorProfileYaml": MessageLookupByLibrary.simpleMessage(
      "The existing profile is not a valid YAML configuration. No nodes were saved.",
    ),
    "uiErrorProviderReadTimeout": MessageLookupByLibrary.simpleMessage(
      "Reading provider nodes timed out.",
    ),
    "uiErrorResponseEmpty": MessageLookupByLibrary.simpleMessage(
      "The server returned an empty response.",
    ),
    "uiErrorResponseTooLarge": MessageLookupByLibrary.simpleMessage(
      "The response exceeds the 64 MiB size limit.",
    ),
    "uiErrorRestoreFailed": MessageLookupByLibrary.simpleMessage(
      "Backup restore failed. Unverified technical details are hidden.",
    ),
    "uiErrorRestoreIconSettings": MessageLookupByLibrary.simpleMessage(
      "Could not restore the previous icon settings.",
    ),
    "uiErrorRestoreNotDirectory": MessageLookupByLibrary.simpleMessage(
      "The restore destination is not a directory.",
    ),
    "uiErrorRestoreOutsideRoot": MessageLookupByLibrary.simpleMessage(
      "The restore path leaves the data directory.",
    ),
    "uiErrorRestorePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "A reliable restore preview could not be prepared. Check the backup format and local storage.",
    ),
    "uiErrorRestorePreviewStale": MessageLookupByLibrary.simpleMessage(
      "Settings changed while the preview was open. Preview the backup again.",
    ),
    "uiErrorRestoreRedirectedPath": MessageLookupByLibrary.simpleMessage(
      "The restore destination contains a redirected path.",
    ),
    "uiErrorRestoreRollbackIncomplete": MessageLookupByLibrary.simpleMessage(
      "Restore failed and rollback could not finish. A recovery snapshot was kept in the data directory.",
    ),
    "uiErrorRestoreRolledBack": MessageLookupByLibrary.simpleMessage(
      "Restore failed. Previous files and settings were restored.",
    ),
    "uiErrorRestoreSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Restored settings could not be saved.",
    ),
    "uiErrorRestoreSnapshotLimit": MessageLookupByLibrary.simpleMessage(
      "The local restore snapshot exceeds 256 MiB.",
    ),
    "uiErrorRestoreSymbolicLink": MessageLookupByLibrary.simpleMessage(
      "The restore destination contains a symbolic link.",
    ),
    "uiErrorRollbackSaveFailed": MessageLookupByLibrary.simpleMessage(
      "The rollback state could not be saved.",
    ),
    "uiErrorSaveIconSettings": MessageLookupByLibrary.simpleMessage(
      "Could not save the icon settings.",
    ),
    "uiErrorSaveNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "Could not save the local node overrides. Please retry.",
    ),
    "uiErrorSpeedTestStartService": MessageLookupByLibrary.simpleMessage(
      "Start the service before running a speed test.",
    ),
    "uiErrorSpeedTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "The speed test is unavailable.",
    ),
    "uiErrorUpdateNotificationIcon": MessageLookupByLibrary.simpleMessage(
      "Could not update the notification icon.",
    ),
    "uiErrorWarpProbeTimeout": MessageLookupByLibrary.simpleMessage(
      "The WARP probe timed out.",
    ),
    "uiErrorWarpProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "The WARP probe is unavailable.",
    ),
    "uiErrorsFound": MessageLookupByLibrary.simpleMessage("Errors found"),
    "uiEstimatedBudgetReached": MessageLookupByLibrary.simpleMessage(
      "Estimated budget reached",
    ),
    "uiEstimatedDailyAverage": MessageLookupByLibrary.simpleMessage(
      "Estimated average per day",
    ),
    "uiEveryday": MessageLookupByLibrary.simpleMessage("Everyday"),
    "uiExactByteDetails": MessageLookupByLibrary.simpleMessage(
      "Exact byte details",
    ),
    "uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared":
        MessageLookupByLibrary.simpleMessage(
          "Excludes WARP accounts, helper credentials, runtime history, shared rule caches, geodata and system network state. External providers may still need network access.",
        ),
    "uiExclusionEmptyGroup": m136,
    "uiExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "Expand navigation",
    ),
    "uiExportBackup": MessageLookupByLibrary.simpleMessage("Export backup"),
    "uiExportIncompleteBackup": MessageLookupByLibrary.simpleMessage(
      "Export incomplete backup",
    ),
    "uiFallbackGroup": MessageLookupByLibrary.simpleMessage("Fallback group"),
    "uiFileIntegrityVerified": MessageLookupByLibrary.simpleMessage(
      "File integrity verified",
    ),
    "uiFilterDomains": MessageLookupByLibrary.simpleMessage("Filter domains"),
    "uiFluid": MessageLookupByLibrary.simpleMessage("Fluid"),
    "uiFluxoraProxyUsageOnThisDeviceReachedOf": m137,
    "uiFontSize": MessageLookupByLibrary.simpleMessage("Font size"),
    "uiFormattingOnly": MessageLookupByLibrary.simpleMessage("Formatting only"),
    "uiFreezeView": MessageLookupByLibrary.simpleMessage("Freeze view"),
    "uiFrostStrength": MessageLookupByLibrary.simpleMessage("Frost strength"),
    "uiFrostedGlass": MessageLookupByLibrary.simpleMessage("Frosted glass"),
    "uiGroupsMatchingCurrentDefinitions": MessageLookupByLibrary.simpleMessage(
      "Groups matching current definitions",
    ),
    "uiH": MessageLookupByLibrary.simpleMessage("h"),
    "uiHTTPSService": MessageLookupByLibrary.simpleMessage("HTTPS service"),
    "uiHaveFun": MessageLookupByLibrary.simpleMessage("Enjoy Fluxora"),
    "uiHighLatency": MessageLookupByLibrary.simpleMessage("High latency"),
    "uiHistory": MessageLookupByLibrary.simpleMessage("History"),
    "uiHistoryIsReadOnlyOfflineConnectTheService":
        MessageLookupByLibrary.simpleMessage(
          "History is read-only offline. Connect the service to change settings.",
        ),
    "uiHit": MessageLookupByLibrary.simpleMessage("Hit"),
    "uiHorizontalPosition": MessageLookupByLibrary.simpleMessage(
      "Horizontal position",
    ),
    "uiHourlyUsage": MessageLookupByLibrary.simpleMessage("Hourly usage"),
    "uiIConfirmExportingSecretsInPlaintext":
        MessageLookupByLibrary.simpleMessage(
          "I understand an unencrypted backup may expose credentials and passwords.",
        ),
    "uiIPInformation": MessageLookupByLibrary.simpleMessage("IP information"),
    "uiIPv4Address": MessageLookupByLibrary.simpleMessage("IPv4 address"),
    "uiIPv4IPv6UseSystemResolutionWithoutStartingThe":
        MessageLookupByLibrary.simpleMessage(
          "IPv4 / IPv6 use system resolution without starting the service. Other types require the core. System DNS, hosts or VPN may affect results.",
        ),
    "uiIPv6Address": MessageLookupByLibrary.simpleMessage("IPv6 address"),
    "uiIconImageInvalid": MessageLookupByLibrary.simpleMessage(
      "Choose a readable image under 2 MB",
    ),
    "uiIconLibrary": MessageLookupByLibrary.simpleMessage("Icon library"),
    "uiIconSetURL": MessageLookupByLibrary.simpleMessage("Icon set URL"),
    "uiIconSetsCouldNotBeRead": MessageLookupByLibrary.simpleMessage(
      "Icon sets could not be read",
    ),
    "uiIconSetsCouldNotBeReadSavedData": m138,
    "uiIconSettingFailed": MessageLookupByLibrary.simpleMessage(
      "Icon setting failed",
    ),
    "uiIdentifiedOnly": MessageLookupByLibrary.simpleMessage("Identified only"),
    "uiImportFile": MessageLookupByLibrary.simpleMessage("Import file"),
    "uiImportIconSetFromURL": MessageLookupByLibrary.simpleMessage(
      "Import icon set from URL",
    ),
    "uiImportImage": MessageLookupByLibrary.simpleMessage("Import image"),
    "uiImportURL": MessageLookupByLibrary.simpleMessage("Import URL"),
    "uiIncludedAndExcludedData": MessageLookupByLibrary.simpleMessage(
      "Included and excluded data",
    ),
    "uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches":
        MessageLookupByLibrary.simpleMessage(
          "Includes settings, profile bodies, downloaded proxy-provider caches, scripts, chain settings, node overrides and icon collections.",
        ),
    "uiIncompleteBackupOrInvalidConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "Incomplete backup or invalid configuration",
        ),
    "uiIncompleteRecordsQuotaAlertsAreSuppressed":
        MessageLookupByLibrary.simpleMessage(
          "Incomplete records; quota alerts are suppressed.",
        ),
    "uiInitiatorNotProvided": MessageLookupByLibrary.simpleMessage(
      "Initiator: not provided",
    ),
    "uiInterfaceMaterial": MessageLookupByLibrary.simpleMessage(
      "Interface material",
    ),
    "uiInvalidRegularExpression": MessageLookupByLibrary.simpleMessage(
      "Invalid regular expression",
    ),
    "uiIpSourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "No public IP service returned valid data.",
    ),
    "uiItems": MessageLookupByLibrary.simpleMessage("items"),
    "uiKeepsGlobalHistory": MessageLookupByLibrary.simpleMessage(
      "Keeps global history",
    ),
    "uiKeepsSessionCountersAndAppRecords": MessageLookupByLibrary.simpleMessage(
      "Keeps session counters and app records",
    ),
    "uiLastObservation": MessageLookupByLibrary.simpleMessage(
      "Last observation",
    ),
    "uiLastSaved": MessageLookupByLibrary.simpleMessage("Last saved"),
    "uiLatencyNotTested": MessageLookupByLibrary.simpleMessage(
      "Latency not tested",
    ),
    "uiLatencyTestFailed": MessageLookupByLibrary.simpleMessage(
      "Latency test failed",
    ),
    "uiLaunchAnimation": MessageLookupByLibrary.simpleMessage(
      "Launch animation",
    ),
    "uiLegacyBackupsFromOtherClientsImportProfilesOnly":
        MessageLookupByLibrary.simpleMessage(
          "Legacy backups from other clients import profiles only.",
        ),
    "uiLegacyFormatNoIntegrityManifest": MessageLookupByLibrary.simpleMessage(
      "Legacy format: no integrity manifest",
    ),
    "uiLensStrength": MessageLookupByLibrary.simpleMessage("Lens strength"),
    "uiLifetimeTraffic": MessageLookupByLibrary.simpleMessage(
      "Lifetime traffic",
    ),
    "uiLightIcon": MessageLookupByLibrary.simpleMessage("Light icon"),
    "uiLine": MessageLookupByLibrary.simpleMessage("line"),
    "uiLiquidGlass": MessageLookupByLibrary.simpleMessage("Liquid glass"),
    "uiLive": MessageLookupByLibrary.simpleMessage("Live"),
    "uiLiveSpeed": MessageLookupByLibrary.simpleMessage("Live speed"),
    "uiLoadingConfigurationOptions": MessageLookupByLibrary.simpleMessage(
      "Loading configuration options",
    ),
    "uiLoadingConnections": MessageLookupByLibrary.simpleMessage(
      "Loading connections…",
    ),
    "uiLocateCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Locate current node",
    ),
    "uiLockedResumeAutomaticSelection": MessageLookupByLibrary.simpleMessage(
      "Locked · resume automatic selection",
    ),
    "uiLockedTapAgainToResumeAutomaticSelection":
        MessageLookupByLibrary.simpleMessage(
          "Locked · tap again to resume automatic selection",
        ),
    "uiLookingUp": MessageLookupByLibrary.simpleMessage("Looking up…"),
    "uiLookup": MessageLookupByLibrary.simpleMessage("Lookup"),
    "uiLookupCancelled": MessageLookupByLibrary.simpleMessage(
      "Lookup cancelled.",
    ),
    "uiLookupComplete": MessageLookupByLibrary.simpleMessage("Lookup complete"),
    "uiMailServer": MessageLookupByLibrary.simpleMessage("Mail server"),
    "uiManualLockResumeAutomatic": MessageLookupByLibrary.simpleMessage(
      "Manual lock · resume automatic",
    ),
    "uiMatchIconByName": MessageLookupByLibrary.simpleMessage(
      "Match icon by name",
    ),
    "uiMatchedRule": MessageLookupByLibrary.simpleMessage("Matched rule"),
    "uiMilliseconds": m139,
    "uiMiss": MessageLookupByLibrary.simpleMessage("Miss"),
    "uiMissingOrInvalidContentsBlockRestore":
        MessageLookupByLibrary.simpleMessage(
          "Missing or invalid contents block restore.",
        ),
    "uiMonochromeFTintedByTheSystem": MessageLookupByLibrary.simpleMessage(
      "Monochrome F, tinted by the system.",
    ),
    "uiMonth": MessageLookupByLibrary.simpleMessage("Month"),
    "uiMonthlyHistory": MessageLookupByLibrary.simpleMessage("Monthly history"),
    "uiMonthlyStartDay": MessageLookupByLibrary.simpleMessage(
      "Monthly start day (1–31)",
    ),
    "uiMoreDifferences": m140,
    "uiMoreIssues": m141,
    "uiMoreProfiles": m142,
    "uiMotion": MessageLookupByLibrary.simpleMessage("Motion"),
    "uiMotionIntensity": MessageLookupByLibrary.simpleMessage(
      "Motion intensity",
    ),
    "uiMtuRange": MessageLookupByLibrary.simpleMessage(
      "MTU must be between 1280 and 65535",
    ),
    "uiNTPOverride": MessageLookupByLibrary.simpleMessage("NTP override"),
    "uiNXDOMAINTheDomainDoesNotExist": MessageLookupByLibrary.simpleMessage(
      "NXDOMAIN · The domain does not exist.",
    ),
    "uiNameNotFound": MessageLookupByLibrary.simpleMessage("Name not found"),
    "uiNetworkCellular": MessageLookupByLibrary.simpleMessage("Cellular"),
    "uiNetworkEthernet": MessageLookupByLibrary.simpleMessage("Ethernet"),
    "uiNetworkFixFailed": m143,
    "uiNextPage": MessageLookupByLibrary.simpleMessage("Next page"),
    "uiNextPeriod": MessageLookupByLibrary.simpleMessage("Next period"),
    "uiNoAppRecords": MessageLookupByLibrary.simpleMessage("No app records"),
    "uiNoConfirmedErrors": MessageLookupByLibrary.simpleMessage(
      "No confirmed errors",
    ),
    "uiNoDestinationsSavedHistoryIsKeptWhenOff":
        MessageLookupByLibrary.simpleMessage(
          "No destinations saved. History is kept when off.",
        ),
    "uiNoIconsFound": MessageLookupByLibrary.simpleMessage("No icons found"),
    "uiNoLiveTraffic": MessageLookupByLibrary.simpleMessage("No live traffic"),
    "uiNoMatchingObservedConnections": MessageLookupByLibrary.simpleMessage(
      "No matching observed connections",
    ),
    "uiNoMatchingRecords": MessageLookupByLibrary.simpleMessage(
      "No matching records.",
    ),
    "uiNoNamedProviderUsesProfileDNSAndroidManages":
        MessageLookupByLibrary.simpleMessage(
          "No named provider. Uses profile DNS; Android manages automatic mode.",
        ),
    "uiNoRecords": MessageLookupByLibrary.simpleMessage("No records"),
    "uiNoRecordsOfThisType": MessageLookupByLibrary.simpleMessage(
      "No records of this type",
    ),
    "uiNoRecordsYet": MessageLookupByLibrary.simpleMessage("No records yet"),
    "uiNoRecordsYetStartRecordingThenBrowseNormally":
        MessageLookupByLibrary.simpleMessage(
          "No records yet. Start recording, then browse normally.",
        ),
    "uiNoSettings": MessageLookupByLibrary.simpleMessage(
      "No settings available",
    ),
    "uiNoTrendRecorded": MessageLookupByLibrary.simpleMessage(
      "No trend recorded",
    ),
    "uiNode": m144,
    "uiNodePath": MessageLookupByLibrary.simpleMessage("Path"),
    "uiNodesAndProviders": MessageLookupByLibrary.simpleMessage(
      "Nodes and providers",
    ),
    "uiNotAvailableFromOS": MessageLookupByLibrary.simpleMessage(
      "Not available from OS",
    ),
    "uiNotCached": MessageLookupByLibrary.simpleMessage("Not cached"),
    "uiNotProvided": MessageLookupByLibrary.simpleMessage("Not provided"),
    "uiNotRecorded": MessageLookupByLibrary.simpleMessage("Not recorded"),
    "uiNotificationSmallIcon": MessageLookupByLibrary.simpleMessage(
      "Notification small icon",
    ),
    "uiNotifiedThisCycle": MessageLookupByLibrary.simpleMessage(
      "Notified this cycle",
    ),
    "uiNow": MessageLookupByLibrary.simpleMessage("Now"),
    "uiObservedPath": MessageLookupByLibrary.simpleMessage("Observed path"),
    "uiObservedTerminal": m145,
    "uiOffLiveSpeedIsUnaffected": MessageLookupByLibrary.simpleMessage(
      "Off · live speed is unaffected",
    ),
    "uiOffThisDeviceOnly": MessageLookupByLibrary.simpleMessage(
      "Off · this device only",
    ),
    "uiOfflineHistory": MessageLookupByLibrary.simpleMessage("Offline history"),
    "uiOmitSecretsAndSubscriptionURLs": MessageLookupByLibrary.simpleMessage(
      "Omit secrets and subscription URLs",
    ),
    "uiOnlyAppAttributionIsClearedGlobalHistoryIs":
        MessageLookupByLibrary.simpleMessage(
          "Only app attribution is cleared. Global history is kept.",
        ),
    "uiOnlyFluxoraProxyTrafficOnThisDeviceNot":
        MessageLookupByLibrary.simpleMessage(
          "Only Fluxora proxy traffic on this device. Not a carrier plan or subscription balance.",
        ),
    "uiOnlyFormattingCommentsOrMappingKeyOrderChanged":
        MessageLookupByLibrary.simpleMessage(
          "Only formatting, comments or mapping key order changed; parsed content is identical.",
        ),
    "uiOnlyThisAppSHistoryAndSessionCounters":
        MessageLookupByLibrary.simpleMessage(
          "Only this app’s history and session counters are cleared. Global history is kept.",
        ),
    "uiOrderMayAffectBehavior": MessageLookupByLibrary.simpleMessage(
      " · Order may affect behavior",
    ),
    "uiOtherRules": MessageLookupByLibrary.simpleMessage("Other rules"),
    "uiOtherSettings": MessageLookupByLibrary.simpleMessage("Other settings"),
    "uiOverrideCandidatePartial": MessageLookupByLibrary.simpleMessage(
      "Override candidate (partial)",
    ),
    "uiPREPreview": MessageLookupByLibrary.simpleMessage("PRE · Preview"),
    "uiPaddingBytes": m146,
    "uiPageBackground": MessageLookupByLibrary.simpleMessage("Page background"),
    "uiPagePreview": MessageLookupByLibrary.simpleMessage("Page preview"),
    "uiPartial": MessageLookupByLibrary.simpleMessage(" · Partial"),
    "uiPartialRecordsObservedTrafficOnly": MessageLookupByLibrary.simpleMessage(
      "Partial records: observed traffic only",
    ),
    "uiPathUnavailable": MessageLookupByLibrary.simpleMessage(
      "Path unavailable",
    ),
    "uiPause": MessageLookupByLibrary.simpleMessage("Pause"),
    "uiPeakDay": MessageLookupByLibrary.simpleMessage("Peak day"),
    "uiPeakHour": MessageLookupByLibrary.simpleMessage("Peak hour"),
    "uiPeakMonth": MessageLookupByLibrary.simpleMessage("Peak month"),
    "uiPerRecordedDay": MessageLookupByLibrary.simpleMessage(
      "Per recorded day",
    ),
    "uiPerRecordedHour": MessageLookupByLibrary.simpleMessage(
      "Per recorded hour",
    ),
    "uiPerRecordedMonth": MessageLookupByLibrary.simpleMessage(
      "Per recorded month",
    ),
    "uiPerSecond": MessageLookupByLibrary.simpleMessage("per second"),
    "uiPeriodChange": MessageLookupByLibrary.simpleMessage("Period change"),
    "uiPreflightFindings": m147,
    "uiPreviewLaunch": MessageLookupByLibrary.simpleMessage("Preview launch"),
    "uiPreviewOnlyNotApplied": MessageLookupByLibrary.simpleMessage(
      "Preview only · not applied",
    ),
    "uiPreviewOnlyNothingApplied": MessageLookupByLibrary.simpleMessage(
      "Preview only — nothing applied",
    ),
    "uiPreviewRestore": MessageLookupByLibrary.simpleMessage("Preview restore"),
    "uiPreviewShortenedCopyTheFullResultsToInspect":
        MessageLookupByLibrary.simpleMessage(
          "Preview shortened. Copy the full results to inspect.",
        ),
    "uiPreviousPage": MessageLookupByLibrary.simpleMessage("Previous page"),
    "uiPreviousPeriod": MessageLookupByLibrary.simpleMessage("Previous period"),
    "uiPriorityFailed": m148,
    "uiPrivateDnsRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Private DNS could not be updated. Reconnect and try again; keep Private DNS enabled.",
    ),
    "uiPrivateNetwork": MessageLookupByLibrary.simpleMessage(
      "LAN / Private network",
    ),
    "uiProbeResponded": MessageLookupByLibrary.simpleMessage("Probe responded"),
    "uiProcessPath": MessageLookupByLibrary.simpleMessage("Process path"),
    "uiProcessRuleScope": MessageLookupByLibrary.simpleMessage(
      "Core matches this path without regard to case or UID; other matching processes may also be affected.",
    ),
    "uiProcessingBackupOperation": MessageLookupByLibrary.simpleMessage(
      "Processing backup operation",
    ),
    "uiProfilesScripts": m149,
    "uiProtocolDetails": MessageLookupByLibrary.simpleMessage(
      "Protocol details",
    ),
    "uiProviderInvalid": MessageLookupByLibrary.simpleMessage(
      "Invalid proxy provider configuration",
    ),
    "uiProviderNodeAmbiguous": m150,
    "uiProviderNodeCycle": m151,
    "uiProviderNodeMissing": m152,
    "uiProxyService": MessageLookupByLibrary.simpleMessage("Proxy service"),
    "uiProxyUsageReminder": MessageLookupByLibrary.simpleMessage(
      "Proxy usage reminder",
    ),
    "uiQuery": MessageLookupByLibrary.simpleMessage("Query"),
    "uiQueryDetails": MessageLookupByLibrary.simpleMessage("Query details"),
    "uiQuerySentToGoogle": MessageLookupByLibrary.simpleMessage(
      "Query sent to Google",
    ),
    "uiQueryThisDomain": MessageLookupByLibrary.simpleMessage(
      "Query this domain",
    ),
    "uiQuickSettings": MessageLookupByLibrary.simpleMessage("Quick Settings"),
    "uiQuickStartFailed": m153,
    "uiREFUSEDTheDNSServerRefusedTheQuery":
        MessageLookupByLibrary.simpleMessage(
          "REFUSED · The DNS server refused the query.",
        ),
    "uiReading": MessageLookupByLibrary.simpleMessage("Reading"),
    "uiReadingSystemSettings": MessageLookupByLibrary.simpleMessage(
      "Reading system settings…",
    ),
    "uiRecordAppTraffic": MessageLookupByLibrary.simpleMessage(
      "Record app traffic",
    ),
    "uiRecordType": MessageLookupByLibrary.simpleMessage("Record type"),
    "uiRecorded": MessageLookupByLibrary.simpleMessage("Recorded"),
    "uiRecordedByCoreForThisConnectionNotA":
        MessageLookupByLibrary.simpleMessage(
          "Recorded by Core for this connection; not a full physical route or public egress.",
        ),
    "uiRecording": MessageLookupByLibrary.simpleMessage("Recording"),
    "uiRecordingPaused": MessageLookupByLibrary.simpleMessage(
      "Recording paused",
    ),
    "uiRecordingSince": MessageLookupByLibrary.simpleMessage("Recording since"),
    "uiRecordsFound": m154,
    "uiRecordsUntilPausedOrTheCoreStopsKeeps":
        MessageLookupByLibrary.simpleMessage(
          "Records until paused or the core stops. Keeps up to 300 core DNS requests for 10 minutes in memory. Active lookups and apps’ own encrypted DNS are excluded.",
        ),
    "uiReducedEffects": MessageLookupByLibrary.simpleMessage("Reduced effects"),
    "uiRefreshFailedShowingTheLastSnapshot":
        MessageLookupByLibrary.simpleMessage(
          "Refresh failed. Showing the last snapshot.",
        ),
    "uiRefused": MessageLookupByLibrary.simpleMessage("Refused"),
    "uiRegularExpression": MessageLookupByLibrary.simpleMessage(
      "Regular expression",
    ),
    "uiRejectTarget": MessageLookupByLibrary.simpleMessage("Reject"),
    "uiReminderQuotaGiB": MessageLookupByLibrary.simpleMessage(
      "Reminder quota (GiB)",
    ),
    "uiReminderSettingsCouldNotBeReadOrSaved":
        MessageLookupByLibrary.simpleMessage(
          "Reminder settings could not be read or saved. Retry.",
        ),
    "uiRemoveCurrentSet": MessageLookupByLibrary.simpleMessage(
      "Remove current set",
    ),
    "uiRemoveIconFailed": MessageLookupByLibrary.simpleMessage(
      "Could not remove the icon",
    ),
    "uiReordered": MessageLookupByLibrary.simpleMessage("Reordered"),
    "uiReplaceImage": MessageLookupByLibrary.simpleMessage("Replace image"),
    "uiRequestCancelled": MessageLookupByLibrary.simpleMessage(
      "Request cancelled",
    ),
    "uiRequired": MessageLookupByLibrary.simpleMessage("Required"),
    "uiResetBackground": MessageLookupByLibrary.simpleMessage(
      "Reset background",
    ),
    "uiResetLocalReminder": MessageLookupByLibrary.simpleMessage(
      "Reset local reminder",
    ),
    "uiResetSession": MessageLookupByLibrary.simpleMessage("Reset session"),
    "uiResolutionFailed": MessageLookupByLibrary.simpleMessage(
      "Resolution failed",
    ),
    "uiResolutionInspection": MessageLookupByLibrary.simpleMessage(
      "Resolution & inspection",
    ),
    "uiResolutionTimedOut": MessageLookupByLibrary.simpleMessage(
      "Resolution timed out",
    ),
    "uiResolved": MessageLookupByLibrary.simpleMessage("Resolved"),
    "uiResolvedRecords": MessageLookupByLibrary.simpleMessage(
      "Resolved records",
    ),
    "uiResolver": MessageLookupByLibrary.simpleMessage("Resolver"),
    "uiResponseCodeAuthorityAndEDNSOptions":
        MessageLookupByLibrary.simpleMessage(
          "Response code, authority and EDNS options",
        ),
    "uiRestorePreview": MessageLookupByLibrary.simpleMessage("Restore preview"),
    "uiResult": MessageLookupByLibrary.simpleMessage("Result"),
    "uiResumeUpdates": MessageLookupByLibrary.simpleMessage("Resume updates"),
    "uiRetryReadingSystemIcon": MessageLookupByLibrary.simpleMessage(
      "Retry reading system icon",
    ),
    "uiReuseConnections": MessageLookupByLibrary.simpleMessage(
      "Reuse connections",
    ),
    "uiReviewingConfiguration": MessageLookupByLibrary.simpleMessage(
      "Reviewing configuration",
    ),
    "uiRoutingModeChanged": MessageLookupByLibrary.simpleMessage(
      "The routing mode changed. Reopen the switch card.",
    ),
    "uiRoutingTools": MessageLookupByLibrary.simpleMessage("Routing tools"),
    "uiRuleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Rule unavailable",
    ),
    "uiRulesAndProviders": MessageLookupByLibrary.simpleMessage(
      "Rules & providers",
    ),
    "uiSAgo": MessageLookupByLibrary.simpleMessage("60s ago"),
    "uiSaveInAppIcon": MessageLookupByLibrary.simpleMessage("Save in-app icon"),
    "uiSavedColours": MessageLookupByLibrary.simpleMessage("Saved colours"),
    "uiSavedLocallyHistoryIsKeptWhenOff": MessageLookupByLibrary.simpleMessage(
      "Saved locally. History is kept when off.",
    ),
    "uiSavedRaw": MessageLookupByLibrary.simpleMessage("Saved raw"),
    "uiSavedRawConfigurationEditorDraftOverridesAndRuntime":
        MessageLookupByLibrary.simpleMessage(
          "Saved raw configuration → editor draft. Overrides and runtime validation have not run.",
        ),
    "uiSavedRawConfigurationLocalOverrideCandidateIncludesNode":
        MessageLookupByLibrary.simpleMessage(
          "Saved raw configuration → local override candidate. Includes node, rule and enabled DNS overrides; scripts, aggregation and platform patches have not run.",
        ),
    "uiSavesTheInAppIconDynamicInstalledApp":
        MessageLookupByLibrary.simpleMessage(
          "Saves the in-app icon. Dynamic installed app icons are unavailable on this platform.",
        ),
    "uiScanForUpToSecondsCancelAnytimeOnly":
        MessageLookupByLibrary.simpleMessage(
          "Scan for up to 90 seconds. Cancel anytime. Only verified WARP exits are shown.",
        ),
    "uiScanUnsupported": MessageLookupByLibrary.simpleMessage(
      "Scanning is not supported on this device.",
    ),
    "uiSchema": MessageLookupByLibrary.simpleMessage("Schema"),
    "uiScriptContentMissing": m155,
    "uiScriptExcerpt": m156,
    "uiSearchAppNameOrID": MessageLookupByLibrary.simpleMessage(
      "Search app name or ID",
    ),
    "uiSearchIcons": MessageLookupByLibrary.simpleMessage("Search icons"),
    "uiSecretChangedHidden": MessageLookupByLibrary.simpleMessage(
      " · Secret changed (hidden)",
    ),
    "uiSecretChangedValuesAreHidden": MessageLookupByLibrary.simpleMessage(
      "Secret changed; values are hidden.",
    ),
    "uiSelectThisProfileToTestLatency": MessageLookupByLibrary.simpleMessage(
      "Select this profile to test latency",
    ),
    "uiSelectedConfirmedByCore": MessageLookupByLibrary.simpleMessage(
      "Selected · confirmed by Core",
    ),
    "uiSelectedNotConfirmedByARunningCore":
        MessageLookupByLibrary.simpleMessage(
          "Selected · not confirmed by a running Core",
        ),
    "uiService": MessageLookupByLibrary.simpleMessage("Service"),
    "uiServiceIcons": MessageLookupByLibrary.simpleMessage("Service icons"),
    "uiServiceLocation": MessageLookupByLibrary.simpleMessage(
      "Service location",
    ),
    "uiSession": MessageLookupByLibrary.simpleMessage("Session"),
    "uiSessionAppUsage": MessageLookupByLibrary.simpleMessage(
      "Session app usage",
    ),
    "uiSessionTotal": MessageLookupByLibrary.simpleMessage("Session · total"),
    "uiSessionTotal2": MessageLookupByLibrary.simpleMessage("Session total"),
    "uiSettingsAndReferences": MessageLookupByLibrary.simpleMessage(
      "Settings and references",
    ),
    "uiSettingsCouldNotBeSavedPleaseRetry":
        MessageLookupByLibrary.simpleMessage(
          "Settings could not be saved. Please retry.",
        ),
    "uiShareOfObservedAppTraffic": MessageLookupByLibrary.simpleMessage(
      "Share of observed app traffic",
    ),
    "uiShared": MessageLookupByLibrary.simpleMessage("Shared"),
    "uiSharedAcrossHomeProxiesProfilesAndSettings":
        MessageLookupByLibrary.simpleMessage(
          "Shared across Home, Proxies, Profiles and Settings",
        ),
    "uiSharedUIDRecordedAsAGroupIndividualApps":
        MessageLookupByLibrary.simpleMessage(
          "Shared UID recorded as a group; individual apps and current installation are not verified.",
        ),
    "uiShowMore": MessageLookupByLibrary.simpleMessage("Show more"),
    "uiShowMore2": m157,
    "uiShowSelectedNodeInNotification": MessageLookupByLibrary.simpleMessage(
      "Show selected node in notification",
    ),
    "uiShowSubscriptionInNotification": MessageLookupByLibrary.simpleMessage(
      "Show subscription in notification",
    ),
    "uiShowingTheFirstFindings": MessageLookupByLibrary.simpleMessage(
      "Showing the first 20 findings.",
    ),
    "uiShownInAboutThemePreviewsAndTheDesktop":
        MessageLookupByLibrary.simpleMessage(
          "Shown in About, theme previews and the desktop sidebar.",
        ),
    "uiShownInTheAppAndAvailableAsA": MessageLookupByLibrary.simpleMessage(
      "Shown in the app and available as a home screen shortcut.",
    ),
    "uiSince": MessageLookupByLibrary.simpleMessage("Since"),
    "uiSnellV6Mode": MessageLookupByLibrary.simpleMessage("Snell v6 mode"),
    "uiSnellV6PSKMustBeBytes": MessageLookupByLibrary.simpleMessage(
      "Snell v6 PSK must be 12–255 bytes",
    ),
    "uiSomeSubscriptionSourcesHaveNoNodesYet":
        MessageLookupByLibrary.simpleMessage(
          "Some subscription sources have no nodes yet",
        ),
    "uiSourceAndLicense": MessageLookupByLibrary.simpleMessage(
      "Source and license",
    ),
    "uiSources": MessageLookupByLibrary.simpleMessage("3 sources"),
    "uiSpeedTest": MessageLookupByLibrary.simpleMessage("Speed test"),
    "uiSpeedTestUnanswered": MessageLookupByLibrary.simpleMessage(
      "The core did not respond to the speed test.",
    ),
    "uiSpeedTrend": MessageLookupByLibrary.simpleMessage("Speed trend"),
    "uiStartRecording": MessageLookupByLibrary.simpleMessage("Start recording"),
    "uiStartTheServiceBeforeRecording": MessageLookupByLibrary.simpleMessage(
      "Start the service before recording.",
    ),
    "uiStartsANewSessionDisplayBaselineHistoryAnd":
        MessageLookupByLibrary.simpleMessage(
          "Starts a new session display baseline. History and your connection are kept.",
        ),
    "uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease":
        MessageLookupByLibrary.simpleMessage(
          "Statistics are unavailable or only partly recovered. Please retry.",
        ),
    "uiStatisticsOptions": MessageLookupByLibrary.simpleMessage(
      "Statistics options",
    ),
    "uiStatisticsUnavailableShowingSavedRecords":
        MessageLookupByLibrary.simpleMessage(
          "Statistics unavailable. Showing saved records.",
        ),
    "uiStatusUnknown": MessageLookupByLibrary.simpleMessage("Status unknown"),
    "uiSuccessful": MessageLookupByLibrary.simpleMessage("Successful"),
    "uiSupportAbout": MessageLookupByLibrary.simpleMessage("Support & about"),
    "uiSwipeUpToHideDownToShow": MessageLookupByLibrary.simpleMessage(
      "Swipe up to hide, down to show",
    ),
    "uiTerminalNodeUnknown": MessageLookupByLibrary.simpleMessage(
      "Terminal node unknown",
    ),
    "uiTestingLatency": MessageLookupByLibrary.simpleMessage("Testing latency"),
    "uiTextRecord": MessageLookupByLibrary.simpleMessage("Text record"),
    "uiTheControllerReturnedAnInvalidDNSResponse":
        MessageLookupByLibrary.simpleMessage(
          "The controller returned an invalid DNS response.",
        ),
    "uiTheCoreCouldNotCompleteTheLookupCheck":
        MessageLookupByLibrary.simpleMessage(
          "The core could not complete the lookup. Check the DNS configuration and retry.",
        ),
    "uiTheCoreIsUnavailableLookUpIPv4IPv6":
        MessageLookupByLibrary.simpleMessage(
          "The core is unavailable. Look up IPv4 / IPv6 addresses with the system resolver, or start the service for core results.",
        ),
    "uiTheDNSServerFailedToResolveTheName":
        MessageLookupByLibrary.simpleMessage(
          "The DNS server failed to resolve the name (SERVFAIL). Compare with another resolver.",
        ),
    "uiTheDisplayLimitWasReachedChecksStillCovered":
        MessageLookupByLibrary.simpleMessage(
          "The display limit was reached; checks still covered the full configuration.",
        ),
    "uiTheLauncherDeclinedTheShortcutRequest":
        MessageLookupByLibrary.simpleMessage(
          "The launcher declined the shortcut request",
        ),
    "uiTheLocalControllerIsUnavailableOrItsActive":
        MessageLookupByLibrary.simpleMessage(
          "The local controller is unavailable or its active endpoint and credentials are not ready.",
        ),
    "uiTheLookupTimedOutRetryOrCheckThe": MessageLookupByLibrary.simpleMessage(
      "The lookup timed out. Retry or check the current DNS configuration.",
    ),
    "uiTheOperationDidNotFinishCheckTheFile":
        MessageLookupByLibrary.simpleMessage(
          "The operation did not finish. Check the file and storage permissions, then retry.",
        ),
    "uiTheRequestTimedOutRecordingStatusIsUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "The request timed out. Recording status is unavailable; retry.",
        ),
    "uiTheResponseHasTheTCFlagAnswersMay": MessageLookupByLibrary.simpleMessage(
      "The response has the TC flag; answers may be incomplete.",
    ),
    "uiTheSourceIsTheAggregateBaseSubscriptionThe":
        MessageLookupByLibrary.simpleMessage(
          "The source is the aggregate base subscription; the complete aggregate output is unknown.",
        ),
    "uiTheSystemCouldNotResolveThisAddressCheck":
        MessageLookupByLibrary.simpleMessage(
          "The system could not resolve this address. Check the network, try another address type, or start the service to compare DNS resolvers.",
        ),
    "uiThisCoreDoesNotProvideTheDNSQuery": MessageLookupByLibrary.simpleMessage(
      "This core does not provide the DNS query API.",
    ),
    "uiThisCoreDoesNotSupportThisRecordType":
        MessageLookupByLibrary.simpleMessage(
          "This core does not support this record type.",
        ),
    "uiTimeNewestFirst": MessageLookupByLibrary.simpleMessage(
      "Time: newest first",
    ),
    "uiTimeOldestFirst": MessageLookupByLibrary.simpleMessage(
      "Time: oldest first",
    ),
    "uiToolsResources": MessageLookupByLibrary.simpleMessage(
      "Tools & resources",
    ),
    "uiTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "uiTraffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "uiTrafficSettings": MessageLookupByLibrary.simpleMessage(
      "Traffic settings",
    ),
    "uiTrafficTrend": MessageLookupByLibrary.simpleMessage("Traffic trend"),
    "uiTrafficTrendUseLeftAndRightArrowsTo":
        MessageLookupByLibrary.simpleMessage(
          "Traffic trend. Use left and right arrows to select.",
        ),
    "uiTrayIcon": MessageLookupByLibrary.simpleMessage("Tray icon"),
    "uiType": MessageLookupByLibrary.simpleMessage("Type"),
    "uiUnableToLoadOptions": MessageLookupByLibrary.simpleMessage(
      "Unable to load options",
    ),
    "uiUnableToStartTheProbeCheckThatThe": MessageLookupByLibrary.simpleMessage(
      "Unable to start the probe. Check that the service is running and the network is available.",
    ),
    "uiUnassignedDateAllTime": MessageLookupByLibrary.simpleMessage(
      "Unassigned date (all time)",
    ),
    "uiUnavailableCheckTheNetworkAndTapToRetry":
        MessageLookupByLibrary.simpleMessage(
          "Unavailable. Check the network and tap to retry.",
        ),
    "uiUnidentifiedTrafficIsNotAssignedToOtherApps":
        MessageLookupByLibrary.simpleMessage(
          "Unidentified traffic is not assigned to other apps.",
        ),
    "uiUnknownHelperError": MessageLookupByLibrary.simpleMessage(
      "Unknown helper error",
    ),
    "uiUnknownSource": MessageLookupByLibrary.simpleMessage("Unknown source"),
    "uiUnlimitedTraffic": MessageLookupByLibrary.simpleMessage("Unlimited"),
    "uiUnofficialQureStyleSVGSetByAaANDkkReference":
        MessageLookupByLibrary.simpleMessage(
          "Unofficial Qure Style SVG set by aaANDkk. Reference/redrawn icons are for learning, not commercial use; third-party assets retain their own licenses.",
        ),
    "uiUnshaped": MessageLookupByLibrary.simpleMessage("Unshaped"),
    "uiUpdateTheCoreToAVersionThatSupports":
        MessageLookupByLibrary.simpleMessage(
          "Update the core to a version that supports DNS history.",
        ),
    "uiUpdating": MessageLookupByLibrary.simpleMessage("Updating"),
    "uiUpstreamDNSNotProvided": MessageLookupByLibrary.simpleMessage(
      "Upstream DNS: not provided",
    ),
    "uiUrlTestGroup": MessageLookupByLibrary.simpleMessage(
      "Automatic latency selection",
    ),
    "uiUsageAnalysis": MessageLookupByLibrary.simpleMessage("Usage analysis"),
    "uiUseAutomaticMatch": MessageLookupByLibrary.simpleMessage(
      "Use automatic match",
    ),
    "uiUseGroup": m158,
    "uiUsePreset": MessageLookupByLibrary.simpleMessage("Use preset"),
    "uiUseSystemAddressLookup": MessageLookupByLibrary.simpleMessage(
      "Use system address lookup",
    ),
    "uiUsesTheCoreDNSCacheAndPoliciesSee": MessageLookupByLibrary.simpleMessage(
      "Uses the core DNS cache and policies. See History for Fake-IP replies.",
    ),
    "uiUsesTheLastDayOfShorterMonthsCalendar":
        MessageLookupByLibrary.simpleMessage(
          "Uses the last day of shorter months. Calendar-month statistics stay unchanged.",
        ),
    "uiUsesThisResolverForOneLookupWithoutChanging":
        MessageLookupByLibrary.simpleMessage(
          "Uses this resolver for one lookup without changing the profile. Requires the core service.",
        ),
    "uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere":
        MessageLookupByLibrary.simpleMessage(
          "Validation does not guarantee runtime success. Scripts were not executed; restore only trusted backups.",
        ),
    "uiVerticalPosition": MessageLookupByLibrary.simpleMessage(
      "Vertical position",
    ),
    "uiViewBackup": MessageLookupByLibrary.simpleMessage("View backup"),
    "uiViewBackups": MessageLookupByLibrary.simpleMessage("View backups"),
    "uiWaitingForDNSRequests": MessageLookupByLibrary.simpleMessage(
      "Waiting for DNS requests…",
    ),
    "uiWaitingForSamples": MessageLookupByLibrary.simpleMessage(
      "Waiting for samples",
    ),
    "uiWakeLock": MessageLookupByLibrary.simpleMessage("Wake lock"),
    "uiWarning": MessageLookupByLibrary.simpleMessage("Warning"),
    "uiWarpActive": MessageLookupByLibrary.simpleMessage(
      "WARP is active (warp=on)",
    ),
    "uiWarpAnycastNode": MessageLookupByLibrary.simpleMessage("Anycast node"),
    "uiWarpDeviceReady": m159,
    "uiWarpEndpointDetails": m160,
    "uiWarpGuideCheck": MessageLookupByLibrary.simpleMessage(
      "• Connection check: requests Cloudflare Trace and the Google test address through the current WARP outbound, showing its WARP status, exit IP and access result. This does not prove that all apps use WARP.",
    ),
    "uiWarpGuideDirect": MessageLookupByLibrary.simpleMessage(
      "• Direct WARP: connects over the current network and requires access to the WireGuard UDP endpoint.",
    ),
    "uiWarpGuideEndpoints": MessageLookupByLibrary.simpleMessage(
      "• Preferred endpoint: choose an available WireGuard endpoint and test the connection. Low latency does not prove a successful WARP handshake or access to a website.",
    ),
    "uiWarpGuideOverProxy": MessageLookupByLibrary.simpleMessage(
      "• WARP over proxy: connects to the selected proxy, then to WARP. The entry proxy must support UDP forwarding. This route uses the WARP exit; website verification and region restrictions still depend on the destination.",
    ),
    "uiWarpGuideProxyOver": MessageLookupByLibrary.simpleMessage(
      "• Proxy over WARP: connects to WARP, then to the proxy; the final exit remains the proxy node. This applies to ordinary nodes without an entry proxy and preserves existing chains. Connectivity depends on the network and node.",
    ),
    "uiWarpHandshakeCompatibility": MessageLookupByLibrary.simpleMessage(
      "Handshake compatibility",
    ),
    "uiWarpHandshakeCompatibilityHint": MessageLookupByLibrary.simpleMessage(
      "May help with handshake timeouts on some networks.",
    ),
    "uiWarpLicensePrompt": MessageLookupByLibrary.simpleMessage(
      "Enter your WARP+ license key.",
    ),
    "uiWarpPlusActive": m161,
    "uiWarpRuleExample": m162,
    "uiWarpRulesConfigured": m163,
    "uiWarpRulesSaved": m164,
    "uiWarpScanningEndpoints": m165,
    "uiWarpSelectedEntry": m166,
    "uiWeek": MessageLookupByLibrary.simpleMessage("Week"),
    "uiWidenTheWindowToExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "Widen the window to expand navigation",
    ),
    "uiWidgetSize": MessageLookupByLibrary.simpleMessage("Widget size"),
    "uiZoneInformation": MessageLookupByLibrary.simpleMessage(
      "Zone information",
    ),
    "uiZoom": MessageLookupByLibrary.simpleMessage("Zoom"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Unable to update current profile",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("Unauthorized"),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Unified Delay"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Exclude handshake delays from testing",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unlocked": MessageLookupByLibrary.simpleMessage("Completed"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "unnamedNode": MessageLookupByLibrary.simpleMessage("Unnamed node"),
    "unpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "upLabel": MessageLookupByLibrary.simpleMessage("Up"),
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Update download failed",
    ),
    "updateTime": MessageLookupByLibrary.simpleMessage("Update Time"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("Get profile via URL"),
    "urlTip": m167,
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "Use Global Script Override",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Use Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use System Hosts"),
    "userAuth": MessageLookupByLibrary.simpleMessage("User Authentication"),
    "username": MessageLookupByLibrary.simpleMessage("Username"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "Username cannot contain colons",
    ),
    "usernameOptional": MessageLookupByLibrary.simpleMessage(
      "Username (optional)",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "viaDirect": MessageLookupByLibrary.simpleMessage("direct"),
    "viaProxy": MessageLookupByLibrary.simpleMessage("via proxy"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Vibrant"),
    "view": MessageLookupByLibrary.simpleMessage("View"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "View Detailed IP Data",
    ),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN-related settings"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Route system traffic via VpnService",
    ),
    "vpnSystemProxyConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP proxy is generally not recommended on non-desktop platforms. Only enable this feature when necessary and you fully understand the implications.",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Attach HTTP proxy to VpnService",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Restart VPN to apply changes",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("Wakelock"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.",
    ),
    "warpCopied": m168,
    "warpDedicatedGroup": MessageLookupByLibrary.simpleMessage(
      "Create a dedicated WARP group",
    ),
    "warpDedicatedGroupHint": MessageLookupByLibrary.simpleMessage(
      "When off, WARP rules that target this group use the WARP node.",
    ),
    "warpDiagOk": m169,
    "warpDialerSet": m170,
    "warpEdgeNode": m171,
    "warpFastestChosen": m172,
    "warpIpChosen": m173,
    "warpModeAll": MessageLookupByLibrary.simpleMessage(
      "Route everything through WARP",
    ),
    "warpModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "All proxy traffic is encapsulated through WARP, hiding the provider\'s real exit IP",
    ),
    "warpModeCustom": MessageLookupByLibrary.simpleMessage(
      "Custom rule-based routing",
    ),
    "warpModeCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Decides per rule whether traffic goes out through WARP",
    ),
    "warpModeSmart": MessageLookupByLibrary.simpleMessage(
      "Smart: AI unlock (recommended)",
    ),
    "warpModeSmartDesc": MessageLookupByLibrary.simpleMessage(
      "Routes Google, OpenAI, Claude and Gemini through WARP; everything else keeps the provider\'s native speed",
    ),
    "warpModeTitle": MessageLookupByLibrary.simpleMessage("Routing mode"),
    "warpNoSignature": m174,
    "warpRegion": m175,
    "warpRouteProxyOverWarp": MessageLookupByLibrary.simpleMessage(
      "Route the proxy through WARP",
    ),
    "warpRouteProxyOverWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Route the proxy through WARP (WARP as the dialer that reaches blocked nodes)",
    ),
    "warpRouteWarpOverProxy": MessageLookupByLibrary.simpleMessage(
      "Route WARP through the proxy",
    ),
    "warpRouteWarpOverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Route WARP through the proxy (recommended: provider plus WARP exit, avoids region leaks and unlocks streaming and AI)",
    ),
    "warpStr0": MessageLookupByLibrary.simpleMessage("0 (default 2408)"),
    "warpStr1": MessageLookupByLibrary.simpleMessage(
      "1280 (recommended, best for UDP)",
    ),
    "warpStr10": MessageLookupByLibrary.simpleMessage(
      "MTU set to 1420 (standard)",
    ),
    "warpStr100": MessageLookupByLibrary.simpleMessage(
      "Route the proxy through WARP",
    ),
    "warpStr101": MessageLookupByLibrary.simpleMessage(
      "Route WARP through the proxy",
    ),
    "warpStr102": MessageLookupByLibrary.simpleMessage("Regenerate keys"),
    "warpStr103": MessageLookupByLibrary.simpleMessage("Reset"),
    "warpStr104": MessageLookupByLibrary.simpleMessage("Reset to defaults"),
    "warpStr105": MessageLookupByLibrary.simpleMessage(
      "🎉 WARP+ license activated",
    ),
    "warpStr106": MessageLookupByLibrary.simpleMessage(
      "🎉 Device and keys generated",
    ),
    "warpStr107": MessageLookupByLibrary.simpleMessage("👑 WARP+ device"),
    "warpStr108": MessageLookupByLibrary.simpleMessage(
      "💡 When to use each mode",
    ),
    "warpStr109": MessageLookupByLibrary.simpleMessage(
      "🛡️ Native search (excellent)",
    ),
    "warpStr11": MessageLookupByLibrary.simpleMessage(
      "WARP credentials and details",
    ),
    "warpStr110": MessageLookupByLibrary.simpleMessage(
      "🟢 Official free device",
    ),
    "warpStr111": MessageLookupByLibrary.simpleMessage("🟢 Unrestricted"),
    "warpStr12": MessageLookupByLibrary.simpleMessage(
      "WARP reset to its default configuration",
    ),
    "warpStr13": MessageLookupByLibrary.simpleMessage("WARP routing mode"),
    "warpStr14": MessageLookupByLibrary.simpleMessage(
      "WARP+ activation (warp=plus)",
    ),
    "warpStr15": MessageLookupByLibrary.simpleMessage("WireGuard keys"),
    "warpStr16": MessageLookupByLibrary.simpleMessage("auto (default)"),
    "warpStr17": MessageLookupByLibrary.simpleMessage(
      "auto, or e.g. 162.159.193.1",
    ),
    "warpStr18": MessageLookupByLibrary.simpleMessage(
      "⚠️ Region may be exposed",
    ),
    "warpStr19": MessageLookupByLibrary.simpleMessage("Check WARP status"),
    "warpStr2": MessageLookupByLibrary.simpleMessage("1360 (balanced)"),
    "warpStr20": MessageLookupByLibrary.simpleMessage(
      "⚡ Follow main selector (recommended)",
    ),
    "warpStr21": MessageLookupByLibrary.simpleMessage(
      "⚡ Follow main selector (uses the active provider node)",
    ),
    "warpStr22": MessageLookupByLibrary.simpleMessage("⚪ Local key pair"),
    "warpStr23": MessageLookupByLibrary.simpleMessage("✈️ WARP dialer"),
    "warpStr24": MessageLookupByLibrary.simpleMessage("Optimize"),
    "warpStr25": MessageLookupByLibrary.simpleMessage(
      "Generate an X25519 key pair and register with Cloudflare",
    ),
    "warpStr26": MessageLookupByLibrary.simpleMessage("Run diagnostics"),
    "warpStr27": MessageLookupByLibrary.simpleMessage(
      "Same view as the switch card, with live latency",
    ),
    "warpStr28": MessageLookupByLibrary.simpleMessage("Choose from node list…"),
    "warpStr29": MessageLookupByLibrary.simpleMessage("Preferred IP"),
    "warpStr3": MessageLookupByLibrary.simpleMessage("1420 (standard)"),
    "warpStr30": MessageLookupByLibrary.simpleMessage(
      "Preferred IP / hostname",
    ),
    "warpStr31": MessageLookupByLibrary.simpleMessage("Preferred IP saved"),
    "warpStr32": MessageLookupByLibrary.simpleMessage(
      "Preferred IP reset to auto",
    ),
    "warpStr33": MessageLookupByLibrary.simpleMessage("Preferred IP scan"),
    "warpStr34": MessageLookupByLibrary.simpleMessage(
      "The preferred IP is the entry address; it affects speed and stability.",
    ),
    "warpStr35": MessageLookupByLibrary.simpleMessage("How it works"),
    "warpStr36": MessageLookupByLibrary.simpleMessage("Use the fastest"),
    "warpStr37": MessageLookupByLibrary.simpleMessage("Save"),
    "warpStr38": MessageLookupByLibrary.simpleMessage("Close"),
    "warpStr39": MessageLookupByLibrary.simpleMessage(
      "The exit IP is chosen by Cloudflare\'s nearest routing and does not change.",
    ),
    "warpStr4": MessageLookupByLibrary.simpleMessage("AI and streaming unlock"),
    "warpStr40": MessageLookupByLibrary.simpleMessage("Real exit IP"),
    "warpStr41": MessageLookupByLibrary.simpleMessage("Dialer proxy"),
    "warpStr42": MessageLookupByLibrary.simpleMessage("Cancel"),
    "warpStr43": MessageLookupByLibrary.simpleMessage("Enable WARP"),
    "warpStr44": MessageLookupByLibrary.simpleMessage("Client public key"),
    "warpStr45": MessageLookupByLibrary.simpleMessage("Client private key"),
    "warpStr46": MessageLookupByLibrary.simpleMessage("Client reserved bytes"),
    "warpStr47": MessageLookupByLibrary.simpleMessage(
      "No rules yet - with no rules nothing is routed in this mode",
    ),
    "warpStr48": MessageLookupByLibrary.simpleMessage("Not verified yet"),
    "warpStr49": MessageLookupByLibrary.simpleMessage(
      "Key saved; it applies on the next handshake or registration",
    ),
    "warpStr5": MessageLookupByLibrary.simpleMessage(
      "Cloudflare peer public key",
    ),
    "warpStr50": MessageLookupByLibrary.simpleMessage("WARP disabled"),
    "warpStr51": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WARP enabled",
    ),
    "warpStr52": MessageLookupByLibrary.simpleMessage("WARP enabled"),
    "warpStr53": MessageLookupByLibrary.simpleMessage("License key cleared"),
    "warpStr54": MessageLookupByLibrary.simpleMessage(
      "Set to follow the main selector",
    ),
    "warpStr55": MessageLookupByLibrary.simpleMessage(
      "Curve25519 key pair regenerated",
    ),
    "warpStr56": MessageLookupByLibrary.simpleMessage(
      "Reset to the default: route WARP through the proxy",
    ),
    "warpStr57": MessageLookupByLibrary.simpleMessage(
      "Mode: route the proxy through WARP. Every provider node is chained through the WARP tunnel, which rescues nodes blocked by the GFW. No dialer needs to be chosen.",
    ),
    "warpStr58": MessageLookupByLibrary.simpleMessage("Not checked"),
    "warpStr59": MessageLookupByLibrary.simpleMessage(
      "For the cleanest result, turn the proxy off before scanning.",
    ),
    "warpStr6": MessageLookupByLibrary.simpleMessage(
      "DIRECT (connect to Cloudflare directly)",
    ),
    "warpStr60": MessageLookupByLibrary.simpleMessage(
      "Note: latency measured with the proxy on includes tunnel overhead.",
    ),
    "warpStr61": MessageLookupByLibrary.simpleMessage("Not enabled"),
    "warpStr62": MessageLookupByLibrary.simpleMessage("Not set"),
    "warpStr63": MessageLookupByLibrary.simpleMessage("Provider nodes"),
    "warpStr64": MessageLookupByLibrary.simpleMessage(
      "Show full WireGuard keys",
    ),
    "warpStr65": MessageLookupByLibrary.simpleMessage("Checking…"),
    "warpStr66": MessageLookupByLibrary.simpleMessage(
      "Registering the device with Cloudflare and generating keys…",
    ),
    "warpStr67": MessageLookupByLibrary.simpleMessage("Running diagnostics…"),
    "warpStr68": MessageLookupByLibrary.simpleMessage(
      "Generating an X25519 key and registering the device…",
    ),
    "warpStr69": MessageLookupByLibrary.simpleMessage(
      "Binding the key through the official API…",
    ),
    "warpStr7": MessageLookupByLibrary.simpleMessage(
      "Google region-leak check",
    ),
    "warpStr70": MessageLookupByLibrary.simpleMessage(
      "No reachable nodes. Check the network, or turn the proxy off and retry.",
    ),
    "warpStr71": MessageLookupByLibrary.simpleMessage(
      "Connect to the proxy through WARP; the proxy remains the final exit",
    ),
    "warpStr72": MessageLookupByLibrary.simpleMessage(
      "Connect to WARP through a proxy that supports UDP forwarding",
    ),
    "warpStr73": MessageLookupByLibrary.simpleMessage("Activate and bind"),
    "warpStr74": MessageLookupByLibrary.simpleMessage("Tap to enable WARP"),
    "warpStr75": MessageLookupByLibrary.simpleMessage(
      "Generate WARP configuration",
    ),
    "warpStr76": MessageLookupByLibrary.simpleMessage(
      "Generated (a built-in valid key pair was loaded)",
    ),
    "warpStr77": MessageLookupByLibrary.simpleMessage(
      "Direct or normal proxy (warp=off)",
    ),
    "warpStr78": MessageLookupByLibrary.simpleMessage("OK"),
    "warpStr79": MessageLookupByLibrary.simpleMessage("Port"),
    "warpStr8": MessageLookupByLibrary.simpleMessage(
      "MTU set to 1280 (recommended)",
    ),
    "warpStr80": MessageLookupByLibrary.simpleMessage("Port"),
    "warpStr81": MessageLookupByLibrary.simpleMessage("Port number"),
    "warpStr82": MessageLookupByLibrary.simpleMessage("Port updated"),
    "warpStr83": MessageLookupByLibrary.simpleMessage(
      "Port reset to 0 (default 2408)",
    ),
    "warpStr84": MessageLookupByLibrary.simpleMessage("Policy groups"),
    "warpStr85": MessageLookupByLibrary.simpleMessage(
      "Bind a WARP+ license key",
    ),
    "warpStr86": MessageLookupByLibrary.simpleMessage(
      "Uses the provider node currently selected in the panel",
    ),
    "warpStr87": MessageLookupByLibrary.simpleMessage("Custom rules"),
    "warpStr88": MessageLookupByLibrary.simpleMessage("Virtual IPv4"),
    "warpStr89": MessageLookupByLibrary.simpleMessage("Virtual IPv6"),
    "warpStr9": MessageLookupByLibrary.simpleMessage("MTU set to 1360"),
    "warpStr90": MessageLookupByLibrary.simpleMessage(
      "Avoids captchas and region locks",
    ),
    "warpStr91": MessageLookupByLibrary.simpleMessage("Unbind"),
    "warpStr92": MessageLookupByLibrary.simpleMessage("License key"),
    "warpStr93": MessageLookupByLibrary.simpleMessage(
      "Set the WireGuard port (0 means the default 2408):",
    ),
    "warpStr94": MessageLookupByLibrary.simpleMessage(
      "Set the preferred IP for Cloudflare WARP; enter auto to use the official best IP:",
    ),
    "warpStr95": MessageLookupByLibrary.simpleMessage("Follow dialer"),
    "warpStr96": MessageLookupByLibrary.simpleMessage("Edge colo"),
    "warpStr97": MessageLookupByLibrary.simpleMessage(
      "Connection incomplete or check timed out",
    ),
    "warpStr98": MessageLookupByLibrary.simpleMessage("Choose the WARP dialer"),
    "warpStr99": MessageLookupByLibrary.simpleMessage(
      "Choose the WireGuard MTU",
    ),
    "warpSwitchedTo": m176,
    "warpUnknownColo": MessageLookupByLibrary.simpleMessage(
      "Unknown edge node",
    ),
    "wave": MessageLookupByLibrary.simpleMessage("Wave"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "WebDAV Configuration",
    ),
    "whitelist": MessageLookupByLibrary.simpleMessage("Whitelist"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Whitelist Mode"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Write to System"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Requires administrator privileges",
    ),
    "wrongBackupPassword": MessageLookupByLibrary.simpleMessage(
      "Wrong password or the backup was tampered with",
    ),
    "years": m177,
  };
}
