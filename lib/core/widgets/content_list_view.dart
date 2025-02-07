import 'package:flutter/cupertino.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';

class ContentListView extends StatelessWidget {
  final List<Widget> items;

  const ContentListView({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: items.divide(const SizedBox(height: 12)),
    );
  }
}
