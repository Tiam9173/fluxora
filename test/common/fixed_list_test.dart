import 'package:fluxora/common/fixed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'copyWith keeps the source and its cached list snapshot independent',
    () {
      final source = FixedList<int>(3, list: [1, 2]);
      final cachedSourceList = source.list;

      final copy = source.copyWith()..add(3);

      expect(source.length, 2);
      expect(source.list, [1, 2]);
      expect(identical(source.list, cachedSourceList), isTrue);
      expect(copy.list, [1, 2, 3]);

      copy.clear();
      expect(source.list, [1, 2]);
      expect(copy.list, isEmpty);
    },
  );

  test('copyWith preserves capacity and truncates only the new list', () {
    final source = FixedList<int>(2, list: [1, 2]);
    final copy = source.copyWith()..add(3);

    expect(source.list, [1, 2]);
    expect(copy.list, [2, 3]);
  });
}
