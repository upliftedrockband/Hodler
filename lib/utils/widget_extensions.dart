// Extension for dividing widgets
import 'package:flutter/cupertino.dart';

extension Divide on List<Widget> {
  List<Widget> divide(Widget divider) {
    final List<Widget> dividedList = [];
    for (var i = 0; i < length; i++) {
      dividedList.add(this[i]);
      if (i != length - 1) {
        dividedList.add(divider);
      }
    }
    return dividedList;
  }
}