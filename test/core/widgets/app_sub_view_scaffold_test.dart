import 'package:coinsole/core/widgets/app_fab.dart';
import 'package:coinsole/core/widgets/app_sub_view_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixelarticons/pixel.dart';

Widget _host(Widget child) => MaterialApp(home: child);

void main() {
  testWidgets('menampilkan judul dan isi', (tester) async {
    await tester.pumpWidget(
      _host(const AppSubViewScaffold(title: 'Categories', body: Text('isi'))),
    );
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('isi'), findsOneWidget);
  });

  testWidgets('tombol kembali memanggil onBack', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _host(
        AppSubViewScaffold(
          title: 'X',
          body: const SizedBox(),
          onBack: () => calls++,
        ),
      ),
    );
    await tester.tap(find.byIcon(Pixel.arrowleft));
    expect(calls, 1);
  });

  testWidgets('top bar hanya berisi tombol kembali berbingkai 32x32 dan judul', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const AppSubViewScaffold(title: 'X', body: SizedBox())),
    );
    final back = find.ancestor(
      of: find.byIcon(Pixel.arrowleft),
      matching: find.byType(Container),
    );
    expect(tester.getSize(back.first), const Size(32, 32));
    expect(find.byType(AppFab), findsNothing);
  });

  testWidgets('FAB menempel 20 dari kanan dan 24 dari bawah', (tester) async {
    await tester.pumpWidget(
      _host(
        AppSubViewScaffold(
          title: 'X',
          body: const SizedBox(),
          fab: AppFab(onPressed: () {}),
        ),
      ),
    );
    final screen = tester.getRect(find.byType(Scaffold));
    final fab = tester.getRect(find.byType(AppFab));
    expect(screen.right - fab.right, 20);
    expect(screen.bottom - fab.bottom, 24);
  });

  Widget withPadding(EdgeInsets padding) => MediaQuery(
    data: MediaQueryData(padding: padding),
    child: MaterialApp(
      home: const AppSubViewScaffold(title: 'X', body: SizedBox()),
    ),
  );

  testWidgets('inset atas 47: top bar dan tombol kembali mulai di bawahnya', (
    tester,
  ) async {
    await tester.pumpWidget(withPadding(const EdgeInsets.only(top: 47)));
    final back = tester.getRect(find.byIcon(Pixel.arrowleft));
    final title = tester.getRect(find.text('X'));
    expect(back.top, greaterThanOrEqualTo(47));
    expect(title.top, greaterThanOrEqualTo(47));
  });

  testWidgets('tanpa inset atas top bar tetap mulai di 0', (tester) async {
    await tester.pumpWidget(withPadding(EdgeInsets.zero));
    final back = tester.getRect(
      find.ancestor(
        of: find.byIcon(Pixel.arrowleft),
        matching: find.byType(Container),
      ).first,
    );
    // Top bar 50 tinggi, tombol 32 di tengah: (50 - 32) / 2.
    expect(back.top, 9);
  });

  test('ruang bawah isi daftar 84', () {
    expect(AppSubViewScaffold.fabClearance, 84);
  });
}
