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

  testWidgets('slot aksi kanan tampil bila diberikan', (tester) async {
    await tester.pumpWidget(
      _host(
        const AppSubViewScaffold(
          title: 'X',
          body: SizedBox(),
          action: Text('aksi'),
        ),
      ),
    );
    expect(find.text('aksi'), findsOneWidget);
  });
}
