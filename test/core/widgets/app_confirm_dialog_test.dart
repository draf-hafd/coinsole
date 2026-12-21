import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({Widget? preview, required void Function(bool) onResult}) =>
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final r = await showAppConfirm(
                context,
                title: 'Delete?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
                cancelLabel: 'Keep',
                preview: preview,
              );
              onResult(r);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('tanpa preview: judul, pesan, tombol; konfirmasi menghasilkan true',
      (tester) async {
    bool? result;
    await tester.pumpWidget(_host(onResult: (r) => result = r));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Delete?'), findsOneWidget);
    expect(find.text('This cannot be undone.'), findsOneWidget);
    expect(find.text('KEEP'), findsOneWidget);
    expect(find.text('DELETE'), findsOneWidget);
    expect(find.byKey(const Key('preview')), findsNothing);

    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('tanpa preview: batal menghasilkan false', (tester) async {
    bool? result;
    await tester.pumpWidget(_host(onResult: (r) => result = r));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('KEEP'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('dengan preview: tampil di antara pesan dan tombol',
      (tester) async {
    bool? result;
    await tester.pumpWidget(
      _host(
        preview: const Text('Coffee 25.000', key: Key('preview')),
        onResult: (r) => result = r,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final message = tester.getBottomLeft(find.text('This cannot be undone.')).dy;
    final preview = tester.getTopLeft(find.byKey(const Key('preview'))).dy;
    final button = tester.getTopLeft(find.text('DELETE')).dy;
    expect(preview, greaterThan(message));
    expect(preview, lessThan(button));

    await tester.tap(find.text('KEEP'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });
}
