import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:coinsole/core/router/bento_stats.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';
import 'package:coinsole/core/widgets/app_command_bar.dart';

const _stats = BentoStats(
  home: 'Rp 362,1 rb/day',
  history: '14 entries',
  chart: '67% used',
  settings: 'accounts · pin',
);

Widget _host({
  int currentIndex = 0,
  bool isOpen = false,
  VoidCallback? onToggle,
  VoidCallback? onAdd,
  ValueChanged<int>? onSelect,
  VoidCallback? onLock,
  bool disableAnimations = false,
  EdgeInsets padding = EdgeInsets.zero,
  bool showGrid = true,
}) {
  return MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: disableAnimations, padding: padding),
      child: child!,
    ),
    home: Scaffold(
      body: showGrid
          ? Align(
              alignment: Alignment.bottomCenter,
              child: AppCommandGrid(
                stats: _stats,
                currentIndex: currentIndex,
                onSelect: onSelect ?? (_) {},
                onLock: onLock,
              ),
            )
          : const SizedBox.expand(),
      bottomNavigationBar: AppCommandBar(
        currentIndex: currentIndex,
        isOpen: isOpen,
        onToggle: onToggle ?? () {},
        onAdd: onAdd ?? () {},
      ),
    ),
  );
}

final _cursor = find.byKey(const Key('command-bar-cursor'));

Color? _cursorColor(WidgetTester tester) =>
    tester.widget<Container>(_cursor).color;

Color? _boxColor(WidgetTester tester, int i) =>
    tester.widget<Container>(find.byKey(Key('bento-box-$i'))).color;

