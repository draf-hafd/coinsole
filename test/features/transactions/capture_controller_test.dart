import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:coinsole/core/cache/cache_store.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/application/services/capture_line_composer.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/data/datasources/transaction_dao.dart';
import 'package:coinsole/features/transactions/data/repositories/transaction_repository.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_filter.dart';
import 'package:coinsole/features/transactions/domain/models/transaction_model.dart';
import 'package:coinsole/features/transactions/presentation/controllers/capture_controller.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';

class _FailingService extends TransactionService {
  _FailingService(super.repo);

  @override
  Future<List<TransactionModel>> saveEntries(List<EntryToSave> entries) =>
      throw const Failure(message: 'boom');
}

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late TransactionDao dao;
  final start = DateTime(2026, 12, 11);
  final provider = captureControllerProvider(start);

  const coffee = 1;
  const meal = 2;
  const salary = 3;
  const bca = 1;
  const gopay = 2;
  const jago = 3;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  Future<void> boot({bool failing = false}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = TransactionDao(db);
    Future<void> cat(int id, String name, String type) => db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(id: Value(id), name: name, type: type),
        );
    await cat(coffee, 'Coffee', 'expense');
    await cat(meal, 'Meal', 'expense');
    await cat(salary, 'Salary', 'income');
    for (final (id, name) in [(bca, 'BCA'), (gopay, 'GoPay'), (jago, 'Jago')]) {
      await db
          .into(db.accounts)
          .insert(AccountsCompanion.insert(id: Value(id), name: name));
    }
    final service = TransactionService(TransactionRepository(dao));
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 18)),
        if (failing)
          transactionServiceProvider.overrideWithValue(
            _FailingService(TransactionRepository(dao)),
          )
        else
          transactionServiceProvider.overrideWithValue(service),
      ],
    );
    container.listen(provider, (_, _) {});
    container.listen(transactionsControllerProvider, (_, _) {});
    await container.read(transactionsControllerProvider.future);
    await settle();
  }

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  CaptureController ctl() => container.read(provider.notifier);
  CaptureState st() => container.read(provider);
  int id(int i) => st().lines[i].id;

  Future<void> type(int lineIndex, String text) async {
    ctl().setText(id(lineIndex), text);
    await settle();
  }

  Future<void> addHistory(String description, int categoryId) => dao.create(
    TransactionModel(
      id: 0,
      transactionDate: '2026-07-01',
      transactionType: 'expense',
      amount: 10000,
      categoryId: categoryId,
      description: description,
      accountId: bca,
    ),
  );

  Future<List<TransactionModel>> saved() =>
      dao.getAll(const TransactionFilter(limit: 100));

  test('starts with one focused empty line and loads data once', () async {
    await boot();
    expect(st().loaded, isTrue);
    expect(st().lines, hasLength(1));
    expect(st().focusedLineId, id(0));
    expect(st().accounts, hasLength(3));
    expect(st().discardable, isTrue);
  });

  test('typed words stay exactly as typed', () async {
    await boot();
    await type(0, 'kopi 18k gopay ');
    expect(st().lines[0].text, 'kopi 18k gopay ');
    expect(st().session.lines[0].accountId, gopay);
    final h = st().session.lines[0].parsed.highlights;
    expect(h.map((e) => e.kind), [HighlightKind.account]);
  });

  test('account and category come from the text', () async {
    await boot();
    await type(0, 'kopi 18k gopay coffee');
    final line = st().session.lines[0];
    expect(line.accountId, gopay);
    expect(line.categoryId, coffee);
    expect(line.issue, isNull);
    expect(st().readyCount, 1);
  });

  test('plain text has no account or category', () async {
    await boot();
    await type(0, 'kopi 18k');
    final line = st().session.lines[0];
    expect(line.accountId, isNull);
    expect(line.issue, LineIssue.needAccount);
    await type(0, 'kopi 18k gopay');
    expect(st().session.lines[0].issue, LineIssue.needCategory);
  });

  test('transfer is read from the text', () async {
    await boot();
    await type(0, 'bca > jago 500k');
    final line = st().session.lines[0];
    expect(line.isTransfer, isTrue);
    expect(line.issue, isNull);
    expect(st().readyCount, 1);
  });

  test('transfer without destination needs a target', () async {
    await boot();
    await type(0, 'bca 500k');
    expect(st().session.lines[0].issue, LineIssue.needDestination);
  });

  test('history suggestion is exposed but never written', () async {
    await boot();
    await addHistory('kopi', meal);
    await type(0, 'kopi 18k gopay');
    expect(st().lines[0].text, 'kopi 18k gopay');
    expect(st().session.lines[0].categoryId, isNull);
    expect(ctl().suggestionsFor(id(0)).categoryId, meal);
  });

  test('no suggestion for an unseen description', () async {
    await boot();
    await type(0, 'ramen 20k gopay');
    expect(ctl().suggestionsFor(id(0)).categoryId, isNull);
  });

  test('suggestion respects the line type', () async {
    await boot();
    await addHistory('kopi', meal);
    await type(0, '+ kopi 18k');
    expect(ctl().suggestionsFor(id(0)).categoryId, isNull);
  });

  test('account suggestion: session default, then previous line', () async {
    await boot();
    await type(0, 'kopi 18k');
    expect(ctl().suggestionsFor(id(0)).accountId, bca);
    ctl().enter(id(0));
    await type(0, 'kopi 18k jago');
    await type(1, 'nasi 20k');
    expect(ctl().suggestionsFor(id(1)).accountId, jago);
  });

  group('pick writes text', () {
    test('account suggestion is appended at the cursor', () async {
      await boot();
      await type(0, 'kopi 18k');
      final r = ctl().pick(id(0), CapturePickKind.account, gopay, 8, 8)!;
      expect(r.text, 'kopi 18k GoPay');
      expect(r.cursor, 14);
      expect(st().lines[0].text, 'kopi 18k GoPay');
      expect(st().session.lines[0].accountId, gopay);
    });

    test('category goes in as the category name', () async {
      await boot();
      await type(0, 'kopi 18k gopay');
      ctl().pick(id(0), CapturePickKind.category, coffee, 14, 14);
      expect(st().lines[0].text, 'kopi 18k gopay Coffee');
      expect(st().session.lines[0].categoryId, coffee);
      expect(st().session.lines[0].issue, isNull);
    });

    test('picking replaces the recognised word of the same kind', () async {
      await boot();
      await type(0, 'kopi 18k gopay coffee');
      ctl().pick(id(0), CapturePickKind.account, bca, 0, 0);
      expect(st().lines[0].text, 'kopi 18k BCA coffee');
      ctl().pick(id(0), CapturePickKind.category, meal, 0, 0);
      expect(st().lines[0].text, 'kopi 18k BCA Meal');
      expect(st().session.lines[0].categoryId, meal);
    });

    test('inserts in the middle with tidy spaces', () async {
      await boot();
      await type(0, 'kopi 18k');
      ctl().pick(id(0), CapturePickKind.account, gopay, 4, 4);
      expect(st().lines[0].text, 'kopi GoPay 18k');
    });

    test('transfer origin and destination replace their words', () async {
      await boot();
      await type(0, 'bca > jago 500k');
      ctl().pick(id(0), CapturePickKind.from, gopay, 0, 0);
      expect(st().lines[0].text, 'GoPay > jago 500k');
      ctl().pick(id(0), CapturePickKind.to, bca, 0, 0);
      expect(st().lines[0].text, 'GoPay > BCA 500k');
    });

    test('destination after a bare arrow', () async {
      await boot();
      await type(0, 'bca > 500k');
      ctl().pick(id(0), CapturePickKind.to, jago, 0, 0);
      expect(st().lines[0].text, 'bca > Jago 500k');
      expect(st().session.lines[0].issue, isNull);
    });

    test('destination when there is no arrow yet', () async {
      await boot();
      await type(0, 'bca 500k');
      ctl().pick(id(0), CapturePickKind.to, jago, 0, 0);
      expect(st().lines[0].text, 'bca > Jago 500k');
      expect(st().session.lines[0].isTransfer, isTrue);
      expect(st().session.lines[0].issue, isNull);
    });

    test('unknown item does nothing', () async {
      await boot();
      await type(0, 'kopi 18k');
      expect(ctl().pick(id(0), CapturePickKind.account, 99, 0, 0), isNull);
      expect(st().lines[0].text, 'kopi 18k');
    });
  });

  test(
    'category options follow the line type and put the suggestion first',
    () async {
      await boot();
      await addHistory('kopi', meal);
      await type(0, 'kopi 18k');
      var options = ctl().categoryOptions(id(0));
      expect(options.items.map((c) => c.name), ['Meal', 'Coffee']);
      expect(options.suggestedId, meal);

      await type(0, '+ gaji 5jt');
      options = ctl().categoryOptions(id(0));
      expect(options.items.map((c) => c.name), ['Salary']);
      expect(options.suggestedId, isNull);
    },
  );

  test('enter, tab and backspace edit the line list', () async {
    await boot();
    final first = id(0);
    ctl().enter(first);
    expect(st().lines, hasLength(2));
    expect(st().focusedLineId, id(1));

    ctl().tab(id(1));
    expect(st().lines, hasLength(3));
    ctl().tab(first);
    expect(st().focusedLineId, id(1));

    final last = id(2);
    ctl().backspaceEmpty(last);
    expect(st().lines, hasLength(2));
    expect(st().focusedLineId, id(1));

    ctl().backspaceEmpty(id(1));
    ctl().backspaceEmpty(id(0));
    expect(st().lines, hasLength(1));
  });

  test('backspace on an empty line only removes the line', () async {
    await boot();
    await type(0, 'kopi 18k gopay coffee');
    ctl().enter(id(0));
    final second = id(1);
    ctl().backspaceEmpty(second);
    expect(st().lines, hasLength(1));
    expect(st().lines[0].text, 'kopi 18k gopay coffee');
  });

  test('a lone empty line is left alone', () async {
    await boot();
    ctl().backspaceEmpty(id(0));
    expect(st().lines, hasLength(1));
  });

  test('lines with text are not removed by backspaceEmpty', () async {
    await boot();
    await type(0, 'x');
    ctl().enter(id(0));
    ctl().backspaceEmpty(id(0));
    expect(st().lines, hasLength(2));
  });

  test('insertDateLine adds a blank line below and focuses it', () async {
    await boot();
    await type(0, 'kopi 18k');
    ctl().insertDateLine(id(0));
    expect(st().lines, hasLength(2));
    expect(st().focusedLineId, id(1));
  });

  test('token updates the text and reports the cursor', () async {
    await boot();
    await type(0, 'gaji 5jt');
    final r = ctl().applyToken(id(0), 8, 8, CaptureToken.plus)!;
    expect(r.text, '+ gaji 5jt');
    expect(st().lines[0].text, '+ gaji 5jt');
  });

  test(
    'partial save keeps only unfinished lines with their date title',
    () async {
      await boot();
      await type(0, 'kopi 18k gopay coffee');
      ctl().enter(id(0));
      await type(1, '12/12');
      ctl().enter(id(1));
      await type(2, 'nasi uduk 25k jago');
      ctl().enter(id(2));
      await type(3, 'ramen');
      expect(st().readyCount, 1);

      final outcome = await ctl().save();
      expect(outcome, isA<CaptureSavePartial>());
      expect((outcome as CaptureSavePartial).saved, 1);
      expect(outcome.left, 2);
      expect(await saved(), hasLength(1));
      expect(st().lines.map((l) => l.text), [
        '12/12',
        'nasi uduk 25k jago',
        'ramen',
      ]);
      expect(st().banner, '✓ 1 saved · 2 left to fix');
      expect(st().hadPartialSave, isTrue);
      expect(st().readyCount, 0);
      expect(st().fixCount, 2);
    },
  );

  test('editing after a partial save clears the banner', () async {
    await boot();
    await type(0, 'kopi 18k gopay coffee');
    ctl().enter(id(0));
    await type(1, 'ramen');
    await ctl().save();
    expect(st().banner, isNotNull);
    await type(0, 'ramen 20k');
    expect(st().banner, isNull);
  });

  test('saving everything reports closed', () async {
    await boot();
    await type(0, 'kopi 18k gopay coffee');
    ctl().enter(id(0));
    await type(1, '+ gaji 5jt bca salary');
    final outcome = await ctl().save();
    expect(outcome, isA<CaptureSaveClosed>());
    expect((outcome as CaptureSaveClosed).saved, 2);
    final rows = await saved();
    expect(rows, hasLength(2));
    expect(rows.map((r) => r.description), containsAll(['kopi', 'gaji']));
  });

  test('save with nothing ready does nothing', () async {
    await boot();
    await type(0, 'ramen');
    expect(await ctl().save(), isA<CaptureSaveNothing>());
  });

  test('failed save leaves content untouched', () async {
    await boot(failing: true);
    await type(0, 'kopi 18k gopay coffee');
    final before = st().lines;
    final outcome = await ctl().save();
    expect(outcome, isA<CaptureSaveFailed>());
    expect((outcome as CaptureSaveFailed).message, 'boom');
    expect(st().lines, same(before));
    expect(st().saving, isFalse);
    expect(st().readyCount, 1);
  });

  test('discardable reflects counted lines', () async {
    await boot();
    expect(st().discardable, isTrue);
    await type(0, '12/12');
    expect(st().discardable, isTrue);
    await type(0, 'ramen');
    expect(st().discardable, isFalse);
  });

  group('deleteBack', () {
    test('removes the character before the cursor', () async {
      await boot();
      await type(0, 'kopi 18k');
      final r = ctl().deleteBack(id(0), 8, 8)!;
      expect(r.text, 'kopi 18');
      expect(r.cursor, 7);
      expect(st().lines[0].text, 'kopi 18');
    });

    test('removes a selection', () async {
      await boot();
      await type(0, 'kopi 18k');
      final r = ctl().deleteBack(id(0), 4, 8)!;
      expect(r.text, 'kopi');
    });

    test('cursor at the start deletes nothing', () async {
      await boot();
      await type(0, 'kopi');
      ctl().deleteBack(id(0), 0, 0);
      expect(st().lines[0].text, 'kopi');
    });

    test('empty text removes the line when others exist', () async {
      await boot();
      ctl().enter(id(0));
      ctl().deleteBack(id(1), 0, 0);
      expect(st().lines, hasLength(1));
    });
  });

  group('paste', () {
    test('splits into lines, focuses the last and parses them', () async {
      await boot();
      final first = id(0);
      ctl().paste(
        first,
        '',
        'kopi 18k gopay\n+ gaji 5jt bca\nbca > jago 500k',
        '',
      );
      await settle();
      expect(st().lines.map((l) => l.text), [
        'kopi 18k gopay',
        '+ gaji 5jt bca',
        'bca > jago 500k',
      ]);
      expect(st().lines.first.id, first);
      expect(st().focusedLineId, st().lines.last.id);
      expect(st().session.lines, hasLength(3));
      expect(st().session.lines[2].parsed, isA<TransferLine>());
    });

    test('inserts below the active line and keeps the rest', () async {
      await boot();
      await type(0, 'kopi gopay');
      ctl().enter(id(0));
      ctl().paste(id(0), 'kopi ', '18k\nramen 67k', 'gopay');
      await settle();
      expect(st().lines.map((l) => l.text), [
        'kopi 18k',
        'ramen 67k gopay',
        '',
      ]);
    });

    test('date lines take effect', () async {
      await boot();
      ctl().paste(id(0), '', '11/06\nkopi 18k gopay\n12/06\nramen 67k bca', '');
      await settle();
      final lines = st().session.lines;
      expect(lines[1].date, DateTime(2026, 6, 11));
      expect(lines[3].date, DateTime(2026, 6, 12));
    });

    test('unknown line is ignored', () async {
      await boot();
      expect(ctl().paste(999, '', 'a\nb', ''), isNull);
    });
  });

  group('kategori arsip', () {
    Future<void> archiveCoffee() =>
        (db.update(db.categories)..where((c) => c.id.equals(coffee))).write(
          const CategoriesCompanion(isArchived: Value(true)),
        );

    test('nama arsip tidak dikenali dan tidak ditawarkan', () async {
      await boot();
      await archiveCoffee();
      container.invalidate(categoriesProvider);
      container.invalidate(provider);
      await settle();
      await type(0, 'kopi 18k gopay Coffee');

      final line = st().session.lines[0];
      expect(line.categoryId, isNull);
      expect(line.issue, LineIssue.needCategory);
      expect((line.parsed as EntryLine).description, 'kopi Coffee');
      expect(line.parsed.highlights.map((h) => h.kind), [
        HighlightKind.account,
      ]);
      expect(ctl().categoryOptions(id(0)).items.map((c) => c.id), [meal]);
    });

    test('saran memakai kategori aktif terbaru', () async {
      await boot();
      await addHistory('kopi', meal);
      await addHistory('kopi', coffee);
      await archiveCoffee();
      container.invalidate(categoriesProvider);
      container.invalidate(provider);
      await settle();
      await type(0, 'kopi 18');

      expect(ctl().suggestionsFor(id(0)).categoryId, meal);
    });
  });

  group('importEntries', () {
    ImportLine at(int day, String text) =>
        ImportLine(date: DateTime(2026, 12, day), text: text);
    Future<void> import(List<ImportLine> lines) async {
      ctl().importEntries(lines);
      await settle();
    }

    List<String> texts() => [for (final l in st().lines) l.text];

    test('sesi kosong: judul tanggal terurut, tanpa baris kosong', () async {
      await boot();
      await import([
        at(17, '- tebs 6.200 Jago'),
        at(9, '- alfamart 3.500 Jago'),
        at(17, '- sedaap 15.500 Jago'),
      ]);
      expect(texts(), [
        '09/12/2026',
        '- alfamart 3.500 Jago',
        '17/12/2026',
        '- tebs 6.200 Jago',
        '- sedaap 15.500 Jago',
      ]);
      expect(st().session.lines[1].date, DateTime(2026, 12, 9));
      expect(st().session.lines[4].date, DateTime(2026, 12, 17));
      expect(st().discardable, isFalse);
    });

    test('sesi berisi: baris lama tidak berubah teks maupun tanggalnya', () async {
      await boot();
      await type(0, 'kopi 18k gopay');
      ctl().enter(id(0));
      await import([at(10, '- teh 5.000')]);
      expect(texts(), ['kopi 18k gopay', '10/12/2026', '- teh 5.000']);
      expect(st().session.lines[0].date, start);
      expect(st().session.lines[2].date, DateTime(2026, 12, 10));
    });

    test('tanggal yang berlaku sama: tanpa judul baru', () async {
      await boot();
      await import([at(11, '- teh 5.000')]);
      expect(texts(), ['- teh 5.000']);
      await import([at(10, '- roti 5.000')]);
      await import([at(10, '- susu 5.000')]);
      expect(texts(), [
        '- teh 5.000',
        '10/12/2026',
        '- roti 5.000',
        '- susu 5.000',
      ]);
    });

    test('fokus ke baris hasil pertama yang perlu diperbaiki', () async {
      await boot();
      await type(0, 'kopi 18k');
      final tick = st().focusTick;
      await import([
        at(11, '- teh 5.000 Jago Coffee'),
        at(11, '- roti 5.000 Jago'),
        at(11, '- susu 5.000'),
      ]);
      expect(st().focusedLineId, id(2));
      expect(st().focusTick, greaterThan(tick));
    });

    test('semua siap: fokus ke baris terakhir', () async {
      await boot();
      await import([
        at(11, '- teh 5.000 Jago Coffee'),
        at(11, '- roti 5.000 Jago Meal'),
      ]);
      expect(st().readyCount, 2);
      expect(st().focusedLineId, id(1));
    });

    test('daftar kosong tidak mengubah sesi', () async {
      await boot();
      final before = st().lines;
      ctl().importEntries(const []);
      expect(st().lines, same(before));
    });
  });
}
