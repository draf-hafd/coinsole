import 'package:flutter/material.dart';

class AppExpandable extends StatefulWidget {
  const AppExpandable({
    super.key,
    required this.expanded,
    required this.child,
  });

  static const duration = Duration(milliseconds: 200);

  final bool expanded;
  final Widget child;

  @override
  State<AppExpandable> createState() => _AppExpandableState();
}

class _AppExpandableState extends State<AppExpandable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppExpandable.duration,
    value: widget.expanded ? 1 : 0,
  );

  late final CurvedAnimation _size = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  @override
  void didUpdateWidget(AppExpandable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded == oldWidget.expanded) return;
    widget.expanded ? _controller.forward() : _controller.reverse();
  }

  @override
  void dispose() {
    _size.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => !widget.expanded && _controller.isDismissed
          ? const SizedBox(width: double.infinity)
          : SizeTransition(
              sizeFactor: _size,
              alignment: Alignment.topCenter,
              child: FadeTransition(opacity: _size, child: widget.child),
            ),
    );
  }
}
