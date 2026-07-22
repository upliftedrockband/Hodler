import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';

class ContentWrapper extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;

  const ContentWrapper({super.key, required this.child, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: context.institutionalZincCard,
      child: child,
    );
  }
}