void main() {
  group('AppCommandBar', () {
    testWidgets('tapping the prompt calls onAdd', (tester) async {
      var added = 0;
      await tester.pumpWidget(_host(onAdd: () => added++));
      expect(find.text('add transaction...'), findsOneWidget);
      await tester.tap(find.text('add transaction...'));
      expect(added, 1);
      await tester.tap(find.byKey(const Key('command-bar-return')));
      expect(added, 2);
    });

    testWidgets('screen readers get "Add transaction" as a button',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host());
      expect(
        tester.getSemantics(find.bySemanticsLabel('Add transaction')),
        isSemantics(label: 'Add transaction', isButton: true),
      );
      handle.dispose();
    });

    testWidgets('only the active tab box is accented', (tester) async {
      await tester.pumpWidget(_host(currentIndex: 1));
      expect(_boxColor(tester, 1), AppColors.primary);
      for (final i in [0, 2, 3]) {
        expect(_boxColor(tester, i), AppColors.dotTrack);
      }
      await tester.pumpWidget(_host(currentIndex: 2));
      expect(_boxColor(tester, 2), AppColors.primary);
      expect(_boxColor(tester, 1), AppColors.dotTrack);
    });

    testWidgets('boxes are laid out Home, History / Chart, Settings',
        (tester) async {
      await tester.pumpWidget(_host());
      Offset c(int i) => tester.getCenter(find.byKey(Key('bento-box-$i')));
      expect(c(0).dx, lessThan(c(1).dx));
      expect(c(0).dy, c(1).dy);
      expect(c(0).dy, lessThan(c(2).dy));
      expect(c(2).dx, c(0).dx);
      expect(c(3).dx, c(1).dx);
    });

    testWidgets('bento button is 46x46 and toggles', (tester) async {
      var toggled = 0;
      await tester.pumpWidget(_host(onToggle: () => toggled++));
      expect(
        tester.getSize(find.byKey(const Key('command-bar-bento'))),
        const Size(46, 46),
      );
      await tester.tap(find.byKey(const Key('command-bar-bento')));
      expect(toggled, 1);
    });

    testWidgets('open state shows a close icon and its own label',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host());
      expect(find.bySemanticsLabel('Open command grid'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      await tester.pumpWidget(_host(isOpen: true));
      expect(find.bySemanticsLabel('Close command grid'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byKey(const Key('bento-box-0')), findsNothing);
      handle.dispose();
    });

    testWidgets('the cursor blinks in on/off steps', (tester) async {
      await tester.pumpWidget(_host());
      expect(_cursorColor(tester), AppColors.primary);
      await tester.pump(AppCommandBar.cursorBlinkInterval);
      expect(_cursorColor(tester), Colors.transparent);
      await tester.pump(AppCommandBar.cursorBlinkInterval);
      expect(_cursorColor(tester), AppColors.primary);
    });

    testWidgets('reduce motion keeps the cursor solid', (tester) async {
      await tester.pumpWidget(_host(disableAnimations: true));
      for (var i = 0; i < 3; i++) {
        await tester.pump(AppCommandBar.cursorBlinkInterval);
        expect(_cursorColor(tester), AppColors.primary);
      }
    });

    testWidgets('turning reduce motion on mid-blink stops the cursor solid',
        (tester) async {
      await tester.pumpWidget(_host());
      await tester.pump(AppCommandBar.cursorBlinkInterval);
      expect(_cursorColor(tester), Colors.transparent);
      await tester.pumpWidget(_host(disableAnimations: true));
      expect(_cursorColor(tester), AppColors.primary);
      await tester.pump(AppCommandBar.cursorBlinkInterval);
      expect(_cursorColor(tester), AppColors.primary);
    });

    testWidgets('bar height without a bottom inset', (tester) async {
      await tester.pumpWidget(_host());
      final h = tester.getSize(find.byType(AppCommandBar)).height;
      // 8 top + 46 content + 12 minimum bottom padding.
      expect(h, 66);
    });

    testWidgets('bar content sits above the bottom inset', (tester) async {
      await tester.pumpWidget(_host(padding: const EdgeInsets.only(bottom: 34)));
      final bar = tester.getRect(find.byType(AppCommandBar));
      final bento = tester.getRect(find.byKey(const Key('command-bar-bento')));
      expect(bento.bottom, lessThanOrEqualTo(bar.bottom - 34));
      expect(bar.bottom, tester.view.physicalSize.height /
          tester.view.devicePixelRatio);
    });

    testWidgets('the bar is docked to the bottom edge', (tester) async {
      await tester.pumpWidget(_host());
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final result = HitTestResult();
      tester.binding.hitTestInView(
        result,
        Offset(1, screen.height - 1),
        tester.view.viewId,
      );
      final bar = tester.renderObject(find.byType(AppCommandBar));
      expect(result.path.any((entry) => entry.target == bar), isTrue);
    });
  });

  group('AppCommandGrid', () {
    testWidgets('shows name and summary for each cell', (tester) async {
      await tester.pumpWidget(_host());
      for (final t in [
        'Home',
        'History',
        'Chart',
        'Settings',
        'Rp 362,1 rb/day',
        '14 entries',
        '67% used',
        'accounts · pin',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });

    testWidgets('tapping a cell reports its index', (tester) async {
      int? picked;
      await tester.pumpWidget(_host(onSelect: (i) => picked = i));
      await tester.tap(find.byKey(const Key('grid-cell-2')));
      expect(picked, 2);
    });

    testWidgets('tapping the active cell still calls onSelect',
        (tester) async {
      final picked = <int>[];
      await tester.pumpWidget(_host(currentIndex: 1, onSelect: picked.add));
      await tester.tap(find.byKey(const Key('grid-cell-1')));
      expect(picked, [1]);
    });

    testWidgets('cells are buttons; only the active one is selected',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host());
      expect(
        tester.getSemantics(find.bySemanticsLabel('Home, Rp 362,1 rb/day')),
        isSemantics(
          label: 'Home, Rp 362,1 rb/day',
          isButton: true,
          isSelected: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('History, 14 entries')),
        isSemantics(
          label: 'History, 14 entries',
          isButton: true,
          isSelected: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('Lock app is hidden without onLock', (tester) async {
      await tester.pumpWidget(_host());
      expect(find.text('Lock app (PIN)'), findsNothing);
    });

    testWidgets('Lock app shows and fires with onLock', (tester) async {
      var locked = 0;
      await tester.pumpWidget(_host(onLock: () => locked++));
      expect(find.text('Lock app (PIN)'), findsOneWidget);
      await tester.tap(find.text('Lock app (PIN)'));
      expect(locked, 1);
    });

    testWidgets('panel is square with a gold frame', (tester) async {
      await tester.pumpWidget(_host());
      final d = tester
          .widget<Container>(find.byKey(const Key('command-grid')))
          .decoration! as BoxDecoration;
      expect(d.borderRadius, BorderRadius.circular(AppSizing.radiusCard));
      final b = d.border! as Border;
      expect(b.top.color, AppColors.goldFrame);
      expect(b.top.width, 1.5);
    });

    testWidgets('cells are square; only the active cell has a dot',
        (tester) async {
      await tester.pumpWidget(_host(currentIndex: 1));
      for (var i = 0; i < 4; i++) {
        final d = tester
            .widget<Container>(
              find.descendant(
                of: find.byKey(Key('grid-cell-$i')),
                matching: find.byType(Container),
              ).first,
            )
            .decoration! as BoxDecoration;
        expect(d.borderRadius, BorderRadius.circular(AppSizing.radiusCard));
        expect(
          (d.border! as Border).top.color,
          i == 1 ? AppColors.goldBorder : AppColors.border,
        );
        expect(find.byKey(Key('grid-dot-$i')),
            i == 1 ? findsOneWidget : findsNothing);
      }
      final dot = tester.getSize(find.byKey(const Key('grid-dot-1')));
      expect(dot, const Size(8, 8));
      final dotDeco = tester
          .widget<Container>(find.byKey(const Key('grid-dot-1')))
          .decoration! as BoxDecoration;
      expect(dotDeco.shape, BoxShape.circle);
      expect(dotDeco.color, AppColors.primary);
      expect(
        tester.widget<Text>(find.text('History')).style!.color,
        AppColors.textPrimary,
      );
    });

    testWidgets('panel is as wide as the bar content', (tester) async {
      await tester.pumpWidget(_host());
      final panel = tester.getRect(
        find.descendant(
          of: find.byKey(const Key('command-grid')),
          matching: find.byType(DecoratedBox),
        ).first,
      );
      final prompt = tester.getRect(find.byKey(const Key('command-bar-bento')));
      final screen = tester.getSize(find.byType(Scaffold));
      expect(panel.left, AppCommandBar.horizontalInset);
      expect(panel.right, screen.width - AppCommandBar.horizontalInset);
      expect(prompt.right, panel.right);
    });
  });
}
