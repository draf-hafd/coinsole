import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/error/failure.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/widgets/app_button.dart';
import 'package:coinsole/core/widgets/app_confirm_dialog.dart';
import 'package:coinsole/core/widgets/app_snack_bar.dart';
import 'package:coinsole/features/transactions/application/services/capture_line_composer.dart';
import 'package:coinsole/features/transactions/domain/models/line_entry.dart';
import 'package:coinsole/features/transactions/domain/models/payment_image.dart';
import 'package:coinsole/features/transactions/presentation/controllers/capture_controller.dart';
import 'package:coinsole/features/transactions/presentation/controllers/payment_import_controller.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_banner.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_display.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_editor.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_extra_keys.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_field_registry.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_header.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_buttons.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_picker_list.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_popover.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/capture_preview_panel.dart';
import 'package:coinsole/features/transactions/presentation/screens/widgets/capture/import_sheet.dart';
import 'package:coinsole/features/transactions/presentation/states/capture_state.dart';

/// Argumen rute `/capture`. [startDate] null = mengikuti rentang History.
class CaptureArgs {
  const CaptureArgs({this.startDate, this.startScan = false});

  /// Pemanggil lama mengirim `DateTime` atau null sebagai `extra`.
  factory CaptureArgs.from(Object? extra) => extra is CaptureArgs
      ? extra
      : CaptureArgs(startDate: extra as DateTime?);

