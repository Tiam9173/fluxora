import 'package:flutter/material.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/carrier_node.dart';

/// Shared by node creation and the existing local override editor.
class CarrierFields extends StatefulWidget {
  const CarrierFields({super.key, required this.type, required this.options});

  final String type;
  final Map<String, String> options;

  static String summary(BuildContext context, Map node) {
    final l10n = context.l10n;
    if (!CarrierNode.valid(node)) return l10n.carrierInvalid;
    final fields = CarrierNode.options(node);
    return [
      'TCP',
      if (node['type'] == 'psiphon') ...[
        if (fields['region']!.isNotEmpty) fields['region'],
        switch (fields['mode']) {
          'cdn' => l10n.carrierCdn,
          'direct' => l10n.carrierDirect,
          _ => l10n.auto,
        },
      ] else ...[
        switch (fields['bridges']) {
          'first' => l10n.carrierFirst,
          'never' => l10n.carrierNever,
          _ => l10n.auto,
        },
        if (fields['bridges'] != 'never' && fields['relays'] != 'auto')
          fields['relays'] == 'off'
              ? l10n.carrierBridgeDbOnly
              : l10n.carrierRelaysOnly,
      ],
    ].join(' · ');
  }

  @override
  State<CarrierFields> createState() => _CarrierFieldsState();
}

class _CarrierFieldsState extends State<CarrierFields> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fields = widget.options;
    final tor = widget.type == 'tor';
    Widget picker(String key, String label, Map<String, String> choices) {
      return DropdownButtonFormField<String>(
        key: ValueKey(key),
        initialValue: fields[key],
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final choice in {'auto': l10n.auto, ...choices}.entries)
            DropdownMenuItem(
              value: choice.key,
              child: Text(choice.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) {
          if (value != null) setState(() => fields[key] = value);
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tor) ...[
          picker('bridges', l10n.carrierBridges, {
            'first': l10n.carrierFirst,
            'never': l10n.carrierNever,
          }),
          if (fields['bridges'] != 'never') ...[
            const SizedBox(height: FluxoraSpacing.md),
            picker('relays', l10n.carrierSource, {
              'only': l10n.carrierRelaysOnly,
              'off': l10n.carrierBridgeDbOnly,
            }),
          ],
        ] else ...[
          TextFormField(
            initialValue: fields['region'],
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.carrierRegion,
              hintText: l10n.auto,
              helperText: l10n.carrierRegionHint,
              helperMaxLines: 3,
              errorMaxLines: 3,
              border: const OutlineInputBorder(),
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) =>
                CarrierNode.validRegion((value ?? '').trim().toUpperCase())
                ? null
                : l10n.carrierRegionHint,
            onChanged: (value) => fields['region'] = value.trim().toUpperCase(),
          ),
          const SizedBox(height: FluxoraSpacing.md),
          picker('mode', l10n.mode, {
            'cdn': l10n.carrierCdn,
            'direct': l10n.carrierDirect,
          }),
        ],
        const SizedBox(height: FluxoraSpacing.md),
        Text(
          [l10n.carrierNotice, if (tor) l10n.carrierNoCustom].join(' '),
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
