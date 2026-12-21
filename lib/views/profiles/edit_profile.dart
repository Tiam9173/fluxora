import 'dart:convert';
import 'dart:io';

import 'package:fluxora/clash/clash.dart';
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/pages/editor.dart';
import 'package:fluxora/providers/providers.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:fluxora/views/profiles/config_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'profile_export.dart';

class EditProfileView extends StatefulWidget {
  final Profile profile;
  final BuildContext context;
  final bool isNew;
  final bool focusPortal;

  const EditProfileView({
    super.key,
    required this.context,
    required this.profile,
    this.isNew = false,
    this.focusPortal = false,
  });

  @override
  State<EditProfileView> createState() => EditProfileViewState();
}

class EditProfileViewState extends State<EditProfileView> {
  late TextEditingController labelController;
  late TextEditingController urlController;
  late TextEditingController portalUrlController;
  late TextEditingController portalLabelController;
  late TextEditingController autoUpdateDurationController;
  late bool autoUpdate;
  late TextEditingController ageSecretKeyController;
  late TextEditingController userAgentController;
  late bool skipCertVerify;
  late ProfilePortalSource _portalSource;
  FocusNode? urlFocusNode;
  FocusNode? portalFocusNode;
  bool _obscureAgeSecretKey = true;
  String? rawText;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final fileInfoNotifier = ValueNotifier<FileInfo?>(null);
  Uint8List? fileData;

  Profile get profile => widget.profile;

