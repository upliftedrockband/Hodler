import 'package:flutter/material.dart';

class FieldLabel extends StatelessWidget {
  final String labelText;

  const FieldLabel(
    this.labelText, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10.0),
      child: Column(
        children: [
          Text(
            labelText,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8)
        ],
      ),
    );
  }
}
