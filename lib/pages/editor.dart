import 'dart:convert';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/diagnostic_redaction.dart';
import 'package:fluxora/enum/enum.dart' hide Mode;
import 'package:fluxora/models/common.dart';
import 'package:fluxora/plugins/clipboard_ext.dart';
import 'package:fluxora/providers/app.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/widgets.dart';
import 'package:code_forge/code_forge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:re_highlight/languages/javascript.dart';
import 'package:re_highlight/languages/yaml.dart';
import 'package:re_highlight/re_highlight.dart' show HASH_COMMENT_MODE, Mode;
import 'package:re_highlight/styles/atom-one-dark.dart';
import 'package:re_highlight/styles/atom-one-light.dart';

typedef EditorWidgetBuilder = Widget Function();

const int _kLargeEditableLineThresholdMobile = 5800;
const int _kLargeEditableLineThresholdDesktop = 5800;

const Duration _kFindFocusDelay = Duration(milliseconds: 500);

/// item 6 (Bettbox 1.19.4) — YAML with a comment rule that only fires at the
/// start of a token.
///
/// `re_highlight`'s stock `HASH_COMMENT_MODE` is `begin: r'#'` with no
/// lookbehind, so *any* `#` in a line opens a comment. In a subscription config
/// that is not a corner case:
///
/// ```yaml
/// password: abc#def        # `#def` is part of the value, not a comment
/// ```
///
/// The rest of the line then highlights as a comment, which is exactly the
/// "comment and syntax highlighting mis-parsed" bug. The lookbehind
/// `(?<![^\s])` means "not preceded by a non-whitespace character", so `#`
/// only starts a comment at line start or after whitespace — `# comment` and
/// `  # comment` still work, `abc#def` does not.
///
/// Only YAML needs this: the JavaScript grammar comments with `//`
/// (`C_LINE_COMMENT_MODE`), which is unambiguous in that language.
/// YAML 的 `#` 注释规则，就地替换掉 stock 版本。
///
/// 之前是**新建一个 Mode 只拷 4 个字段**，其余（`aliases`、`supersetOf`、
/// `refs` 等）全部丢失。重建出来的 mode 在 re_highlight 里解析不出任何
/// scope，编辑器整页就是没有颜色的纯文本——脚本页用的是原样的
/// `langJavascript`，所以那边一直正常。
///
/// 改成就地替换 `contains` 里的注释规则，其它字段原封不动。
final _yamlWithSafeComments = _patchYamlComments();

Mode _patchYamlComments() {
  final contains = langYaml.contains;
  if (contains is List<Mode>) {
    langYaml.contains = <Mode>[
      for (final mode in contains)
        identical(mode, HASH_COMMENT_MODE)
            ? Mode(scope: 'comment', begin: r'(?<![^\s])#', end: r'$')
            : mode,
    ];
  }
  return langYaml;
}

class EditorPage extends ConsumerStatefulWidget {
  final String title;
  final String content;
  final List<Language> languages;
  final bool supportRemoteDownload;
  final bool supportFileImport;
  final bool titleEditable;
  final bool readOnly;
  final bool delayedFocus;
  final bool simple;

  /// 这次编辑是在**新建**一项（脚本 / 配置），而不是修改已有的。
  ///
  /// 之前用 `title.isEmpty` 判断"新建"，一旦导入时自动填了名字，标题就非空，
  /// 内容又和初始内容一致，保存按钮会一直是灰的——刚导入完却点不了保存。
  final bool isNew;
  final Function(BuildContext context, String title, String content)? onSave;
  final Future<void> Function(BuildContext context, String content)? onReview;
  final Future<bool> Function(
    BuildContext context,
    String title,
    String content,
  )?
  onPop;
  final void Function(String url)? onUrlImport;

