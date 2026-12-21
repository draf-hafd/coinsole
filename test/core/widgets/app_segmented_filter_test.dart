import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_segmented_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Tab { all, expense, income }

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  const segments = [
    AppSegment(value: _Tab.all, label: 'All (12)'),
    AppSegment(value: _Tab.expense, label: 'Expense (9)'),
    AppSegment(value: _Tab.income, label: 'Income (3)'),
  ];

  testWidgets('token AppColors.goldBadge bernilai #332B14', (tester) async {
    expect(AppColors.goldBadge, const Color(0xFF332B14));
  });

  testWidgets(
      'mengetuk segmen memanggil onChanged dengan nilainya; hanya segmen terpilih bergaya aktif dan bersemantik selected',
      (tester) async {
    final handle = tester.ensureSemantics();
    final calls = <_Tab>[];

    await tester.pumpWidget(
      _host(
        AppSegmentedFilter<_Tab>(
          segments: segments,
          selected: _Tab.expense,
          onChanged: calls.add,
        ),
      ),
    );

    final allText = tester.widget<Text>(find.text('All (12)'));
    final expText = tester.widget<Text>(find.text('Expense (9)'));
    final incText = tester.widget<Text>(find.text('Income (3)'));

    expect(expText.style?.color, AppColors.primary);
    expect(allText.style?.color, AppColors.textSecondary);
    expect(incText.style?.color, AppColors.textSecondary);

    Container tileContainer(String label) {
      return tester.widget<Container>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(Container),
        ).first,
      );
    }

    expect(
      (tileContainer('Expense (9)').decoration! as BoxDecoration).color,
      AppColors.surfaceVariant,
    );
    expect(
      (tileContainer('All (12)').decoration! as BoxDecoration).color,
      const Color(0x00000000),
    );

    expect(
      tester.getSemantics(find.text('Expense (9)')),
      matchesSemantics(
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
        label: 'Expense (9)',
      ),
    );
    expect(
      tester.getSemantics(find.text('All (12)')),
      matchesSemantics(
        isButton: true,
        hasSelectedState: true,
        isSelected: false,
        hasTapAction: true,
        label: 'All (12)',
      ),
    );

    await tester.tap(find.text('Income (3)'));
    expect(calls, [_Tab.income]);

    handle.dispose();
  });
}
