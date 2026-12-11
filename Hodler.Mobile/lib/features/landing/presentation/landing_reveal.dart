import 'package:flutter/material.dart';

/// Fades a landing chapter in the first time it approaches the viewport.
///
/// The page is one long scroll view, so this uses the same [ScrollController]
/// rather than a visibility package: each frame checks the child's global top
/// and flips a single boolean. The section is already in the tree (important
/// for the page's named section keys), it is just transparent and nudged down
/// until the reveal runs.
class LandingReveal extends StatefulWidget {
  const LandingReveal({
    super.key,
    required this.controller,
    required this.child,
  });

  final ScrollController controller;
  final Widget child;

  @override
  State<LandingReveal> createState() => _LandingRevealState();
}

class _LandingRevealState extends State<LandingReveal> {
  final _key = GlobalKey();
  bool _shown = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _shown = true;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted || _shown) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      setState(() => _shown = true);
      widget.controller.removeListener(_check);
      return;
    }
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewport = MediaQuery.sizeOf(context).height;
    if (top < viewport * 0.9) {
      setState(() => _shown = true);
      widget.controller.removeListener(_check);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 700);
    return IgnorePointer(
      ignoring: !_shown,
      child: AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: duration,
        curve: Curves.easeOutCubic,
        child: AnimatedSlide(
          offset: _shown ? Offset.zero : const Offset(0, 0.045),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: KeyedSubtree(key: _key, child: widget.child),
        ),
      ),
    );
  }
}
