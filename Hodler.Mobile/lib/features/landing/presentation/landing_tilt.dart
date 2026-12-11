import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A restrained pointer tilt for the product chapters.
///
/// Only the transform layer rebuilds while the pointer moves; the captured
/// screen inside stays cached. The effect is limited to wide layouts, where a
/// pointer exists, and is small enough that the tax card's toggle still lands
/// where it looks like it should.
class LandingTilt extends StatefulWidget {
  const LandingTilt({
    super.key,
    required this.child,
    this.maxTilt = 0.055,
    this.lift = 1.012,
  });

  final Widget child;
  final double maxTilt;
  final double lift;

  @override
  State<LandingTilt> createState() => _LandingTiltState();
}

class _LandingTiltState extends State<LandingTilt> {
  final _pointer = ValueNotifier<Offset>(Offset.zero);
  bool _hovering = false;

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  void _update(PointerHoverEvent event) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    _hovering = true;
    _pointer.value = Offset(
      ((event.localPosition.dx / size.width) - 0.5) * 2,
      ((event.localPosition.dy / size.height) - 0.5) * 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _update,
      onExit: (_) {
        _hovering = false;
        _pointer.value = Offset.zero;
      },
      child: ValueListenableBuilder<Offset>(
        valueListenable: _pointer,
        child: widget.child,
        builder: (context, pointer, child) {
          final tilt = widget.maxTilt;
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..rotateX(-pointer.dy * tilt)
            ..rotateY(pointer.dx * tilt)
            ..multiply(
              Matrix4.diagonal3Values(
                _hovering ? widget.lift : 1.0,
                _hovering ? widget.lift : 1.0,
                1,
              ),
            );
          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: child,
          );
        },
      ),
    );
  }
}
