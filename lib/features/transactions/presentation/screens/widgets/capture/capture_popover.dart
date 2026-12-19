import 'package:flutter/material.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/core/theme/app_sizing.dart';

class CapturePopover extends StatefulWidget {
  const CapturePopover({
    super.key,
    required this.link,
    required this.open,
    required this.onClose,
    required this.child,
    this.width = 220,
    this.maxHeight = 240,
    this.targetAnchor = Alignment.bottomLeft,
    this.followerAnchor = Alignment.topLeft,
    this.offset = const Offset(0, 4),
  });

  final LayerLink link;
  final bool open;
  final VoidCallback onClose;
  final Widget child;
  final double width;
  final double maxHeight;
  final Alignment targetAnchor;
  final Alignment followerAnchor;
  final Offset offset;

  @override
  State<CapturePopover> createState() => _CapturePopoverState();
}

class _CapturePopoverState extends State<CapturePopover> {
  final OverlayPortalController _controller = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    if (widget.open) _show();
  }

  @override
  void didUpdateWidget(CapturePopover old) {
    super.didUpdateWidget(old);
    if (widget.open && !_controller.isShowing) _show();
    if (!widget.open && _controller.isShowing) _hide();
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && widget.open && !_controller.isShowing) _controller.show();
  });

  void _hide() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && !widget.open && _controller.isShowing) _controller.hide();
  });

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('popover-barrier'),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
              ),
            ),
            CompositedTransformFollower(
              link: widget.link,
              showWhenUnlinked: false,
              targetAnchor: widget.targetAnchor,
              followerAnchor: widget.followerAnchor,
              offset: widget.offset,
              child: Align(
                alignment: widget.followerAnchor,
                child: Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppSizing.radiusCard),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: widget.width,
                      maxHeight: widget.maxHeight,
                    ),
                    child: SizedBox(width: widget.width, child: widget.child),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: const SizedBox.shrink(),
    );
  }
}
