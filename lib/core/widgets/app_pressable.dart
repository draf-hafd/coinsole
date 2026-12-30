import 'dart:async';

import 'package:flutter/material.dart';

/// Area ketuk dengan umpan balik tekan aplikasi: isinya meredup, tanpa
/// percikan atau kotak sorotan. Satu-satunya tempat `InkWell` dipakai, sehingga
/// semantik, fokus keyboard, dan area ketuknya tetap milik `InkWell`.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius,
  });

  /// Null = nonaktif, tanpa umpan balik.
  final VoidCallback? onTap;
  final Widget child;
  final BorderRadius? borderRadius;

  static const double pressedOpacity = 0.6;
  static const Duration release = Duration(milliseconds: 120);

  /// Lama redup paling singkat, agar ketukan cepat tetap terlihat.
  static const Duration minimum = Duration(milliseconds: 80);

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  Timer? _minimum;
  bool _held = false;
  bool _dimmed = false;

  @override
  void didUpdateWidget(AppPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) {
      _minimum?.cancel();
      _held = false;
      _dimmed = false;
    }
  }

  @override
  void dispose() {
    _minimum?.cancel();
    super.dispose();
  }

  void _onHighlight(bool held) {
    // Saat baru dinonaktifkan, InkWell memanggil ini di tengah build;
    // keadaannya sudah direset di didUpdateWidget.
    if (widget.onTap == null) return;
    _held = held;
    if (held) {
      _minimum?.cancel();
      _minimum = Timer(AppPressable.minimum, _settle);
      setState(() => _dimmed = true);
    } else if (!(_minimum?.isActive ?? false)) {
      _settle();
    }
  }

  void _settle() {
    if (!_held && _dimmed) setState(() => _dimmed = false);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      onHighlightChanged: _onHighlight,
      borderRadius: widget.borderRadius,
      child: AnimatedOpacity(
        opacity: _dimmed ? AppPressable.pressedOpacity : 1,
        duration: _dimmed ? Duration.zero : AppPressable.release,
        child: widget.child,
      ),
    );
  }
}
