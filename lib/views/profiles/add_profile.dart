import 'package:fluxora/common/common.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/scan.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'edit_profile.dart';
import 'aggregate_view.dart';
import 'profile_nodes_view.dart';
import 'tv_qr_import_dialog.dart';

void showAddProfileSheet(BuildContext context) {
  showExtend(
    context,
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      body: AddProfileView(context: context),
      title: appLocalizations.addProfile,
    ),
  );
}

class AddProfileView extends StatelessWidget {
  final BuildContext context;

  const AddProfileView({super.key, required this.context});

  Future<void> _handleAddProfileFormFile() async {
    globalState.appController.addProfileFormFile();
  }

  Future<void> _handleAddProfileFormURL(
    String url, {
    String? ageSecretKey,
  }) async {
    final editKey = GlobalKey<EditProfileViewState>();
    final profile = Profile.normal(url: url, ageSecretKey: ageSecretKey);
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          actions: [
            IconButton(
              icon: const Icon(Icons.security),
              tooltip: appLocalizations.ageKeyGenerateTitle,
              onPressed: () {
                editKey.currentState?.showAgeKeyGenerator();
              },
            ),
          ],
          body: EditProfileView(
            key: editKey,
            profile: profile,
            context: context,
            isNew: true,
          ),
          title: appLocalizations.importFromURL,
        );
      },
    );
  }

  Future<void> _handleAddProfileFromClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final text = clipboardData?.text?.trim();

      if (text == null || text.isEmpty) {
        if (context.mounted) {
          context.showSnackBar(
            appLocalizations.emptyTip(appLocalizations.clipboard),
          );
        }
        return;
      }

      if (!text.isUrl) {
        if (context.mounted) {
          context.showSnackBar(
            appLocalizations.urlTip(appLocalizations.clipboard),
          );
        }
        return;
      }

      _handleAddProfileFormURL(text);
    } catch (e) {
      if (context.mounted) {
        context.showSnackBar(e.toString());
      }
    }
  }

  Future<void> _toScan() async {
    if (system.isDesktop) {
      globalState.appController.addProfileFormQrCode();
      return;
    }
    // item 6 ③ — a TV has no camera to scan with, so it hosts the code
    // instead: the phone pushes the profile to the TV over the LAN.
    if (globalState.isAndroidTV) {
      await showDialog(
        context: context,
        builder: (_) => const TvQrImportDialog(),
      );
      return;
    }
    final url = await BaseNavigator.push(context, const ScanPage());
    if (url != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleAddProfileFormURL(url);
      });
    }
  }

  Future<void> _toAdd() async {
    _handleAddProfileFormURL('');
  }

  @override
  Widget build(context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        CommonCard(
          type: CommonCardType.filled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListItem(
                leading: const Icon(Icons.qr_code_sharp),
                title: Text(appLocalizations.qrcode),
                subtitle: Text(appLocalizations.qrcodeDesc),
                onTap: _toScan,
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: context.colorScheme.outlineVariant.withValues(
                  alpha: context.colorScheme.brightness == Brightness.light
                      ? 0.6
                      : 0.45,
                ),
                indent: 16,
                endIndent: 16,
              ),
              ListItem(
                leading: const Icon(Icons.content_paste),
                title: Text(appLocalizations.clipboard),
                subtitle: Text(appLocalizations.clipboardDesc),
                onTap: _handleAddProfileFromClipboard,
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: context.colorScheme.outlineVariant.withValues(
                  alpha: context.colorScheme.brightness == Brightness.light
                      ? 0.6
                      : 0.45,
                ),
                indent: 16,
                endIndent: 16,
              ),
              ListItem(
                leading: const Icon(Icons.upload_file_sharp),
                title: Text(appLocalizations.file),
                subtitle: Text(appLocalizations.fileDesc),
                onTap: _handleAddProfileFormFile,
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: context.colorScheme.outlineVariant.withValues(
                  alpha: context.colorScheme.brightness == Brightness.light
                      ? 0.6
                      : 0.45,
                ),
                indent: 16,
                endIndent: 16,
              ),
              ListItem(
                leading: const Icon(Icons.cloud_download_sharp),
                title: Text(appLocalizations.url),
                subtitle: Text(appLocalizations.urlDesc),
                onTap: _toAdd,
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: context.colorScheme.outlineVariant.withValues(
                  alpha: context.colorScheme.brightness == Brightness.light
                      ? 0.6
                      : 0.45,
                ),
                indent: 16,
                endIndent: 16,
              ),
              ListItem(
                key: const ValueKey('add-aggregate-profile'),
                leading: const Icon(Icons.layers_rounded),
                title: Text(appLocalizations.aggregateTitle),
                subtitle: Text(appLocalizations.aggregateAddDescription),
                onTap: () {
                  Navigator.of(context).pop();
                  showExtend(
                    this.context,
                    builder: (_, type) => AdaptiveSheetScaffold(
                      type: type,
                      title: appLocalizations.aggregateTitle,
                      body: const AggregateView(),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListItem(
                leading: const Icon(
                  Icons.playlist_add_rounded,
                  color: Colors.blueAccent,
                ),
                title: Text(appLocalizations.createEmptyGroup),
                subtitle: Text(appLocalizations.createEmptyGroupDesc),
                onTap: () => _handleCreateEmptyProfile(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleCreateEmptyProfile(BuildContext ctx) async {
    final nameCtrl = TextEditingController(
      text: appLocalizations.customNodesDefaultName,
    );
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (dialogCtx) => GlassAlertDialog(
        title: Row(
          children: [
            const Icon(Icons.playlist_add_rounded, color: Colors.blueAccent),
            const SizedBox(width: 8),
            // item 4 — unwrapped this dialog title overflowed by 24 px at
            // 280 dp under the 1.4x text scale.
            Flexible(
              child: Text(
                appLocalizations.createEmptyGroup,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appLocalizations.createEmptyGroupHint,
                style: TextStyle(
                  fontSize: FluxoraFontSize.compact,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: appLocalizations.groupName,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(appLocalizations.create),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final groupName = nameCtrl.text.trim().isNotEmpty
        ? nameCtrl.text.trim()
        : appLocalizations.customNodesDefaultName;

    const initialYaml = '''
mixed-port: 7890
allow-lan: false
mode: rule
log-level: info
proxies: []
proxy-groups:
  - name: PROXY
    type: select
    proxies:
      - DIRECT
rules:
  - MATCH,PROXY
''';

    final newProfile = Profile.normal(label: groupName);
    try {
      final savedProfile = await newProfile.saveFileWithString(initialYaml);
      await globalState.appController.addProfile(savedProfile);
      if (!ctx.mounted) return;
      Navigator.of(ctx).pop(); // close add_profile sheet
      final navState = globalState.navigatorKey.currentState;
      if (navState != null && navState.mounted) {
        BaseNavigator.push(
          navState.context,
          ProfileNodesView(profile: savedProfile),
        );
        navState.context.showNotifier(
          appLocalizations.createGroupSuccess(groupName),
        );
      }
    } catch (e) {
      if (ctx.mounted) {
        ctx.showSnackBar(appLocalizations.createGroupFailed(e.toString()));
      }
    }
  }
}