  const EditorPage({
    super.key,
    required this.title,
    required this.content,
    this.titleEditable = false,
    this.readOnly = false,
    this.delayedFocus = false,
    this.simple = false,
    this.isNew = false,
    this.onSave,
    this.onReview,
    this.onPop,
    this.onUrlImport,
    this.supportRemoteDownload = false,
    this.supportFileImport = false,
    this.languages = const [Language.yaml],
  });

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  CodeForgeController? _controller;
  _EditorFindController? _findController;
  UndoRedoController? _undoController;
  late TextEditingController _titleController;
  late TextEditingController _fallbackTextController;
  final _fallbackUndoController = UndoHistoryController();
  bool _hasRustBackend = true;
  final _focusNode = FocusNode();
  late final FocusNode _titleFocusNode;
  late final FocusNode _saveButtonFocusNode;
  VoidCallback? _removePasteHandler;
  bool _lineWrap = false;
  late final int _lineCount;
  bool _isLoading = true;
  bool _isBusy = false;

  /// item 6 ④ — editor zoom, owned per page visit (never persisted). Gestures
  /// commit through [CodeForge.onZoomEnd]; the editor rebuilds with a scaled
  /// `textStyle`, so every metric follows the text.
  double _zoom = 1;

  Future<void> _chooseFontSize() async {
    var draft = _zoom;

    final result = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => GlassAlertDialog(
          title: Text(context.l10n.uiFontSize),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(draft * 100).round()}%',
                style: context.textTheme.headlineSmall,
              ),
              Slider(
                value: draft,
                min: kEditorMinZoom,
                max: kEditorMaxZoom,
                onChanged: (value) => update(() => draft = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => update(() => draft = 1),
              child: Text(context.l10n.warpStr103),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(appLocalizations.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(draft),
              child: Text(appLocalizations.confirm),
            ),
          ],
        ),
      ),
    );
    if (mounted && result != null) _handleZoomEnd(result);
  }

  void _handleZoomEnd(double zoom) {
    if (!mounted) return;
    setState(() => _zoom = zoom);
  }

  /// 只由 `simple` 决定。
  ///
  /// 之前还按行数关闭，结果订阅配置（尤其是「运行配置」预览，包含全部规则）
  /// 一超阈值就整页没有颜色。高亮是按可视行增量生成的，成本有界；真正拖慢
  /// 大文件的是折叠和参考线，那个仍然由 [_disableEditorExtras] 控制。
  bool get _disableSyntaxHighlight => widget.simple;

  /// 折叠和参考线在中等大小的文件上就开始拖慢输入，仍按较低的阈值关掉。
  bool get _disableEditorExtras =>
      widget.simple || _lineCount > _largeEditableLineThreshold;

  bool get _isLineWrapDisabled => _lineCount > _largeEditableLineThreshold;

  int get _largeEditableLineThreshold => system.isDesktop
      ? _kLargeEditableLineThresholdDesktop
      : _kLargeEditableLineThresholdMobile;

  @override
  void initState() {
    super.initState();
    _saveButtonFocusNode = FocusNode(
      onKeyEvent: (node, event) {
        if (!globalState.isAndroidTV || event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          if (widget.titleEditable && !widget.readOnly && !widget.simple) {
            _titleFocusNode.requestFocus();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
    );
    _titleFocusNode = FocusNode(
      onKeyEvent: (node, event) {
        if (!globalState.isAndroidTV || event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          if (_titleController.selection.baseOffset >=
                  _titleController.text.length ||
              _titleController.text.isEmpty) {
            _saveButtonFocusNode.requestFocus();
            return KeyEventResult.handled;
          }
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          _saveButtonFocusNode.requestFocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
    );
    _lineCount = widget.content.split('\n').length;
    _lineWrap = !widget.readOnly && !_isLineWrapDisabled;
    try {
      final controller = CodeForgeController();
      controller.useSpaceAsTab = true;
      controller.tabSize = 2;
      controller.text = widget.content;
      _controller = controller;
      _findController = _EditorFindController(controller);
      _undoController = UndoRedoController();
      _hasRustBackend = true;
    } catch (e) {
      commonPrint.log(
        'CodeForgeController init failed, using fallback editor: $e',
      );
      _hasRustBackend = false;
      _fallbackTextController = TextEditingController(text: widget.content);
    }
    _titleController = TextEditingController(text: widget.title);

    if (system.isWindows) {
      _removePasteHandler = clipboardExt.addHandler(_handleNativePaste);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) setState(() => _isLoading = false);
      if (widget.delayedFocus) {
        Future.delayed(_kFindFocusDelay, () {
          if (mounted) _focusNode.requestFocus();
        });
      }
    });
  }

  /// Handles a native paste command (Windows clipboard history) while the
  /// editor holds focus. Returns false so other handlers can take over.
  Future<bool> _handleNativePaste() async {
    if (widget.readOnly || widget.simple) return false;
    if (!_focusNode.hasFocus) return false;
    if (_hasRustBackend && _controller != null) {
      await _controller!.paste();
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _removePasteHandler?.call();
    if (_hasRustBackend && _controller != null) {
      _controller?.text = '';
      _findController?.dispose();
      _undoController?.dispose();
      _controller?.dispose();
    } else if (!_hasRustBackend) {
      _fallbackTextController.dispose();
    }
    _titleController.dispose();
    _titleFocusNode.dispose();
    _focusNode.dispose();
    _saveButtonFocusNode.dispose();
    _fallbackUndoController.dispose();
    super.dispose();
  }

  Widget _wrapTitleController(EditorWidgetBuilder builder) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _titleController,
        if (_hasRustBackend && _controller != null)
          _CodeForgeControllerListenable(_controller!)
        else
          _fallbackTextController,
      ]),
      builder: (_, _) => builder(),
    );
  }

  void _handleSearch() {
    if (_hasRustBackend && _findController != null) {
      _findController!.isReplaceMode = false;
      _findController!.isActive = true;
    }
  }

  void _handleReplace() {
    if (_hasRustBackend && _findController != null) {
      _findController!.isReplaceMode = true;
      _findController!.isActive = true;
    }
  }

  Future<void> _handleSave(BuildContext context) async {
    if (widget.onSave == null) return;
    if (widget.readOnly || widget.simple) return;
    if (_isLoading || _isBusy) return;
    final currentText = _hasRustBackend && _controller != null
        ? _controller!.text
        : _fallbackTextController.text;
    final isNewScript = widget.isNew || widget.title.isEmpty;
    if (!isNewScript &&
        currentText == widget.content &&
        _titleController.text == widget.title) {
      return;
    }
    _setBusy(true);
    try {
      await widget.onSave!(context, _titleController.text, currentText);
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    if (!mounted) return;
    setState(() => _isBusy = value);
  }

  Future<void> _withBusy(Future<void> Function() task) async {
    _setBusy(true);
    await SchedulerBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      await task();
    } finally {
      if (mounted) _setBusy(false);
    }
  }

  Future<void> _toggleLineWrap() async {
    await _withBusy(() async {
      setState(() => _lineWrap = !_lineWrap);
      await SchedulerBinding.instance.endOfFrame;
    });
  }

  Future<void> _handleImport() async {
    if (_isLoading || _isBusy) return;
    _setBusy(true);
    try {
      final option = widget.supportRemoteDownload
          ? await globalState.showCommonDialog<ImportOption>(
              child: _ImportOptionsDialog(),
            )
          : ImportOption.file;
      if (option == null) {
        return;
      }
      if (option == ImportOption.file) {
        final file = await picker.pickerFile();
        if (!mounted || file == null) {
          return;
        }
        final bytes = file.bytes;
        if (bytes == null) {
          throw const FormatException();
        }
        final res = utf8.decode(bytes);
        if (_hasRustBackend && _controller != null) {
          _controller!.text = res;
        } else {
          _fallbackTextController.text = res;
        }
        return;
      }
      final url = await globalState.showCommonDialog(
        child: InputDialog(
          title: appLocalizations.import,
          value: '',
          labelText: appLocalizations.url,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return appLocalizations.emptyTip(appLocalizations.value);
            }
            if (!value.isUrl) {
              return appLocalizations.urlTip(appLocalizations.value);
            }
            return null;
          },
        ),
      );
      if (url == null) {
        return;
      }
      final res = await request.getTextResponseForUrl(url);
      if (!mounted) return;
      if (_hasRustBackend && _controller != null) {
        _controller!.text = res.data;
      } else {
        _fallbackTextController.text = res.data;
      }
      widget.onUrlImport?.call(url);
    } catch (error) {
      if (!mounted) return;
      // File/parser exceptions can include resolver credentials or source text.
      await globalState.showMessage(
        title: context.l10n.importFailed,
        message: TextSpan(
          text: error is FormatException
              ? context.l10n.formatError
              : redactDiagnosticText(error.formatError),
        ),
        cancelable: false,
      );
    } finally {
      _setBusy(false);
    }
  }

  Mode? _languageMode() {
    if (_disableSyntaxHighlight) return null;
    final language = widget.languages.firstOrNull;
    switch (language) {
      case Language.yaml:
        return _yamlWithSafeComments;
      case Language.javaScript:
        return langJavascript;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobileView = ref.watch(isMobileViewProvider);
    final brightness = Theme.of(context).brightness;
    final readOnly = widget.readOnly || widget.simple;
    final canReplace =
        !readOnly && !_disableSyntaxHighlight && _languageMode() != null;
    List<PopupMenuItemData> menuItems() => [
      PopupMenuItemData(
        icon: Icons.text_fields_rounded,
        label: '${context.l10n.uiFontSize} · ${(_zoom * 100).round()}%',
        onPressed: _chooseFontSize,
      ),
      if (_findController != null)
        PopupMenuItemData(
          icon: Icons.search,
          label: context.l10n.search,
          onPressed: _handleSearch,
        ),
      if (canReplace && _findController != null)
        PopupMenuItemData(
          icon: Icons.find_replace,
          label: context.l10n.replace,
          onPressed: _handleReplace,
        ),
      if (!readOnly) ...[
        PopupMenuItemData(
          icon: Icons.undo,
          label: context.l10n.undo,
          onPressed:
              (_undoController?.canUndo ??
                  _fallbackUndoController.value.canUndo)
              ? () {
                  final controller = _undoController;
                  if (controller != null) {
                    controller.undo();
                  } else {
                    _fallbackUndoController.undo();
                  }
                }
              : null,
        ),
        PopupMenuItemData(
          icon: Icons.redo,
          label: context.l10n.redo,
          onPressed:
              (_undoController?.canRedo ??
                  _fallbackUndoController.value.canRedo)
              ? () {
                  final controller = _undoController;
                  if (controller != null) {
                    controller.redo();
                  } else {
                    _fallbackUndoController.redo();
                  }
                }
              : null,
        ),
      ],
      // item 6 (Bettbox 1.19.6) — select all / deselect from the editor's own
      // menu. The controller has always exposed `selectAll()`, but it was only
      // reachable from the platform selection toolbar (long-press), which is
      // awkward with a mouse and unreachable from the overflow menu.
      //
      // The two entries are mutually exclusive on `selection.isCollapsed`, so the
      // menu never offers an action that would do nothing. Same read-at-build
      // pattern as the undo/redo entries above.
      if (_hasRustBackend && _controller != null) ...[
        PopupMenuItemData(
          icon: Icons.select_all,
          label: context.l10n.selectAll,
          onPressed: _controller!.selection.isCollapsed
              ? () => _controller!.selectAll()
              : null,
        ),
        PopupMenuItemData(
          icon: Icons.deselect,
          label: context.l10n.cancelSelectAll,
          onPressed: _controller!.selection.isCollapsed
              ? null
              : () {
                  // Collapse onto the end of the current selection, which is
                  // where the caret would naturally land — `code_forge` has no
                  // dedicated deselect call.
                  final selection = _controller!.selection;
                  _controller!.setSelectionImmediately(
                    TextSelection.collapsed(offset: selection.extentOffset),
                  );
                },
        ),
      ],
      if (_hasRustBackend)
        PopupMenuItemData(
          icon: _lineWrap ? Icons.check : Icons.wrap_text,
          label: context.l10n.lineWrap,
          onPressed: _isLineWrapDisabled ? null : _toggleLineWrap,
        ),
    ];

    return CommonPopScope(
      onPop: () async {
        final currentText = _hasRustBackend && _controller != null
            ? _controller!.text
            : _fallbackTextController.text;
        if (globalState.isAndroidTV &&
            (_focusNode.hasFocus || _titleFocusNode.hasFocus)) {
          final isNewScript = widget.isNew || widget.title.isEmpty;
          final hasChanges =
              isNewScript ||
              currentText != widget.content ||
              _titleController.text != widget.title;
          final canSave =
              hasChanges &&
              widget.onSave != null &&
              !widget.simple &&
              !widget.readOnly;
          if (canSave) {
            _saveButtonFocusNode.requestFocus();
            return false;
          }
        }
        if (widget.onPop == null) {
          return true;
        }
        final res = await widget.onPop!(
          context,
          _titleController.text,
          currentText,
        );
        if (res && context.mounted) {
          return true;
        }
        return false;
      },
      child: CallbackShortcuts(
        bindings: readOnly
            ? const {}
            : {
                const SingleActivator(
                  LogicalKeyboardKey.keyS,
                  control: true,
                ): () =>
                    _handleSave(context),
                const SingleActivator(
                  LogicalKeyboardKey.keyS,
                  meta: true,
                ): () =>
                    _handleSave(context),
              },
        child: AbsorbPointer(
          absorbing: _isBusy || _isLoading,
          child: CommonScaffold(
            appBar: AppBar(
              title: !widget.titleEditable || readOnly
                  ? Text(
                      widget.title.isEmpty
                          ? context.l10n.unnamed
                          : widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : TextField(
                      focusNode: _titleFocusNode,
                      enabled: widget.titleEditable && !readOnly,
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) {
                        _saveButtonFocusNode.requestFocus();
                      },
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: context.l10n.unnamed,
                      ),
                      style: context.textTheme.titleLarge,
                      autofocus: false,
                    ),
              actions: genActions([
                if (widget.onReview != null)
                  IconButton(
                    key: const ValueKey('editor-config-review'),
                    onPressed: _isLoading
                        ? null
                        : () => widget.onReview!(
                            context,
                            _hasRustBackend && _controller != null
                                ? _controller!.text
                                : _fallbackTextController.text,
                          ),
                    tooltip: context.l10n.preview,
                    icon: const Icon(Icons.fact_check_outlined),
                  ),
                if (widget.onSave != null && !readOnly)
                  _wrapTitleController(() {
                    final isNewScript = widget.isNew || widget.title.isEmpty;
                    final currentContent =
                        _hasRustBackend && _controller != null
                        ? _controller!.text
                        : _fallbackTextController.text;
                    final canSave =
                        !_isLoading &&
                        (isNewScript ||
                            currentContent != widget.content ||
                            _titleController.text != widget.title);
                    return IconButton(
                      focusNode: _saveButtonFocusNode,
                      style: globalState.isAndroidTV
                          ? ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith((
                                states,
                              ) {
                                if (states.contains(WidgetState.focused)) {
                                  return context.colorScheme.primary.withValues(
                                    alpha: 0.2,
                                  );
                                }
                                return null;
                              }),
                              side: WidgetStateBorderSide.resolveWith((states) {
                                if (states.contains(WidgetState.focused)) {
                                  return BorderSide(
                                    color: context.colorScheme.primary,
                                    width: 2,
                                  );
                                }
                                return null;
                              }),
                            )
                          : null,
                      onPressed: canSave ? () => _handleSave(context) : null,
                      tooltip: context.l10n.save,
                      icon: const Icon(Icons.save_sharp),
                    );
                  }),
                if ((widget.supportRemoteDownload ||
                        widget.supportFileImport) &&
                    !readOnly)
                  IconButton(
                    onPressed: _isLoading ? null : _handleImport,
                    tooltip: widget.supportRemoteDownload
                        ? context.l10n.download
                        : context.l10n.importFile,
                    icon: const Icon(Icons.arrow_downward),
                  ),
                CommonPopupBox(
                  targetBuilder: (open) {
                    return IconButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              open(offset: const Offset(-20, 20));
                            },
                      tooltip: context.l10n.more,
                      icon: const Icon(Icons.more_vert),
                    );
                  },
                  popup: Builder(
                    builder: (_) => CommonPopupMenu(items: menuItems()),
                  ),
                ),
              ]),
            ),
            body: Stack(
              children: [
                if (!_isLoading)
                  if (_hasRustBackend && _controller != null)
                    RepaintBoundary(
                      child: CodeForge(
                        controller: _controller!,
                        focusNode: _focusNode,
                        findController: _findController,
                        undoController: _undoController,
                        readOnly: readOnly,
                        lineWrap: _lineWrap,
                        zoom: _zoom,
                        onZoomEnd: _handleZoomEnd,
                        enableFolding: !_disableEditorExtras,
                        enableGuideLines: !_disableEditorExtras,
                        enableGutter: true,
                        enableGutterDivider: false,
                        enableLocalSuggestions: true,
                        enableKeyboardSuggestions: true,
                        enableMagnifier: true,
                        language: _languageMode(),
                        languageId: switch (widget.languages.firstOrNull) {
                          Language.yaml => 'yaml',
                          Language.javaScript => 'javascript',
                          _ => null,
                        },
                        blockCommentLabel: context.l10n.blockComment,
                        editorTheme: brightness == Brightness.dark
                            ? atomOneDarkTheme
                            : atomOneLightTheme,
                        textStyle: TextStyle(
                          fontFamily: FontFamily.jetBrainsMono.value,
                          fontSize:
                              (context.textTheme.bodyLarge?.fontSize?.ap ??
                                  14) *
                              _zoom,
                        ),
                        innerPadding: const EdgeInsets.only(right: 16),
                        finderBuilder: (context, controller) => FindPanel(
                          controller: controller,
                          readOnly: readOnly,
                          isMobileView: isMobileView,
                        ),
                        scrollbarDecoration: ScrollbarDecoration(
                          showLineNumberIndicator: false,
                          thumbVisibility: false,
                          thickness: 8,
                          thumbColor: context.colorScheme.onSurface.withAlpha(
                            100,
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: TextField(
                        controller: _fallbackTextController,
                        undoController: _fallbackUndoController,
                        focusNode: _focusNode,
                        readOnly: readOnly,
                        maxLines: null,
                        expands: true,
                        keyboardType: TextInputType.multiline,
                        style: TextStyle(
                          fontFamily: FontFamily.jetBrainsMono.value,
                          fontSize:
                              (context.textTheme.bodyLarge?.fontSize?.ap ??
                                  14) *
                              _zoom,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                if (_isBusy || _isLoading)
                  Positioned.fill(
                    child: Container(
                      color: context.colorScheme.surface.withAlpha(200),
                      child: Center(
                        child: SyncedLoading(
                          size: 36,
                          child: CircularProgressIndicator(
                            color: context.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditorFindController extends FindController {
  _EditorFindController(super.codeController);

  final ValueNotifier<bool> isOpenNotifier = ValueNotifier<bool>(false);

  @override
  set isActive(bool value) {
    if (value == isActive) return;
    super.isActive = value;
    isOpenNotifier.value = value;
  }
}

class FindPanel extends StatelessWidget implements PreferredSizeWidget {
  final FindController controller;
  final bool readOnly;
  final bool isMobileView;

  const FindPanel({
    super.key,
    required this.controller,
    required this.readOnly,
    required this.isMobileView,
  });

  @override
  Size get preferredSize {
    if (!controller.isActive) return Size.zero;
    final baseRows = isMobileView ? 2 : 1;
    final totalRows =
        baseRows + (!readOnly && controller.isReplaceMode ? 1 : 0);
    final calculatedHeight = totalRows * 36.0 + (totalRows - 1) * 6.0 + 26.0;
    return Size(double.infinity, calculatedHeight);
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.isActive) {
      return const SizedBox(width: 0, height: 0);
    }
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withAlpha(220),
          borderRadius: BorderRadius.circular(FluxoraRadius.md),
          border: Border.all(
            color: colorScheme.outlineVariant.withAlpha(120),
            width: 1,
          ),
          boxShadow: FluxoraElevation.of(colorScheme.brightness).raised,
        ),
        child: _buildFindInputView(context),
      ),
    );
  }

  Widget _buildFindInputView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showReplace = !readOnly && controller.isReplaceMode;
    final resultText = controller.matchCount == 0
        ? appLocalizations.none
        : controller.hasMoreMatches
        ? '${controller.currentMatchIndex + 1}/1000+'
        : '${controller.currentMatchIndex + 1}/${controller.matchCount}';

    final topBar = SizedBox(
      height: 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!isMobileView) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: _buildFindInput(context),
            ),
            const SizedBox(width: 10),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(FluxoraRadius.sm),
              border: Border.all(
                color: colorScheme.outlineVariant.withAlpha(80),
              ),
            ),
            child: Text(
              resultText,
              style: context.textTheme.labelMedium?.copyWith(
                color: controller.matchCount == 0
                    ? colorScheme.onSurfaceVariant.withAlpha(150)
                    : colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 6,
              children: [
                _buildIconButton(
                  onPressed: controller.matchCount == 0
                      ? null
                      : controller.previous,
                  icon: Icons.keyboard_arrow_up,
                ),
                _buildIconButton(
                  onPressed: controller.matchCount == 0
                      ? null
                      : controller.next,
                  icon: Icons.keyboard_arrow_down,
                ),
                if (isMobileView && showReplace) ...[
                  _buildIconButton(
                    onPressed: controller.matchCount == 0
                        ? null
                        : controller.replace,
                    icon: Icons.find_replace,
                    tooltip: appLocalizations.replace,
                  ),
                  _buildIconButton(
                    onPressed: controller.matchCount == 0
                        ? null
                        : controller.replaceAll,
                    icon: Icons.published_with_changes,
                    tooltip: appLocalizations.replaceAll,
                  ),
                ],
                if (!readOnly)
                  _buildIconButton(
                    onPressed: () => controller.toggleReplaceMode(),
                    icon: controller.isReplaceMode
                        ? Icons.unfold_less
                        : Icons.unfold_more,
                    tooltip: appLocalizations.replace,
                  ),
                const SizedBox(width: 2),
                IconButton.filledTonal(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => controller.isActive = false,
                  style: ButtonStyle(
                    backgroundColor: WidgetStatePropertyAll(
                      colorScheme.errorContainer.withAlpha(160),
                    ),
                    foregroundColor: WidgetStatePropertyAll(
                      colorScheme.onErrorContainer,
                    ),
                    padding: const WidgetStatePropertyAll(EdgeInsets.all(0)),
                  ),
                  icon: const Icon(Icons.close, size: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isMobileView) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topBar,
          const SizedBox(height: 6),
          _buildFindInput(context),
          if (showReplace) ...[
            const SizedBox(height: 6),
            _buildReplaceInput(context),
          ],
        ],
      );
    }

    if (showReplace) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topBar,
          const SizedBox(height: 6),
          _buildReplaceRow(context),
        ],
      );
    }

    return topBar;
  }

  Widget _buildReplaceRow(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: _buildReplaceInput(context),
          ),
          const SizedBox(width: 10),
          _buildIconButton(
            onPressed: controller.matchCount == 0 ? null : controller.replace,
            icon: Icons.find_replace,
            tooltip: appLocalizations.replace,
          ),
          _buildIconButton(
            onPressed: controller.matchCount == 0
                ? null
                : controller.replaceAll,
            icon: Icons.published_with_changes,
            tooltip: appLocalizations.replaceAll,
          ),
        ],
      ),
    );
  }

  Stack _buildFindInput(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        _buildTextField(
          context: context,
          hintText: appLocalizations.search,
          prefixIcon: Icons.search,
          onSubmitted: () {
            if (controller.matchCount == 0) {
              return;
            }
            controller.next();
            controller.findInputFocusNode.requestFocus();
          },
          controller: controller.findInputController,
          focusNode: controller.findInputFocusNode,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 6,
          children: [
            _buildCheckText(
              context: context,
              text: 'Aa',
              isSelected: controller.caseSensitive,
              onPressed: controller.toggleCaseSensitive,
            ),
            _buildCheckText(
              context: context,
              text: '.*',
              isSelected: controller.isRegex,
              onPressed: controller.toggleRegex,
            ),
            const SizedBox(width: 4),
          ],
        ),
      ],
    );
  }

  Widget _buildReplaceInput(BuildContext context) {
    return _buildTextField(
      context: context,
      hintText: appLocalizations.replace,
      prefixIcon: Icons.find_replace,
      onSubmitted: () {
        if (controller.matchCount == 0) return;
        controller.replace();
        controller.replaceInputFocusNode.requestFocus();
      },
      controller: controller.replaceInputController,
      focusNode: controller.replaceInputFocusNode,
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required FocusNode focusNode,
    required VoidCallback onSubmitted,
    String? hintText,
    IconData? prefixIcon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      height: 36,
      child: TextField(
        maxLines: 1,
        focusNode: focusNode,
        style: context.textTheme.bodyMedium,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: colorScheme.surface,
          prefixIcon: prefixIcon != null
              ? Icon(
                  prefixIcon,
                  size: 16,
                  color: colorScheme.onSurfaceVariant.withAlpha(160),
                )
              : null,
          prefixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 36,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FluxoraRadius.inputCompact),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant.withAlpha(100),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FluxoraRadius.inputCompact),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant.withAlpha(100),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(FluxoraRadius.inputCompact),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          hintText: hintText,
          hintStyle: context.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant.withAlpha(120),
          ),
        ),
        onSubmitted: (_) {
          onSubmitted();
        },
        controller: controller,
      ),
    );
  }

  Widget _buildCheckText({
    required BuildContext context,
    required String text,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      width: 28,
      height: 24,
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHigh,
        borderRadius: FluxoraRadius.smAll,
        border: Border.all(
          color: isSelected
              ? colorScheme.primary.withAlpha(120)
              : colorScheme.outlineVariant.withAlpha(60),
        ),
      ),
      child: InkWell(
        borderRadius: FluxoraRadius.smAll,
        onTap: onPressed,
        child: Center(
          child: Text(
            text,
            style: context.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    VoidCallback? onPressed,
    String? tooltip,
  }) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      tooltip: tooltip,
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
        minimumSize: WidgetStatePropertyAll(Size(28, 28)),
      ),
      icon: Icon(icon, size: 18),
    );
  }
}

class _CodeForgeControllerListenable extends Listenable {
  _CodeForgeControllerListenable(this._controller);

  final CodeForgeController _controller;

  @override
  void addListener(VoidCallback listener) => _controller.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _controller.removeListener(listener);
}

class _ImportOptionsDialog extends StatefulWidget {
  const _ImportOptionsDialog();

  @override
  State<_ImportOptionsDialog> createState() => _ImportOptionsDialogState();
}

class _ImportOptionsDialogState extends State<_ImportOptionsDialog> {
  void _handleOnTab(ImportOption value) {
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: context.l10n.import,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Wrap(
        children: [
          ListItem(
            onTap: () {
              _handleOnTab(ImportOption.url);
            },
            title: Text(context.l10n.importUrl),
          ),
          ListItem(
            onTap: () {
              _handleOnTab(ImportOption.file);
            },
            title: Text(context.l10n.importFile),
          ),
        ],
      ),
    );
  }
}
