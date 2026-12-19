import 'package:fluxora/widgets/list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('selection rows announce state and expose only enabled actions', (
    tester,
  ) async {
    bool? checked;
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Column(
            children: [
              ListItem.checkbox(
                title: const Text('Application'),
                delegate: CheckboxDelegate(onChanged: (v) => checked = v),
              ),
              ListItem<int>.radio(
                title: const Text('Backup'),
                delegate: RadioDelegate<int>(
                  value: 2,
                  groupValue: 2,
                  onChanged: (v) => selected = v,
                ),
              ),
              const ListItem.checkbox(
                title: Text('Locked'),
                delegate: CheckboxDelegate(value: true),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Application')),
      isSemantics(
        label: 'Application',
        hasCheckedState: true,
        isChecked: false,
        isInMutuallyExclusiveGroup: false,
        isButton: false,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Backup')),
      isSemantics(
        label: 'Backup',
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        isButton: false,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Locked')),
      isSemantics(isChecked: true, isEnabled: false, hasTapAction: false),
    );
    await tester.tap(find.text('Application'));
    await tester.tap(find.text('Backup'));
    expect(checked, isTrue);
    expect(selected, 2);
  });
}
