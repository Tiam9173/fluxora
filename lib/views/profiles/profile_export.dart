import 'dart:convert';
import 'dart:typed_data';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';

/// Export the editor's draft without saving it, or the current aggregate output.
Future<void> exportProfileFile(
  BuildContext context,
  Profile profile, {
  Uint8List? draft,
}) async {
  final result = await globalState.appController.safeRun<bool>(
    () async {
      final aggregate = globalState.config.aggregateForProfile(profile.id);
      final bytes =
          draft ??
          (aggregate == null
              ? await (await profile.getFile()).readAsBytes()
              : Uint8List.fromList(
                  utf8.encode(
                    await encodeYamlTask(
                      await globalState.patchRawConfig(
                        patchConfig: globalState.config.patchClashConfig,
                        profile: profile,
                        preferCachedProviderNodes: true,
                      ),
                    ),
                  ),
                ));
      final label = profile.label?.trim();
      final name = label == null || label.isEmpty ? profile.id : label;
      return await picker.saveFile(
            name,
            bytes,
            allowedExtensions: ['yaml', 'yml'],
          ) !=
          null;
    },
    needLoading: true,
    title: appLocalizations.tip,
  );
  if (result == true && context.mounted) {
    context.showNotifier(appLocalizations.exportSuccess);
  }
}
