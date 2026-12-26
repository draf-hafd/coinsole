import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/features/accounts/presentation/states/account_state.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/categories/domain/system_category.dart';
import 'package:coinsole/features/categories/presentation/states/category_state.dart';
import 'package:coinsole/features/transactions/application/services/capture_line_composer.dart'
    as composer;
import 'package:coinsole/features/transactions/application/services/capture_paste.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_parser.dart';
import 'package:coinsole/features/transactions/application/services/line_entry_resolver.dart';
import 'package:coinsole/features/transactions/application/services/transaction_service.dart';
import 'package:coinsole/features/transactions/domain/models/capture_line.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/controllers/transaction_controller.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';

class CaptureController
    extends AutoDisposeFamilyNotifier<CaptureState, DateTime> {
  static const _parser = LineEntryParser();
  static const _resolver = LineEntryResolver();

  int _nextId = 1;
  int? _lastAccountId;
  List<AccountAlias> _aliases = const [];
  List<CategoryAlias> _categoryAliases = const [];
  final Set<String> _asked = {};
  bool _disposed = false;

  TransactionService get _service => ref.read(transactionServiceProvider);

  @override
  CaptureState build(DateTime arg) {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    final first = CaptureLine(id: _nextId++);
    unawaited(_load());
    return CaptureState(
      startDate: DateTime(arg.year, arg.month, arg.day),
      lines: [first],
      focusedLineId: first.id,
    );
  }

  Future<void> _load() async {
    final accounts = await ref.read(activeAccountsProvider.future);
    final categories = await ref.read(activeCategoriesProvider.future);
    final last = await _service.latestNonTransferAccountId();
    if (_disposed) return;
    _lastAccountId = last;
    _aliases = buildAccountAliases([
      for (final a in accounts) (id: a.id, name: a.name),
    ]);
    _categoryAliases = buildCategoryAliases(categories);
    state = state.copyWith(
      accounts: accounts,
      categories: categories,
      loaded: true,
    );
    _recompute();
  }

  int _indexOf(int id) => state.lines.indexWhere((l) => l.id == id);

  void _commit(List<CaptureLine> lines, {int? focus, bool keepBanner = false}) {
    state = state.copyWith(
      lines: lines,
      banner: keepBanner ? state.banner : null,
      focusedLineId: focus ?? state.focusedLineId,
      focusTick: focus == null ? state.focusTick : state.focusTick + 1,
    );
    _recompute();
  }

  void setText(int id, String text) {
    final i = _indexOf(id);
    if (i < 0 || state.lines[i].text == text) return;
    final next = [...state.lines];
    next[i] = next[i].copyWith(text: text);
    _commit(next);
  }

  PasteResult? paste(int id, String before, String pasted, String after) {
    final i = _indexOf(id);
    if (i < 0) return null;
    final result = splitPaste(before, pasted, after);
    final next = [...state.lines];
    next[i] = next[i].copyWith(text: result.lines.first);
    final fresh = [
      for (final text in result.lines.skip(1))
        CaptureLine(id: _nextId++, text: text),
    ];
    next.insertAll(i + 1, fresh);
    _commit(next, focus: fresh.isEmpty ? null : fresh.last.id);
    return result;
  }

  /// Menambahkan hasil scan di akhir sesi, terurut dari tanggal terlama, agar
  /// tanggal baris yang sudah ada tidak bergeser.
  void importEntries(List<ImportLine> entries) {
    if (entries.isEmpty) return;
    final next = [...state.lines];
    while (next.isNotEmpty && next.last.text.trim().isEmpty) {
      next.removeLast();
    }
    final kept = next.length;
    final resolved = state.session.lines;
    var date = resolved.isEmpty ? state.startDate : resolved.last.date;
    final byDate = <DateTime, List<ImportLine>>{};
    for (final e in entries) {
      (byDate[DateTime(e.date.year, e.date.month, e.date.day)] ??= []).add(e);
    }
    for (final day in byDate.keys.toList()..sort()) {
      if (day != date) {
        final dd = day.day.toString().padLeft(2, '0');
        final mm = day.month.toString().padLeft(2, '0');
        next.add(CaptureLine(id: _nextId++, text: '$dd/$mm/${day.year}'));
        date = day;
      }
      for (final e in byDate[day]!) {
        next.add(CaptureLine(id: _nextId++, text: e.text));
      }
    }
    _commit(next);
    final toFix = state.session.lines
        .skip(kept)
        .where((l) => l.isCounted && !l.isReady);
    focusLine(next[toFix.isEmpty ? next.length - 1 : toFix.first.index].id);
  }

  void enter(int afterId) {
    final i = _indexOf(afterId);
    if (i < 0) return;
    final fresh = CaptureLine(id: _nextId++);
    final next = [...state.lines]..insert(i + 1, fresh);
    _commit(next, focus: fresh.id);
  }

  void insertDateLine(int afterId) => enter(afterId);

  void backspaceEmpty(int id) {
    final i = _indexOf(id);
    if (i < 0 || state.lines[i].text.trim().isNotEmpty) return;
    if (state.lines.length <= 1) return;
    final next = [...state.lines]..removeAt(i);
    _commit(next, focus: next[i > 0 ? i - 1 : 0].id);
  }

  composer.TokenResult? deleteBack(
    int id,
    int selectionStart,
    int selectionEnd,
  ) {
    final i = _indexOf(id);
    if (i < 0) return null;
    final text = state.lines[i].text;
    if (text.trim().isEmpty) {
      backspaceEmpty(id);
      return (text: '', cursor: 0);
    }
    final start = selectionStart.clamp(0, text.length);
    final end = selectionEnd.clamp(start, text.length);
    if (end == start && start == 0) return (text: text, cursor: 0);
    final from = end > start ? start : start - 1;
    final next = text.replaceRange(from, end, '');
    setText(id, next);
    return (text: next, cursor: from);
  }

  void tab(int id) {
    final i = _indexOf(id);
    if (i < 0) return;
    if (i == state.lines.length - 1) {
      enter(id);
    } else {
      state = state.copyWith(
        focusedLineId: state.lines[i + 1].id,
        focusTick: state.focusTick + 1,
      );
    }
  }

  void focus(int id) {
    if (state.focusedLineId == id) return;
    state = state.copyWith(focusedLineId: id);
  }

  void focusLine(int id) {
    if (_indexOf(id) < 0) return;
    state = state.copyWith(focusedLineId: id, focusTick: state.focusTick + 1);
  }

  composer.TokenResult? pick(
    int id,
    CapturePickKind kind,
    int itemId,
    int selectionStart,
    int selectionEnd,
  ) {
    final i = _indexOf(id);
    if (i < 0 || i >= state.session.lines.length) return null;
    final text = state.lines[i].text;
    final parsed = state.session.lines[i].parsed;

    String? word;
    if (kind == CapturePickKind.category) {
      for (final c in state.categories) {
        if (c.id == itemId) word = c.name;
      }
    } else {
      for (final a in state.accounts) {
        if (a.id == itemId) word = a.name;
      }
    }
    if (word == null) return null;

    ({int start, int end})? replace;
    var insertWord = word;
    var at = (start: selectionStart, end: selectionEnd);
    final hs = parsed.highlights;
    switch (kind) {
      case CapturePickKind.account:
        for (final h in hs) {
          if (h.kind == HighlightKind.account) {
            replace = (start: h.start, end: h.end);
          }
        }
      case CapturePickKind.category:
        for (final h in hs) {
          if (h.kind == HighlightKind.category) {
            replace = (start: h.start, end: h.end);
          }
        }
      case CapturePickKind.from:
        if (hs.isNotEmpty) replace = (start: hs[0].start, end: hs[0].end);
      case CapturePickKind.to:
        if (hs.length > 1) {
          replace = (start: hs[1].start, end: hs[1].end);
        } else if (hs.isNotEmpty) {
          final arrow = text.indexOf('>', hs[0].end);
          if (arrow >= 0) {
            at = (start: arrow + 1, end: arrow + 1);
          } else {
            at = (start: hs[0].end, end: hs[0].end);
            insertWord = '> $word';
          }
        }
    }
    final result = composer.applyPick(
      text,
      at.start,
      at.end,
      insertWord,
      replace: replace,
    );
    setText(id, result.text);
    return result;
  }

  composer.TokenResult? applyToken(
    int id,
    int selectionStart,
    int selectionEnd,
    composer.CaptureToken token,
  ) {
    final i = _indexOf(id);
    if (i < 0) return null;
    final result = composer.applyToken(
      state.lines[i].text,
      selectionStart,
      selectionEnd,
      token,
    );
    setText(id, result.text);
    return result;
  }

  ({List<CategoryModel> items, int? suggestedId}) categoryOptions(int id) {
    final i = _indexOf(id);
    if (i < 0 || i >= state.session.lines.length) {
      return (items: const [], suggestedId: null);
    }
    final resolved = state.session.lines[i];
    final parsed = resolved.parsed;
    if (parsed is! EntryLine) return (items: const [], suggestedId: null);
    final suggestedId = suggestionsFor(id).categoryId;
    final items =
        [
          for (final c in state.categories)
            if (c.type == parsed.type && !isSystemCategory(c)) c,
        ]..sort((a, b) {
          if (a.id == suggestedId) return -1;
          if (b.id == suggestedId) return 1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    return (items: items, suggestedId: suggestedId);
  }

  ({int? accountId, int? categoryId}) suggestionsFor(int id) {
    final i = _indexOf(id);
    if (i < 0 || i >= state.session.lines.length) {
      return (accountId: null, categoryId: null);
    }
    final parsed = state.session.lines[i].parsed;
    if (parsed is! EntryLine) return (accountId: null, categoryId: null);

    int? accountId;
    for (var k = i - 1; k >= 0; k--) {
      final prev = state.session.lines[k];
      if (prev.parsed is EntryLine && prev.accountId != null) {
        accountId = prev.accountId;
        break;
      }
    }
    final active = {for (final a in state.accounts) a.id};
    if (accountId == null &&
        _lastAccountId != null &&
        active.contains(_lastAccountId)) {
      accountId = _lastAccountId;
    }
    accountId ??= state.accounts.isEmpty ? null : state.accounts.first.id;

    int? categoryId;
    final key = suggestionKey(parsed.description, parsed.type);
    final suggestedId = state.suggested[key];
    if (suggestedId != null) {
      for (final c in state.categories) {
        if (c.id == suggestedId &&
            !isSystemCategory(c) &&
            (c.type == 'both' || c.type == parsed.type)) {
          categoryId = c.id;
        }
      }
    }
    return (accountId: accountId, categoryId: categoryId);
  }

  void _recompute() {
    if (_disposed) return;
    final lines = state.lines;
    final parsed = [
      for (final l in lines)
        _parser.parse(
          l.text,
          today: _today,
          accounts: _aliases,
          categories: _categoryAliases,
        ),
    ];
    final requests = [
      for (final r in LineEntryResolver.suggestionRequests(parsed))
        if (!_asked.contains('${r.key}|${r.type}')) r,
    ];
    if (requests.isNotEmpty) {
      for (final r in requests) {
        _asked.add('${r.key}|${r.type}');
      }
      unawaited(_fetchSuggestions(requests));
    }

    final session = _resolver.resolve(
      parsed,
      ResolveContext(
        today: _today,
        startDate: state.startDate,
        accounts: _aliases,
        categories: state.categories,
        lastAccountId: _lastAccountId,
        suggestedCategoryIds: state.suggested,
        autoDefaults: false,
      ),
    );
    state = state.copyWith(session: session);
  }

  DateTime get _today {
    final now = ref.read(nowProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _fetchSuggestions(
    List<({String key, String type})> requests,
  ) async {
    final found = await _service.suggestCategoryIds(requests);
    if (_disposed || found.isEmpty) return;
    state = state.copyWith(suggested: {...state.suggested, ...found});
    _recompute();
  }

  Future<CaptureSaveOutcome> save() async {
    final session = state.session;
    if (state.saving || session.readyCount == 0) {
      return const CaptureSaveNothing();
    }
    state = state.copyWith(saving: true);
    final result = await ref
        .read(transactionsControllerProvider.notifier)
        .saveEntries(session);
    if (_disposed) return CaptureSaveClosed(result.saved);
    if (result.isFailure) {
      state = state.copyWith(saving: false);
      return CaptureSaveFailed(result.failureMessage!);
    }
    if (result.remaining.isEmpty) {
      state = state.copyWith(saving: false);
      return CaptureSaveClosed(result.saved);
    }

    final kept = _remainder(session);
    final left = result.remaining.length;
    _asked.clear();
    state = state.copyWith(
      saving: false,
      hadPartialSave: true,
      lines: kept,
      suggested: const {},
      banner: '✓ ${result.saved} saved · $left left to fix',
      focusedLineId: kept.first.id,
      focusTick: state.focusTick + 1,
    );
    _recompute();
    return CaptureSavePartial(result.saved, left);
  }

  List<CaptureLine> _remainder(ResolvedSession session) {
    final kept = <CaptureLine>[];
    CaptureLine? title;
    for (var i = 0; i < state.lines.length; i++) {
      final line = state.lines[i];
      final resolved = session.lines[i];
      final parsed = resolved.parsed;
      if (parsed is DateLine) {
        if (parsed.date == null) {
          kept.add(line);
        } else {
          title = line;
        }
      } else if (resolved.isCounted && !resolved.isReady) {
        if (title != null) {
          kept.add(title);
          title = null;
        }
        kept.add(line);
      }
    }
    return kept;
  }
}

final captureControllerProvider = NotifierProvider.autoDispose
    .family<CaptureController, CaptureState, DateTime>(CaptureController.new);
