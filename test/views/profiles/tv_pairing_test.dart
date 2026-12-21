import 'dart:async';
import 'dart:convert';

import 'package:fluxora/views/profiles/tv_qr_import_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cryptography/cryptography.dart';

void main() {
  const canary = 'synthetic-test-marker-2026';
  late TvPairing tv;
  late TvPairing phone;
  late TvUploadPayload link;
  late SecretBox request;
  late TvReceiver receiver;
  var imports = 0, previews = 0;
  Future<bool> accept(TvUploadPayload payload) async {
    previews++;
    return true;
  }

  Future<void> add(TvUploadPayload payload) async {
    imports++;
  }

  Stream<List<int>> stream() => Stream.value(request.concatenation());
  setUp(() async {
    tv = await TvPairing.create('192.168.5.2', 9000);
    phone = TvPairing.parse(await tv.code());
    receiver = TvReceiver(tv);
    link = parseTvUploadPayload({
      'url': 'https://example.test/sub?token=$canary',
    }).payload!;
    request = await phone.seal(link);
    imports = previews = 0;
  });

  test(
    'pairing only accepts local addresses, HTTPS links and YAML files',
    () async {
      final code = await tv.code();
      for (final host in [
        '127.0.0.1',
        '169.254.169.254',
        '8.8.8.8',
        'internal.invalid',
      ]) {
        expect(
          () => TvPairing.parse((code).replaceFirst('192.168.5.2', host)),
          throwsFormatException,
        );
      }
      for (final bad in [
        {'url': 'http://example.test'},
        {'url': false},
        {'content': 'dns: {}', 'name': '../test.yaml'},
        {'content': 'dns: {}', 'name': 'test.txt'},
        {'content': 'z' * (tvProfileLimit + 1)},
      ]) {
        expect(parseTvUploadPayload(bad).payload, isNull);
      }
    },
  );

  test(
    'wire request is sealed, one use, import precedes authenticated receipt',
    () async {
      expect(
        utf8.decode(request.concatenation(), allowMalformed: true),
        isNot(contains(canary)),
      );
      final gate = Completer<void>();
      final entered = Completer<void>();
      final receipt = receiver.receive(stream(), accept, (payload) async {
        expect(payload, link);
        entered.complete();
        await gate.future;
        imports++;
      });
      await entered.future;
      expect(await receiver.receive(stream(), accept, add), isNull);
      expect(imports, 0);
      gate.complete();
      final reply = (await receipt)!;
      expect(await phone.verify(request, reply), isTrue);
      expect(await receiver.receive(stream(), accept, add), isNull);
      expect(previews, 1);
      expect(imports, 1);
      await expectLater(
        phone.verify(await phone.seal(link), reply),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );

  test(
    'unverified, malformed and oversized frames cannot request approval',
    () async {
      final fake = (await TvPairing.create('192.168.5.2', 9000));
      await expectLater(
        receiver.receive(
          Stream.value((await fake.seal(link)).concatenation()),
          accept,
          add,
        ),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
      await expectLater(
        receiver.receive(
          Stream.value(List.filled(tvProfileLimit + 30, 1)),
          accept,
          add,
        ),
        throwsFormatException,
      );
      final invalid = parseTvUploadPayload({
        'content': 'error: not a profile',
      }).payload!;
      final body = await phone.seal(invalid);
      await expectLater(
        receiver.receive(Stream.value(body.concatenation()), accept, add),
        throwsFormatException,
      );
      expect(imports, 0);
      expect(previews, 0);
      final valid = await phone.seal(
        parseTvUploadPayload({'content': 'rules: [ ]'}).payload!,
      );
      expect((await tv.open(valid)).isFile, isTrue);
    },
  );

  test(
    'closed and expired receivers never import, including pending approval',
    () async {
      final expired = TvReceiver(tv, lifetime: Duration.zero);
      expect(await expired.receive(stream(), accept, add), isNull);
      final reply = await receiver.receive(stream(), (_) async {
        receiver.close();
        return true;
      }, add);
      expect(await phone.verify(request, reply!), isFalse);
      expect(await receiver.receive(stream(), accept, add), isNull);
      expect(imports, 0);
    },
  );

  test(
    'cancel and failed import never report success or allow reuse',
    () async {
      for (final approved in [false, true]) {
        final trial = TvReceiver(tv);
        final reply = await trial.receive(stream(), (_) async => approved, (
          _,
        ) async {
          imports++;
          throw StateError(canary);
        });
        expect(await phone.verify(request, reply!), isFalse);
        expect(await trial.receive(stream(), accept, add), isNull);
      }
      expect(imports, 1);
    },
  );
}
