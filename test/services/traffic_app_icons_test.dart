import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/models/models.dart';
import 'package:fluxora/services/traffic_app_icons.dart';

void main() {
  const win =
      'd5c114f62e8e3be682d195d9bf56ee91d64c3f1c1afe953725a20a2f30e0fad8';
  const mac =
      'de07301d9061e5a4d237d85ce0128e300e6d1fb27819fb4a4d8272fc21703b62';
  const linux =
      '894e5e369ac77cd179443745c12c1cb59bd3d599349fc71e6c52761050332b44';
  test(
    'Windows normalizes exactly as Core while preserving the local source',
    () {
      final paths = trafficProcessIconPaths(
        [
          const Metadata(processPath: r'C:\Apps\old\..\Demo.EXE'),
          const Metadata(uid: 42, processPath: r'C:\Apps\Demo.EXE'),
          const Metadata(processPath: r'C:\Other\Demo.EXE'),
        ],
        {win},
        'windows',
      );
      expect(paths, {win: r'C:\Apps\Demo.EXE'});
    },
  );
  test(
    'macOS uses Darwin identity and Linux keeps case-sensitive full paths',
    () {
      expect(
        trafficProcessIconPaths(
          [
            const Metadata(
              uid: 501,
              processPath: '/Applications/Demo.app/Contents/MacOS/Demo',
            ),
          ],
          {mac},
          'macos',
        ),
        {mac: '/Applications/Demo.app/Contents/MacOS/Demo'},
      );
      expect(
        trafficProcessIconPaths(
          [
            const Metadata(uid: 1000, processPath: '/usr/bin/Demo'),
            const Metadata(uid: 1000, processPath: '/usr/bin/./demo'),
          ],
          {linux},
          'linux',
        ),
        {linux: '/usr/bin/demo'},
      );
    },
  );
  test('never resolves by basename, another UID or untrusted network path', () {
    final inputs = [
      const Metadata(processPath: 'demo.exe'),
      const Metadata(processPath: r'\\server\share\demo.exe'),
      const Metadata(processPath: r'\\?\C:\Apps\demo.exe'),
      const Metadata(uid: 1, processPath: r'C:\Apps\demo.exe'),
      const Metadata(processPath: 'C:\\Apps\\demo.exe\x00extra'),
    ];
    expect(trafficProcessIconPaths(inputs, {win}, 'windows'), isEmpty);
    expect(trafficProcessIconPaths(inputs, {win}, 'android'), isEmpty);
    expect(trafficProcessIconPaths(inputs, {}, 'windows'), isEmpty);
  });
}