  @override
  void initState() {
    super.initState();
    labelController = TextEditingController(text: widget.profile.label);
    urlController = TextEditingController(text: widget.profile.url);
    portalUrlController = TextEditingController(text: widget.profile.portalUrl);
    portalLabelController = TextEditingController(
      text: widget.profile.portalLabel,
    );
    _portalSource = widget.profile.portalSource;
    urlController.addListener(_handleSubscriptionUrlChanged);
    autoUpdate = widget.isNew ? false : widget.profile.autoUpdate;
    autoUpdateDurationController = TextEditingController(
      text: widget.profile.autoUpdateDuration.inMinutes.toString(),
    );
    ageSecretKeyController = TextEditingController(
      text: widget.profile.ageSecretKey,
    );
    userAgentController = TextEditingController(text: widget.profile.userAgent);
    skipCertVerify = widget.profile.skipCertVerify;
    if (widget.isNew) {
      urlFocusNode = FocusNode();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            urlFocusNode?.requestFocus();
          }
        });
      });
    }
    if (widget.focusPortal) {
      portalFocusNode = FocusNode();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            portalFocusNode?.requestFocus();
          }
        });
      });
    }
    appPath.getProfilePath(widget.profile.id).then((path) async {
      final info = await _getFileInfo(path);
      if (mounted) fileInfoNotifier.value = info;
    });
  }

  @override
  void dispose() {
    urlController.removeListener(_handleSubscriptionUrlChanged);
    labelController.dispose();
    urlController.dispose();
    portalUrlController.dispose();
    portalLabelController.dispose();
    autoUpdateDurationController.dispose();
    ageSecretKeyController.dispose();
    userAgentController.dispose();
    fileInfoNotifier.dispose();
    urlFocusNode?.dispose();
    portalFocusNode?.dispose();
    super.dispose();
  }

  void _handleSubscriptionUrlChanged() {
    if (mounted) setState(() {});
  }

  void _handlePortalUrlChanged(String value) {
    if (_portalSource != ProfilePortalSource.manual) {
      setState(() => _portalSource = ProfilePortalSource.manual);
    }
  }

  String? get _suggestedPortalUrl {
    if (_portalSource == ProfilePortalSource.manual) return null;
    if (portalUrlController.text.trim().isNotEmpty) return null;
    return urlController.text.trim().webUrlOrigin;
  }

  Future<void> _handleConfirm() async {
    if (!_formKey.currentState!.validate()) return;
    final appController = globalState.appController;
    final portalUrl = portalUrlController.text.trim();
    final portalLabel = portalLabelController.text.trim();
    final portalChanged =
        portalUrl != this.profile.portalUrl ||
        portalLabel != this.profile.portalLabel;
    Profile profile = this.profile.copyWith(
      url: urlController.text,
      label: labelController.text.trim().isEmpty
          ? null
          : labelController.text.trim(),
      portalUrl: portalUrl,
      portalLabel: portalLabel,
      portalSource: portalChanged
          ? ProfilePortalSource.manual
          : this.profile.portalSource,
      ageSecretKey: ageSecretKeyController.text.trim().isEmpty
          ? null
          : ageSecretKeyController.text.trim(),
      autoUpdate: autoUpdate,
      autoUpdateDuration: Duration(
        minutes: int.parse(autoUpdateDurationController.text),
      ),
      skipCertVerify: skipCertVerify,
      userAgent: userAgentController.text.trim().isEmpty
          ? null
          : userAgentController.text.trim(),
    );
    if (widget.isNew) {
      final ref = appController.ref;
      ref.read(loadingProvider.notifier).value = true;
      try {
        final updatedProfile = await profile.update();
        await appController.addProfile(updatedProfile);
      } on Object catch (e) {
        if (mounted) {
          await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(text: e.formatError),
            cancelable: false,
          );
        }
        return;
      } finally {
        ref.read(loadingProvider.notifier).value = false;
      }
    } else {
      final hasUpdate = widget.profile.url != profile.url;
      if (fileData != null) {
        if (profile.type == ProfileType.url && autoUpdate) {
          final res = await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(text: appLocalizations.profileHasUpdate),
          );
          if (res == true) {
            profile = profile.copyWith(autoUpdate: false);
          }
        }
        try {
          final updatedProfile = await profile.saveFile(fileData!);
          appController.setProfileAndAutoApply(updatedProfile);
        } catch (e) {
          if (mounted) {
            await globalState.showMessage(
              title: appLocalizations.tip,
              message: TextSpan(text: e.formatError),
              cancelable: false,
            );
          }
          return;
        }
      } else if (!hasUpdate) {
        appController.setProfileAndAutoApply(profile);
      } else {
        try {
          await Future.delayed(commonDuration);
          await appController.applyProfileUrlEdit(
            profile,
            expected: widget.profile,
          );
        } on Object catch (e) {
          await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(
              text: redactDiagnosticText(
                '${profile.label ?? profile.id}: ${e.formatError}',
              ),
            ),
            cancelable: false,
          );
          return;
        }
      }
    }
    if (mounted) {
      Navigator.of(context).pop();
      if (widget.isNew && widget.context.mounted) {
        Navigator.of(widget.context).pop();
      }
    }
  }

  void _setAutoUpdate(bool value) {
    if (autoUpdate == value) return;
    setState(() {
      autoUpdate = value;
    });
  }

  Future<FileInfo?> _getFileInfo(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      return null;
    }
    final lastModified = await file.lastModified();
    final size = await file.length();
    return FileInfo(size: size, lastModified: lastModified);
  }

  Future<void> _handleSaveEdit(BuildContext context, String data) async {
    final message = await globalState.appController.safeRun<String>(() async {
      final originalMessage = await clashCore.validateConfig(
        data,
        ageSecretKey: ageSecretKeyController.text.trim(),
      );
      if (originalMessage.isEmpty) return '';
      final patched = utils.patchValidateConfig(data);
      if (patched == data) return originalMessage;
      final patchedMessage = await clashCore.validateConfig(
        patched,
        ageSecretKey: ageSecretKeyController.text.trim(),
      );
      return patchedMessage.isEmpty ? '' : originalMessage;
    }, silence: false);
    if (message?.isNotEmpty == true) {
      globalState.showMessage(
        title: appLocalizations.tip,
        message: TextSpan(text: message),
        cancelable: false,
      );
      return;
    }
    if (context.mounted) {
      Navigator.of(context).pop(utils.patchValidateConfig(data));
    }
  }

  Future<void> _editProfileFile() async {
    if (rawText == null) {
      final profilePath = await appPath.getProfilePath(widget.profile.id);
      final file = File(profilePath);
      if (await file.exists()) {
        rawText = await file.readAsString();
      }
    }
    if (!mounted) return;
    final title = widget.profile.label ?? widget.profile.id;
    final editorPage = EditorPage(
      title: title,
      content: rawText ?? '',
      onReview: (context, content) => showProfileConfigReview(
        context,
        widget.profile,
        candidateText: content,
      ),
      onSave: (context, _, content) {
        _handleSaveEdit(context, content);
      },
      onPop: (context, _, content) async {
        if (content == rawText) {
          return true;
        }
        final res = await globalState.showMessage(
          title: title,
          message: TextSpan(text: appLocalizations.hasCacheChange),
        );
        if (res == true && context.mounted) {
          _handleSaveEdit(context, content);
        } else {
          return true;
        }
        return false;
      },
    );
    final data = await BaseNavigator.push<String>(context, editorPage);
    if (data == null || !mounted) {
      return;
    }
    rawText = data;
    fileData = Uint8List.fromList(utf8.encode(data));
    fileInfoNotifier.value = fileInfoNotifier.value?.copyWith(
      size: fileData?.length ?? 0,
      lastModified: DateTime.now(),
    );
  }

  Future<void> _uploadProfileFile() async {
    final platformFile = await globalState.appController.safeRun(
      picker.pickerFile,
    );
    if (platformFile?.bytes == null || !mounted) return;
    fileData = platformFile?.bytes;
    fileInfoNotifier.value = fileInfoNotifier.value?.copyWith(
      size: fileData?.length ?? 0,
      lastModified: DateTime.now(),
    );
  }

  Future<void> _handleBack() async {
    final res = await globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(text: appLocalizations.fileIsUpdate),
    );
    if (res == true) {
      _handleConfirm();
    } else {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  void showAgeKeyGenerator() {
    globalState.showCommonDialog(child: const _AgeKeyGeneratorDialog());
  }

  Widget _buildPortalItem(BuildContext context) {
    final suggested = _suggestedPortalUrl;
    final showSource =
        _portalSource == ProfilePortalSource.subscription &&
        portalUrlController.text.trim().isNotEmpty;
    return ListItem(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.language_rounded, size: 18),
              const SizedBox(width: 8),
              Text(
                appLocalizations.subscriptionWebsite,
                style: context.textTheme.titleSmall,
              ),
              if (showSource) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    appLocalizations.subscriptionWebsiteFromSubscription,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            focusNode: portalFocusNode,
            controller: portalUrlController,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            onChanged: _handlePortalUrlChanged,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: appLocalizations.subscriptionWebsiteUrl,
              hintText: 'https://example.com',
              helperText: appLocalizations.subscriptionWebsiteHelp,
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.public, size: 18),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return null;
              if (!text.isSafeWebUrl) {
                return appLocalizations.subscriptionWebsiteInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: portalLabelController,
            textInputAction: TextInputAction.next,
            maxLength: 16,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: appLocalizations.subscriptionWebsiteLabel,
              hintText: appLocalizations.subscriptionWebsiteLabelHint,
              counterText: '',
            ),
            onChanged: (_) {
              if (_portalSource != ProfilePortalSource.manual) {
                setState(() => _portalSource = ProfilePortalSource.manual);
              }
            },
          ),
          if (suggested != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  portalUrlController.text = suggested;
                  setState(() => _portalSource = ProfilePortalSource.manual);
                },
                icon: const Icon(Icons.auto_fix_high_outlined, size: 16),
                label: Text(appLocalizations.subscriptionWebsiteSuggested),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      ListItem(
        title: TextFormField(
          textInputAction: TextInputAction.next,
          controller: labelController,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: context.l10n.name,
          ),
          validator: (String? value) {
            if (!widget.isNew && (value == null || value.isEmpty)) {
              return context.l10n.profileNameNullValidationDesc;
            }
            return null;
          },
        ),
      ),
      if (widget.profile.type == ProfileType.url || widget.isNew) ...[
        ListItem(
          title: TextFormField(
            focusNode: urlFocusNode,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.url,
            controller: urlController,
            maxLines: 5,
            minLines: 1,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: context.l10n.url,
            ),
            onEditingComplete: widget.isNew
                ? () => FocusManager.instance.primaryFocus?.unfocus()
                : null,
            validator: (String? value) {
              if (value == null || value.isEmpty) {
                return context.l10n.profileUrlNullValidationDesc;
              }
              if (!value.isUrl) {
                return context.l10n.profileUrlInvalidValidationDesc;
              }
              return null;
            },
          ),
        ),
        ListItem(
          title: TextFormField(
            key: const ValueKey('profile-user-agent'),
            controller: userAgentController,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: context.l10n.profileUserAgent,
              hintText: context.l10n.profileUserAgentHint,
              suffixIcon: PopupMenuButton<String>(
                tooltip: context.l10n.profileUserAgent,
                icon: const Icon(Icons.expand_more_rounded),
                onSelected: (value) => userAgentController.text = value,
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: '',
                    child: Text(context.l10n.profileUserAgentHint),
                  ),
                  const PopupMenuItem(value: 'Clash', child: Text('Clash')),
                  const PopupMenuItem(value: 'mihomo', child: Text('Mihomo')),
                  PopupMenuItem(value: browserUa, child: const Text('Chrome')),
                ],
              ),
            ),
            validator: (value) => Request.isValidUserAgent(value ?? '')
                ? null
                : context.l10n.profileUserAgentInvalid,
          ),
        ),
        ListItem.switchItem(
          title: Text(context.l10n.skipCertVerify),
          subtitle: Text(context.l10n.profileSkipCertVerifyHint),
          delegate: SwitchDelegate<bool>(
            value: skipCertVerify,
            onChanged: (value) => setState(() => skipCertVerify = value),
          ),
        ),
        _buildPortalItem(context),
        ListItem(
          title: TextFormField(
            textInputAction: TextInputAction.next,
            controller: ageSecretKeyController,
            obscureText: _obscureAgeSecretKey,
            maxLines: 1,
            minLines: 1,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              labelText: context.l10n.ageSecretKeyOptional,
              hintText: 'AGE-SECRET-KEY-...',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureAgeSecretKey
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _obscureAgeSecretKey = !_obscureAgeSecretKey;
                  });
                },
              ),
            ),
            validator: (String? value) {
              if (value != null && value.isNotEmpty) {
                if (!value.startsWith('AGE-SECRET-KEY-')) {
                  return context.l10n.ageSecretKeyInvalidValidationDesc;
                }
              }
              return null;
            },
          ),
        ),
        ListItem.switchItem(
          title: Text(context.l10n.autoUpdate),
          delegate: SwitchDelegate<bool>(
            value: autoUpdate,
            onChanged: _setAutoUpdate,
          ),
        ),
        if (autoUpdate)
          ListItem(
            title: TextFormField(
              textInputAction: TextInputAction.next,
              controller: autoUpdateDurationController,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: context.l10n.autoUpdateInterval,
              ),
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return context
                      .l10n
                      .profileAutoUpdateIntervalNullValidationDesc;
                }
                try {
                  int.parse(value);
                } catch (_) {
                  return context
                      .l10n
                      .profileAutoUpdateIntervalInvalidValidationDesc;
                }
                return null;
              },
            ),
          ),
      ],
      if (!widget.isNew)
        ValueListenableBuilder<FileInfo?>(
          valueListenable: fileInfoNotifier,
          builder: (_, fileInfo, _) {
            return FadeThroughBox(
              child: fileInfo == null
                  ? Container()
                  : ListItem(
                      title: Text(context.l10n.profile),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(fileInfo.desc),
                          const SizedBox(height: 8),
                          Wrap(
                            runSpacing: 6,
                            spacing: 12,
                            children: [
                              CommonChip(
                                avatar: const Icon(Icons.edit),
                                label: context.l10n.edit,
                                onPressed: _editProfileFile,
                              ),
                              CommonChip(
                                avatar: const Icon(Icons.upload),
                                label: context.l10n.upload,
                                onPressed: _uploadProfileFile,
                              ),
                              CommonChip(
                                avatar: const Icon(Icons.ios_share_rounded),
                                label: context.l10n.export,
                                onPressed: () => exportProfileFile(
                                  context,
                                  profile.copyWith(label: labelController.text),
                                  draft: fileData,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
            );
          },
        ),
    ];
    return CommonPopScope(
      onPop: () {
        if (dismissTvInputFocus()) {
          return false;
        }
        if (fileData == null) {
          return true;
        }
        _handleBack();
        return false;
      },
      child: FloatLayout(
        floatingWidget: FloatWrapper(
          child: FloatingActionButton.extended(
            heroTag: null,
            onPressed: _handleConfirm,
            label: Text(context.l10n.save),
            icon: const Icon(Icons.save),
          ),
        ),
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.separated(
              padding: kMaterialListPadding.copyWith(bottom: 72),
              itemBuilder: (_, index) {
                return items[index];
              },
              separatorBuilder: (_, _) {
                return const SizedBox(height: 24);
              },
              itemCount: items.length,
            ),
          ),
        ),
      ),
    );
  }
}

