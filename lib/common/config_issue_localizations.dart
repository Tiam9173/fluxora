import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/config_preflight.dart';
import 'package:fluxora/l10n/l10n.dart';

/// UI-only translation of stable preflight codes. The original diagnostic
/// remains available for unknown codes; validation and its payload stay intact.
({String message, String suggestion}) localizedConfigIssue(
  ConfigPreflightIssue issue,
  AppLocalizations l10n,
) {
  final (message, suggestion) = switch (issue.code) {
    'script_reference_unknown' => (
      l10n.uiConfigScriptReferenceUnknownMessage,
      l10n.uiConfigScriptReferenceUnknownAdvice,
    ),
    'encrypted_input' => (
      l10n.uiConfigEncryptedInputMessage,
      l10n.uiConfigEncryptedInputAdvice,
    ),
    'empty_config' => (
      l10n.uiConfigEmptyConfigMessage,
      l10n.uiConfigEmptyConfigAdvice,
    ),
    'input_limit' => (
      l10n.uiConfigInputLimitMessage,
      l10n.uiConfigInputLimitAdvice,
    ),
    'root_mapping' => (
      l10n.uiConfigRootMappingMessage,
      l10n.uiConfigRootMappingAdvice,
    ),
    'syntax' => (l10n.uiConfigSyntaxMessage, l10n.uiConfigSyntaxAdvice),
    'unsupported_document' => (
      l10n.uiConfigUnsupportedDocumentMessage,
      l10n.uiConfigUnsupportedDocumentAdvice,
    ),
    'list_type' => (l10n.uiConfigListTypeMessage, l10n.uiConfigListTypeAdvice),
    'mapping_type' => (
      l10n.uiConfigMappingTypeMessage,
      l10n.uiConfigMappingTypeAdvice,
    ),
    'entry_mapping' => (
      l10n.uiConfigEntryMappingMessage,
      l10n.uiConfigEntryMappingAdvice,
    ),
    'required_text' => (
      l10n.uiConfigRequiredTextMessage,
      l10n.uiConfigRequiredTextAdvice,
    ),
    'duplicate_name' => (
      l10n.uiConfigDuplicateNameMessage,
      l10n.uiConfigDuplicateNameAdvice,
    ),
    'builtin_name' => (
      l10n.uiConfigBuiltinNameMessage,
      l10n.uiConfigBuiltinNameAdvice,
    ),
    'provider_mapping' => (
      l10n.uiConfigProviderMappingMessage,
      l10n.uiConfigProviderMappingAdvice,
    ),
    'provider_unloaded' => (
      l10n.uiConfigProviderUnloadedMessage,
      l10n.uiConfigProviderUnloadedAdvice,
    ),
    'reference_type' => (
      l10n.uiConfigReferenceTypeMessage,
      l10n.uiConfigReferenceTypeAdvice,
    ),
    'self_reference' => (
      l10n.uiConfigSelfReferenceMessage,
      l10n.uiConfigSelfReferenceAdvice,
    ),
    'missing_reference' => (
      l10n.uiConfigMissingReferenceMessage,
      l10n.uiConfigMissingReferenceAdvice,
    ),
    'provider_reference_unknown' => (
      l10n.uiConfigProviderReferenceUnknownMessage,
      l10n.uiConfigProviderReferenceUnknownAdvice,
    ),
    'carrier_invalid' => (l10n.carrierInvalid, l10n.carrierAdvice),
    'aether_wg_invalid' => (l10n.aetherWgInvalid, l10n.aetherWgAdvice),
    'aether_wg_duplicate_identity' => (
      l10n.aetherWgDuplicateIdentity,
      l10n.aetherWgAdvice,
    ),
    'port_range' => (
      l10n.uiConfigPortRangeMessage,
      l10n.uiConfigPortRangeAdvice,
    ),
    'tls_verification_disabled' => (
      l10n.uiConfigTlsVerificationDisabledMessage,
      l10n.uiConfigTlsVerificationDisabledAdvice,
    ),
    'missing_provider' => (
      l10n.uiConfigMissingProviderMessage,
      l10n.uiConfigMissingProviderAdvice,
    ),
    'group_type_unknown' => (
      l10n.uiConfigGroupTypeUnknownMessage,
      l10n.uiConfigGroupTypeUnknownAdvice,
    ),
    'empty_group' => (
      l10n.uiConfigEmptyGroupMessage,
      l10n.uiConfigEmptyGroupAdvice,
    ),
    'dynamic_members' => (
      l10n.uiConfigDynamicMembersMessage,
      l10n.uiConfigDynamicMembersAdvice,
    ),
    'relay_provider' => (
      l10n.uiConfigRelayProviderMessage,
      l10n.uiConfigRelayProviderAdvice,
    ),
    'reference_cycle' => (
      l10n.uiConfigReferenceCycleMessage,
      l10n.uiConfigReferenceCycleAdvice,
    ),
    'rule_type' => (l10n.uiConfigRuleTypeMessage, l10n.uiConfigRuleTypeAdvice),
    'rule_action_unknown' => (
      l10n.uiConfigRuleActionUnknownMessage,
      l10n.uiConfigRuleActionUnknownAdvice,
    ),
    'missing_sub_rule' => (
      l10n.uiConfigMissingSubRuleMessage,
      l10n.uiConfigMissingSubRuleAdvice,
    ),
    'rule_value' => (
      l10n.uiConfigRuleValueMessage,
      l10n.uiConfigRuleValueAdvice,
    ),
    'missing_rule_provider' => (
      l10n.uiConfigMissingRuleProviderMessage,
      l10n.uiConfigMissingRuleProviderAdvice,
    ),
    'sub_rule_list' => (
      l10n.uiConfigSubRuleListMessage,
      l10n.uiConfigSubRuleListAdvice,
    ),
    'rule_alias_conflict' => (
      l10n.uiConfigRuleAliasConflictMessage,
      l10n.uiConfigRuleAliasConflictAdvice,
    ),
    'dns_enable_type' => (
      l10n.uiConfigDnsEnableTypeMessage,
      l10n.uiConfigDnsEnableTypeAdvice,
    ),
    'dns_list_entry' => (
      l10n.uiConfigDnsListEntryMessage,
      l10n.uiConfigDnsListEntryAdvice,
    ),
    'dns_nameserver_empty' => (
      l10n.uiConfigDnsNameserverEmptyMessage,
      l10n.uiConfigDnsNameserverEmptyAdvice,
    ),
    'lan_without_auth' => (
      l10n.uiConfigLanWithoutAuthMessage,
      l10n.uiConfigLanWithoutAuthAdvice,
    ),
    'script_not_executed' => (
      l10n.uiConfigScriptNotExecutedMessage,
      l10n.uiConfigScriptNotExecutedAdvice,
    ),
    'effective_config_partial' => (
      l10n.uiConfigEffectiveConfigPartialMessage,
      l10n.uiConfigEffectiveConfigPartialAdvice,
    ),
    'runtime_not_verified' => (
      l10n.uiConfigRuntimeNotVerifiedMessage,
      l10n.uiConfigRuntimeNotVerifiedAdvice,
    ),
    _ => (issue.message, issue.suggestion),
  };
  // Duplicate diagnostics include the first definition's structural path.
  // Preserve that location while translating the surrounding explanation.
  final duplicatePath = issue.code == 'duplicate_name'
      ? RegExp(r' at (.+)\.$').firstMatch(issue.message)?.group(1)
      : null;
  return (
    message: duplicatePath == null
        ? message
        : l10n.uiConfigDuplicateNameAt(duplicatePath),
    suggestion:
        issue.code == 'provider_mapping' &&
            issue.path.startsWith('rule-providers[')
        ? l10n.uiConfigRuleProviderAdvice
        : suggestion,
  );
}

String configIssueSeverityLabel(
  ConfigIssueSeverity severity,
  AppLocalizations l10n,
) => switch (severity) {
  ConfigIssueSeverity.error => l10n.uiError,
  ConfigIssueSeverity.warning => l10n.uiWarning,
  ConfigIssueSeverity.unknown => l10n.unknown,
  ConfigIssueSeverity.info => l10n.tip,
};

String configDiffKindLabel(ConfigDiffKind kind, AppLocalizations l10n) =>
    switch (kind) {
      ConfigDiffKind.added => l10n.add,
      ConfigDiffKind.removed => l10n.chainDelete,
      ConfigDiffKind.modified => l10n.nodeDetailModified,
      ConfigDiffKind.reordered => l10n.uiReordered,
      ConfigDiffKind.formatOnly => l10n.uiFormattingOnly,
    };
