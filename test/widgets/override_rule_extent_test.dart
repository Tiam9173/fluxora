import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/state.dart';
import 'package:fluxora/widgets/scroll.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'override rules remain scrollable after the size cache is cleared',
    (tester) async {
      final previous = globalState.computeHeightMapCache;
      globalState.computeHeightMapCache = {};
      addTearDown(() => globalState.computeHeightMapCache = previous);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: CustomScrollView(
            controller: scroll,
            slivers: [
              CacheItemExtentSliverReorderableList(
                tag: CacheTag.rules,
                itemCount: 100,
                keyBuilder: (i) => 'rule-$i',
                itemExtentBuilder: (_) => 50,
                itemBuilder: (_, i) => Text('rule-$i', key: ValueKey(i)),
                onReorder: (_, _) {},
              ),
            ],
          ),
        ),
      );
      expect(find.text('rule-0'), findsOneWidget);
      globalState.computeHeightMapCache = {};
      scroll.jumpTo(2000);
      await tester.pump();
      expect(find.text('rule-40'), findsOneWidget);
    },
  );
}
