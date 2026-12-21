import 'package:coinsole/features/accounts/domain/models/account_model.dart';
import 'package:coinsole/features/categories/domain/models/category_model.dart';
import 'package:coinsole/features/transactions/domain/models/capture_line.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';

enum CapturePickKind { account, category, from, to }

const Object _keep = Object();

const ResolvedSession emptyCaptureSession = ResolvedSession(
  lines: [],
  readyCount: 0,
  fixCount: 0,
  net: 0,
);

class CaptureState {
  const CaptureState({
    required this.startDate,
    required this.lines,
    this.session = emptyCaptureSession,
    this.accounts = const [],
    this.categories = const [],
    this.suggested = const {},
    this.focusedLineId,
    this.focusTick = 0,
    this.banner,
    this.hadPartialSave = false,
    this.saving = false,
    this.loaded = false,
  });

  final DateTime startDate;
  final List<CaptureLine> lines;
  final ResolvedSession session;
  final List<AccountModel> accounts;
  final List<CategoryModel> categories;
  final Map<String, int> suggested;
  final int? focusedLineId;
  final int focusTick;
  final String? banner;
  final bool hadPartialSave;
  final bool saving;
  final bool loaded;

  int get readyCount => session.readyCount;
  int get fixCount => session.fixCount;
  bool get discardable => session.readyCount + session.fixCount == 0;

  CaptureState copyWith({
    List<CaptureLine>? lines,
    ResolvedSession? session,
    List<AccountModel>? accounts,
    List<CategoryModel>? categories,
    Map<String, int>? suggested,
    Object? focusedLineId = _keep,
    int? focusTick,
    Object? banner = _keep,
    bool? hadPartialSave,
    bool? saving,
    bool? loaded,
  }) {
    return CaptureState(
      startDate: startDate,
      lines: lines ?? this.lines,
      session: session ?? this.session,
      accounts: accounts ?? this.accounts,
      categories: categories ?? this.categories,
      suggested: suggested ?? this.suggested,
      focusedLineId: identical(focusedLineId, _keep)
          ? this.focusedLineId
          : focusedLineId as int?,
      focusTick: focusTick ?? this.focusTick,
      banner: identical(banner, _keep) ? this.banner : banner as String?,
      hadPartialSave: hadPartialSave ?? this.hadPartialSave,
      saving: saving ?? this.saving,
      loaded: loaded ?? this.loaded,
    );
  }
}

sealed class CaptureSaveOutcome {
  const CaptureSaveOutcome();
}

class CaptureSaveNothing extends CaptureSaveOutcome {
  const CaptureSaveNothing();
}

class CaptureSaveClosed extends CaptureSaveOutcome {
  const CaptureSaveClosed(this.saved);

  final int saved;
}

class CaptureSavePartial extends CaptureSaveOutcome {
  const CaptureSavePartial(this.saved, this.left);

  final int saved;
  final int left;
}

class CaptureSaveFailed extends CaptureSaveOutcome {
  const CaptureSaveFailed(this.message);

  final String message;
}
