/// Adapted from Bettbox v1.19.6 TV QR import. The web page now provides
/// instructions only. A paired Fluxora phone sends an authenticated payload.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fluxora/common/common.dart';
import 'package:fluxora/l10n/intl/messages_all.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/tv_pairing.dart';
import 'package:fluxora/state.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

export 'package:fluxora/services/tv_pairing.dart';

class TvQrImportDialog extends StatefulWidget {
  const TvQrImportDialog({super.key});
  @override
  State<TvQrImportDialog> createState() => _TvQrImportDialogState();
}

class _TvQrImportDialogState extends State<TvQrImportDialog> {
  HttpServer? _server;
  Timer? _timer;
  TvReceiver? _receiver;
  String? _code;
  String? _status;
  Completer<bool>? _approval;
  TvUploadPayload? _pending;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _close() {
    _timer?.cancel();
    _receiver?.close();
    if (_approval?.isCompleted == false) _approval!.complete(false);
    _approval = null;
    _pending = null;
    _code = null;
    unawaited(_server?.close(force: true));
    _server = null;
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  Future<void> _start() async {
    _close();
    _status = null;
    try {
      final address = await utils.getLocalIpAddress();
      if (!mounted) return;
      if (address == null) throw const FormatException();
      final server = await HttpServer.bind(address, 0);
      if (!mounted) {
        await server.close(force: true);
        return;
      }
      _server = server;
      final pairing = await TvPairing.create(address, server.port);
      final code = await pairing.code();
      if (!mounted) return;
      final receiver = TvReceiver(pairing);
      _receiver = receiver;
      setState(() => _code = code);
      _timer = Timer(const Duration(minutes: 2), () {
        if (!mounted || _adding) return;
        _close();
        setState(() => _status = context.l10n.expired);
      });
      server.listen((request) => _handle(receiver, request));
    } catch (_) {
      _close();
      if (mounted) setState(() => _status = context.l10n.tvScanNoNetwork);
    }
  }

  Future<bool> _confirm(TvUploadPayload payload) {
    final approval = Completer<bool>();
    setState(() {
      _code = null;
      _approval = approval;
      _pending = payload;
    });
    return approval.future;
  }

  Future<void> _import(TvUploadPayload payload) async {
    _timer?.cancel();
    setState(() {
      _adding = true;
      _pending = null;
    });
    final profile = payload.isFile
        ? await Profile.normal(
            label: payload.name,
          ).saveFileWithString(payload.content)
        : await Profile.normal(url: payload.url).update();
    await globalState.appController.addProfile(profile);
    if (!await profile.check()) throw const FileSystemException();
  }

  Future<void> _handle(TvReceiver receiver, HttpRequest request) async {
    final response = request.response;
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    bool? result;
    try {
      if (request.method == 'GET' && request.uri.path == '/') {
        response.headers.contentType = ContentType.html;
        response.write(await buildTvImportHtml());
      } else if (request.method == 'POST' &&
          request.uri.path == '/v1' &&
          request.headers.contentType?.mimeType == 'application/octet-stream') {
        final verdict = await receiver.receive(request, _confirm, (
          payload,
        ) async {
          await _import(payload);
          result = true;
        });
        if (verdict != null) {
          result ??= false;
          response.headers.contentType = ContentType.binary;
          response.add(verdict.concatenation());
        } else {
          response.statusCode = HttpStatus.gone;
        }
      } else {
        response.statusCode = HttpStatus.notFound;
      }
    } catch (_) {
      response.statusCode = HttpStatus.badRequest;
    } finally {
      try {
        await response.close().timeout(const Duration(seconds: 3));
      } catch (_) {}
      if (result != null &&
          mounted &&
          receiver == _receiver &&
          _server != null) {
        _close();
        setState(() {
          _adding = false;
          _status = result == true
              ? context.l10n.success
              : context.l10n.importFailed;
        });
        if (result == true) globalState.appController.toProfiles();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final payload = _pending;
    final status = _status;
    return PopScope(
      canPop: !_adding,
      child: AlertDialog(
        scrollable: true,
        title: Text(payload == null ? t.tvPushTitle : t.confirmImport),
        content: TvPairingContent(
          adding: _adding,
          code: _code,
          payload: payload,
          status: status,
        ),
        actions: [
          if (!_adding)
            TextButton(
              autofocus: true,
              onPressed: () {
                if (payload != null) {
                  _declineOrApprove(false);
                } else {
                  Navigator.of(context).pop();
                }
              },
              child: Text(payload == null ? t.close : t.cancel),
            ),
          if (payload != null)
            FilledButton(
              onPressed: () => _declineOrApprove(true),
              child: Text(t.confirmImport),
            ),
          if (status != null && status != t.success)
            FilledButton(
              onPressed: () {
                setState(() {
                  _status = null;
                });
                _start();
              },
              child: Text(t.retry),
            ),
        ],
      ),
    );
  }

  void _declineOrApprove(bool approve) {
    if (_approval?.isCompleted == false) {
      _approval!.complete(approve);
    }
  }
}

class TvPairingContent extends StatelessWidget {
  const TvPairingContent({
    super.key,
    this.adding = false,
    this.code,
    this.payload,
    this.status,
  });
  final bool adding;
  final String? code;
  final TvUploadPayload? payload;
  final String? status;

  String formatSize(String text) => '${utf8.encode(text).length} B';

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final pending = payload;
    final status = this.status;
    return SizedBox(
      width: 500,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (adding || (code == null && pending == null && status == null))
            const LinearProgressIndicator()
          else if (pending != null) ...[
            Text(
              pending.isFile ? t.tvLocalFile : t.tvSubscriptionUrl,
              style: context.textTheme.titleMedium,
            ),
            if (pending.isFile) Text(formatSize(pending.content)),
            const SizedBox(height: 12),
            Text(t.tvPairConfirm),
          ] else if (status != null)
            Text(status)
          else ...[
            // AlertDialog requests intrinsic height. QrImageView's
            // LayoutBuilder cannot answer that query on its own.
            SizedBox.square(
              dimension: 218,
              child: ExcludeSemantics(
                child: QrImageView(data: code!, backgroundColor: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Text(t.tvScanStep1),
            Text(t.tvPairInstructions),
          ],
        ],
      ),
    );
  }
}

class TvSendDialog extends StatefulWidget {
  const TvSendDialog({super.key, required this.pairing});
  final TvPairing pairing;
  @override
  State<TvSendDialog> createState() => _TvSendDialogState();
}

class _TvSendDialogState extends State<TvSendDialog> {
  final _url = TextEditingController();
  TvUploadPayload? _file;
  String? _message;
  bool _sending = false;
  bool _finished = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    try {
      final file = await picker.pickerFile(
        withData: false,
        allowedExtensions: ['yaml', 'yml'],
      );
      if (!mounted || file == null) return;
      if (file.size > tvProfileLimit || file.path == null) {
        throw const FormatException();
      }
      final bytes = await File(file.path!)
          .openRead(0, tvProfileLimit + 1)
          .fold<List<int>>([], (buf, b) => buf..addAll(b));
      final payload = parseTvUploadPayload({
        'content': utf8.decode(bytes),
        'name': file.name,
      }).payload;
      if (payload == null) throw const FormatException();
      if (mounted) {
        setState(() {
          _url.clear();
          _file = payload;
          _message = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _file = null;
          _message = context.l10n.tvReadFailed;
        });
      }
    }
  }

  Future<void> _send() async {
    final payload = _file ?? parseTvUploadPayload({'url': _url.text}).payload;
    if (payload == null) {
      setState(() => _message = context.l10n.profileUrlInvalidValidationDesc);
      return;
    }
    setState(() {
      _sending = true;
      _message = context.l10n.tvPairSending;
    });
    var ok = false;
    try {
      ok = await widget.pairing.send(payload);
    } catch (_) {}
    if (mounted) {
      setState(() {
        _finished = true;
        _sending = false;
        _file = null;
        _url.clear();
        _message = ok ? context.l10n.success : context.l10n.tvPairNotConfirmed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(t.tvPushTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_finished && !_sending) ...[
            Text(t.tvPairLimits),
            if (_file == null)
              TextField(
                controller: _url,
                autocorrect: false,
                enableSuggestions: false,
                obscureText: true,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: t.tvSubscriptionUrlLabel,
                ),
              ),
            TextButton.icon(
              onPressed: _file == null
                  ? _pick
                  : () => setState(() => _file = null),
              icon: Icon(_file == null ? Icons.attach_file : Icons.close),
              label: Text(_file == null ? t.tvPickFile : t.tvLocalFile),
            ),
          ],
          if (_sending) const LinearProgressIndicator(),
          if (_message != null) Text(_message!),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.close),
        ),
        if (!_finished && !_sending)
          FilledButton(onPressed: _send, child: Text(t.tvPushToTv)),
      ],
    );
  }
}

Future<String> buildTvImportHtml() async {
  final selected = Intl.getCurrentLocale();
  final translations = <String, Map<String, String>>{};
  for (final tag in ['en', 'zh_CN', 'zh_TC', 'ja', 'ko', 'ru', 'fa']) {
    await initializeMessages(tag);
    translations[tag] = Intl.withLocale(
      tag,
      () => {
        'title': appLocalizations.tvPushTitle,
        'subtitle': appLocalizations.tvPairInstructions,
        'errCannotConnect': appLocalizations.tvPushConnectFailed,
        'errInvalidRequest': appLocalizations.tvInvalidRequest,
      },
    );
  }
  final locale = translations.containsKey(selected) ? selected : 'en';
  final t = translations[locale]!;
  String html(String key) => const HtmlEscape().convert(t[key]!);
  final encoded = jsonEncode(translations).replaceAll('<', r'\u003c');
  return '''<!DOCTYPE html>
<html lang="$locale" dir="${locale == 'fa' ? 'rtl' : 'ltr'}">
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${html('title')}</title>
<main><h1>${html('title')}</h1><p>${html('subtitle')}</p></main>
<script>const I18N = $encoded;</script>
</html>''';
}