  final DateTime? startDate;
  final bool startScan;
}

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({
    super.key,
    required this.startDate,
    this.startScan = false,
  });

  final DateTime startDate;

  /// Langsung membuka pemilih gambar saat layar tampil.
  final bool startScan;

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _OpenChip {
  const _OpenChip(this.lineId, this.kind);

  final int lineId;
  final CapturePickKind kind;
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  final CaptureFieldRegistry _registry = CaptureFieldRegistry();
  final LayerLink _barLink = LayerLink();
  _OpenChip? _open;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    if (widget.startScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scan());
    }
  }

  /// Memilih gambar, membacanya, lalu menambahkan hasil yang diterima.
  Future<void> _scan() async {
    if (_scanning || !mounted) return;
    _scanning = true;
    setState(() => _open = null);
    FocusManager.instance.primaryFocus?.unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final import = ref.read(paymentImportControllerProvider.notifier);
    List<ImportLine>? lines;
    try {
      if (await import.pick() && mounted) {
        final session = ref
            .read(captureControllerProvider(widget.startDate))
            .session;
        unawaited(import.read(session));
        lines = await ImportSheet.show(context);
      }
    } on Failure catch (e) {
      messenger.showAppSnackBar(e.message, isError: true);
    } finally {
      _scanning = false;
    }
    if (!mounted) return;
    if (lines != null) {
      _ctl.importEntries(lines);
    } else {
      // Kembalikan fokus ke baris yang tadi disunting.
      _ctl.focusLine(
        _activeId(ref.read(captureControllerProvider(widget.startDate))),
      );
    }
  }

  CaptureController get _ctl =>
      ref.read(captureControllerProvider(widget.startDate).notifier);

  int _activeId(CaptureState state) {
    final id = state.focusedLineId;
    if (id != null && state.lines.any((l) => l.id == id)) return id;
    return state.lines.first.id;
  }

  bool _isTransferLine(CaptureState state, int id) {
    final i = state.lines.indexWhere((l) => l.id == id);
    if (i < 0) return false;
    return i < state.session.lines.length &&
        state.session.lines[i].parsed is TransferLine;
  }

  Future<void> _confirmClose(CaptureState state) async {
    final navigator = Navigator.of(context);
    final ok = await showAppConfirm(
      context,
      title: 'Close without saving?',
      message:
          '${state.readyCount + state.fixCount} unsaved '
          '${state.readyCount + state.fixCount == 1 ? 'line' : 'lines'} '
          'will be lost (${state.readyCount} ready, '
          '${state.fixCount} need fixing).',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep editing',
      confirmVariant: AppButtonVariant.danger,
    );
    if (ok && mounted) navigator.pop();
  }

  void _close(CaptureState state) {
    if (state.discardable) {
      Navigator.of(context).pop();
    } else {
      _confirmClose(state);
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final outcome = await _ctl.save();
    if (!mounted) return;
    switch (outcome) {
      case CaptureSaveClosed(:final saved):
        navigator.pop();
        messenger.showAppSnackBar(
          '$saved ${saved == 1 ? 'transaction' : 'transactions'} saved',
        );
      case CaptureSaveFailed(:final message):
        messenger.showAppSnackBar(message, isError: true);
      case CaptureSavePartial() || CaptureSaveNothing():
        break;
    }
  }

  void _token(CaptureState state, CaptureToken token) {
    final id = _activeId(state);
    final line = state.lines.firstWhere((l) => l.id == id);
    final sel = _registry.selectionOf(id, line.text.length);
    final result = _ctl.applyToken(id, sel.start, sel.end, token);
    if (result != null) _registry.moveCursor(id, result.cursor);
  }

  void _pick(CaptureState state, int id, CapturePickKind kind, int itemId) {
    final line = state.lines.firstWhere((l) => l.id == id);
    final sel = _registry.selectionOf(id, line.text.length);
    final result = _ctl.pick(id, kind, itemId, sel.start, sel.end);
    if (result != null) _registry.moveCursor(id, result.cursor);
  }

  void _tapPicker(CaptureState state, PickerButtonModel m) {
    final id = _activeId(state);
    if (m.hasSuggestion) {
      _pick(state, id, m.kind, m.suggestedId!);
      setState(() => _open = null);
      return;
    }
    setState(() => _open = _OpenChip(id, m.kind));
  }

  void _backspace(CaptureState state) {
    final id = _activeId(state);
    final line = state.lines.firstWhere((l) => l.id == id);
    final sel = _registry.selectionOf(id, line.text.length);
    final result = _ctl.deleteBack(id, sel.start, sel.end);
    if (result != null && line.text.trim().isNotEmpty) {
      _registry.moveCursor(id, result.cursor);
    }
  }

  Widget _pickerFor(CaptureState state, _OpenChip open) {
    void close() => setState(() => _open = null);
    switch (open.kind) {
      case CapturePickKind.category:
        final options = _ctl.categoryOptions(open.lineId);
        final index = state.lines.indexWhere((l) => l.id == open.lineId);
        final resolved = index >= 0 && index < state.session.lines.length
            ? state.session.lines[index]
            : null;
        final parsed = resolved?.parsed;
        String? footnote;
        if (options.suggestedId != null &&
            parsed is EntryLine &&
            parsed.description.isNotEmpty) {
          footnote =
              "Remembered for '${parsed.description}' "
              '(${parsed.isIncome ? '+' : '-'})';
        }
        return CapturePickerList(
          items: [
            for (final c in options.items)
              CapturePickerItem(
                id: c.id,
                label: c.name,
                color: c.color == null ? null : AppColors.fromHex(c.color),
              ),
          ],
          suggestedId: options.suggestedId,
          selectedId: resolved?.categoryId,
          footnote: footnote,
          onPick: (id) {
            _pick(state, open.lineId, CapturePickKind.category, id);
            close();
          },
        );
      case CapturePickKind.from:
      case CapturePickKind.to:
      case CapturePickKind.account:
        final index = state.lines.indexWhere((l) => l.id == open.lineId);
        final hs = index >= 0 && index < state.session.lines.length
            ? state.session.lines[index].parsed.highlights
            : const <LineHighlight>[];
        int? selected;
        switch (open.kind) {
          case CapturePickKind.from:
            selected = hs.isNotEmpty ? hs[0].id : null;
          case CapturePickKind.to:
            selected = hs.length > 1 ? hs[1].id : null;
          default:
            for (final h in hs) {
              if (h.kind == HighlightKind.account) selected = h.id;
            }
        }
        return CapturePickerList(
          items: [
            for (final a in state.accounts)
              CapturePickerItem(
                id: a.id,
                label: a.name,
                color: a.color == null ? null : AppColors.fromHex(a.color),
              ),
          ],
          selectedId: selected,
          onPick: (id) {
            _pick(state, open.lineId, open.kind, id);
            close();
          },
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = captureControllerProvider(widget.startDate);
    final state = ref.watch(provider);
    ref.listen(provider.select((s) => s.focusedLineId), (previous, next) {
      if (previous != next && _open != null && _open!.lineId != next) {
        setState(() => _open = null);
      }
    });
    // Menahan controller autoDispose tetap hidup selama pemilih gambar terbuka.
    ref.listen(paymentImportControllerProvider, (_, _) {});
    final rows = buildPreviewRows(
      state.session,
      accounts: state.accounts,
      categories: state.categories,
    );
    final media = MediaQuery.of(context);
    final popoverHeight = ((media.size.height - media.viewInsets.bottom) * 0.35)
        .clamp(120.0, 300.0);
    final open = _open;

    return PopScope(
      canPop: state.discardable,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmClose(state);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  CaptureHeader(
                    session: state.session,
                    hadPartialSave: state.hadPartialSave,
                    onClose: () => _close(state),
                  ),
                  if (state.banner != null)
                    CaptureBanner(message: state.banner!),
                  // Preview mengalah lebih dulu agar area ketik tetap muat.
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => Column(
                        children: [
                          CapturePreviewPanel(
                            rows: rows,
                            net: state.session.net,
                            level: CapturePreviewPanel.levelFor(
                              context,
                              rows: rows.length,
                              maxWidth: box.maxWidth,
                              maxHeight:
                                  box.maxHeight -
                                  CaptureEditor.chromeHeight -
                                  CaptureEditor.comfortableHeight,
                            ),
                          ),
                          Expanded(
                            child: CaptureEditor(
                              state: state,
                              registry: _registry,
                              onText: (id, t) {
                                setState(() => _open = null);
                                _ctl.setText(id, t);
                              },
                              onPaste: (id, before, pasted, after) {
                                setState(() => _open = null);
                                final result = _ctl.paste(id, before, pasted, after);
                                if (result != null && result.truncated) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Pasted first 300 lines only'),
                                    ),
                                  );
                                }
                                return result;
                              },
                              onEnter: _ctl.enter,
                              onBackspaceEmpty: _ctl.backspaceEmpty,
                              onFocused: _ctl.focus,
                              onPickCategory: (id) {
                                _ctl.focusLine(id);
                                setState(
                                  () => _open = _OpenChip(id, CapturePickKind.category),
                                );
                              },
                              onScan: _scan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  CaptureExtraKeys(
                    readyCount: state.readyCount,
                    onSave: _save,
                    onToken: (t) => _token(state, t),
                    onDate: () => _ctl.insertDateLine(_activeId(state)),
                    onTab: () => _ctl.tab(_activeId(state)),
                    onBackspace: () => _backspace(state),
                    admEnabled: _isTransferLine(state, _activeId(state)),
                    anchor: _barLink,
                    pickers: CapturePickerButtons(
                      buttons: buildPickerButtons(
                        state,
                        _activeId(state),
                        suggestions: _ctl.suggestionsFor(_activeId(state)),
                      ),
                      onTapLabel: (m) => _tapPicker(state, m),
                      onOpenList: (m) => setState(
                        () => _open = _OpenChip(_activeId(state), m.kind),
                      ),
                    ),
                  ),
                ],
              ),
              if (open != null)
                CapturePopover(
                  link: _barLink,
                  open: true,
                  width: media.size.width - 24,
                  targetAnchor: Alignment.topLeft,
                  followerAnchor: Alignment.bottomLeft,
                  offset: const Offset(12, -4),
                  maxHeight: popoverHeight,
                  onClose: () => setState(() => _open = null),
                  child: _pickerFor(state, open),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