enum _AgeKeyFeedback { invalidKey, generated, failed }

class _AgeKeyGeneratorDialog extends StatefulWidget {
  const _AgeKeyGeneratorDialog();

  @override
  State<_AgeKeyGeneratorDialog> createState() => _AgeKeyGeneratorDialogState();
}

class _AgeKeyGeneratorDialogState extends State<_AgeKeyGeneratorDialog> {
  late TextEditingController _privateKeyController;
  late TextEditingController _publicKeyController;
  bool _generateFromPrivateKey = false;
  _AgeKeyFeedback? _feedback;
  Object? _generationError;

  String? get _helperText => switch (_feedback) {
    _AgeKeyFeedback.invalidKey => context.l10n.agePrivateKeyRequired,
    _AgeKeyFeedback.generated => context.l10n.ageKeyPairGeneratedSuccess,
    _AgeKeyFeedback.failed => [
      context.l10n.uiErrorAgeKeyGeneration,
      if (_generationError != null) _generationError!.formatError,
    ].join('\n'),
    null => null,
  };
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _privateKeyController = TextEditingController();
    _publicKeyController = TextEditingController();
  }

  @override
  void dispose() {
    _privateKeyController.dispose();
    _publicKeyController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    setState(() {
      _feedback = null;
    });

    final privateKey = _privateKeyController.text.trim();

    if (_generateFromPrivateKey) {
      if (privateKey.isEmpty || !privateKey.startsWith('AGE-SECRET-KEY-')) {
        setState(() {
          _feedback = _AgeKeyFeedback.invalidKey;
        });
        return;
      }

      setState(() {
        _isGenerating = true;
      });

      try {
        final result = await clashCore.convertAgeSecretKeyToPublicKey(
          privateKey,
        );
        if (!mounted) return;
        if (result.isSuccess &&
            result.data != null &&
            result.data!.isNotEmpty) {
          setState(() {
            _publicKeyController.text = result.data!;
            _feedback = null;
          });
        } else {
          setState(() {
            _feedback = _AgeKeyFeedback.invalidKey;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _feedback = _AgeKeyFeedback.invalidKey;
        });
      } finally {
        if (mounted) setState(() => _isGenerating = false);
      }
    } else {
      setState(() {
        _isGenerating = true;
      });

      try {
        final keyPair = await clashCore.generateAgeKeyPair();
        if (!mounted) return;
        final secKey = keyPair['secret-key'] ?? '';
        final pubKey = keyPair['public-key'] ?? '';

        if (secKey.isNotEmpty && pubKey.isNotEmpty) {
          setState(() {
            _privateKeyController.text = secKey;
            _publicKeyController.text = pubKey;
            _feedback = _AgeKeyFeedback.generated;
          });
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _feedback = _AgeKeyFeedback.failed;
          _generationError = e;
        });
      } finally {
        if (mounted) setState(() => _isGenerating = false);
      }
    }
  }

  Future<void> _copyToClipboard(String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      context.showNotifier(appLocalizations.copySuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: context.l10n.ageKeyGenerateTitle,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: _isGenerating ? null : _handleGenerate,
          child: Text(context.l10n.generateSecret),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          TextField(
            controller: _privateKeyController,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelText: context.l10n.agePrivateKeyLabel,
              suffixIcon: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => _copyToClipboard(_privateKeyController.text),
              ),
            ),
            onChanged: (_) {
              if (_helperText != null) {
                setState(() {
                  _feedback = null;
                });
              }
            },
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _publicKeyController,
            readOnly: true,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelText: context.l10n.agePublicKeyLabel,
              helperText: _helperText,
              helperMaxLines: 2,
              helperStyle: _feedback == _AgeKeyFeedback.invalidKey
                  ? TextStyle(color: context.colorScheme.error)
                  : (_feedback == _AgeKeyFeedback.generated
                        ? TextStyle(color: context.colorScheme.primary)
                        : null),
              suffixIcon: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => _copyToClipboard(_publicKeyController.text),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(context.l10n.generateFromPrivateKey)),
              Switch(
                value: _generateFromPrivateKey,
                onChanged: (value) {
                  setState(() {
                    _generateFromPrivateKey = value;
                    _feedback = null;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
