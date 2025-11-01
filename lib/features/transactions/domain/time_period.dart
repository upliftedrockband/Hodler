import 'package:flutter/material.dart';

enum TimePeriod {
  day('Last 24 hours', Duration(days: 1)),
  week('Last 7 Days', Duration(days: 7)),
  month('Last 30 Days', Duration(days: 30)),
  threeMonths('Last 3 Months', Duration(days: 90)),
  sixMonths('Last 6 Months', Duration(days: 180)),
  year('Last Year', Duration(days: 365)),
  all('All Time', null);

  final String label;
  final Duration? duration;

  const TimePeriod(this.label, this.duration);

  DateTimeRange? getDateRange() {
    if (duration == null) {
      return null;
    }
    final end = DateTime.now();
    final start = end.subtract(duration!);
    return DateTimeRange(start: start, end: end);
  }
}
