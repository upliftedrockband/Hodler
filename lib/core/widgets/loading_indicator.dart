import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});
  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator());
  }
}

class ShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  const ShimmerLoading({super.key, this.width = double.infinity, this.height = 16, this.borderRadius = 8});
  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.04 + _controller.value * 0.04)
                    : Colors.black.withValues(alpha: 0.04 + _controller.value * 0.04),
                Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.08 + _controller.value * 0.04)
                    : Colors.black.withValues(alpha: 0.08 + _controller.value * 0.04),
                Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withValues(alpha: 0.04 + _controller.value * 0.04)
                    : Colors.black.withValues(alpha: 0.04 + _controller.value * 0.04),
              ],
            ),
          ),
        );
      },
    );
  }
}
