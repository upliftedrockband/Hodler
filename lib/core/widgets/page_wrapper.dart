import 'package:flutter/cupertino.dart';

import '../constants/ui_constants.dart';

class PageWrapper extends StatelessWidget {
  final Widget child;

  const PageWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        top: true,
        child: Padding(
          padding: const EdgeInsets.all(UiConstants.spacingXl),
          child: child,
        ));
  }
}
