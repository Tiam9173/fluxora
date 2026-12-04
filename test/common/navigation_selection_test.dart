import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxora/common/navigation.dart';
import 'package:fluxora/enum/enum.dart';
import 'package:fluxora/models/models.dart';

void main() {
  final mobileItems = [
    for (final entry in const [
      (PageLabel.dashboard, Icons.dashboard),
      (PageLabel.proxies, Icons.hub),
      (PageLabel.profiles, Icons.folder),
      (PageLabel.tools, Icons.tune),
    ])
      NavigationItem(
        icon: Icon(entry.$2),
        label: entry.$1,
        builder: (_) => const SizedBox.shrink(),
      ),
  ];

  test('a hidden mobile destination selects its More tab', () {
    expect(
      navigationIndexForPage(PageLabel.connections, mobileItems),
      3,
    );
  });

  test('a visible destination keeps its own selected tab', () {
    expect(navigationIndexForPage(PageLabel.profiles, mobileItems), 2);
  });
}
