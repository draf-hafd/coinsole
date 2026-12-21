import 'package:coinsole/core/widgets/app_list_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('label tampil kapital bersama trailing dan child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppListSection(
            label: '2026 · 11 past',
            trailing: Text('^'),
            child: Text('isi'),
          ),
        ),
      ),
    );

    expect(find.text('2026 · 11 PAST'), findsOneWidget);
    expect(find.text('^'), findsOneWidget);
    expect(find.text('isi'), findsOneWidget);
  });

  testWidgets('onHeaderTap memanggil callback saat header diketuk',
      (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppListSection(
            label: 'EXPENSE · 9',
            onHeaderTap: () => tapped++,
            child: const Text('isi'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('EXPENSE · 9'));
    expect(tapped, 1);
  });
}
