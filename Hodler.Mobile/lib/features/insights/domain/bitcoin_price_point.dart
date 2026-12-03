import 'package:equatable/equatable.dart';

/// One stored daily close of a bitcoin, as the instance holds it.
///
/// The insights page charts the closes the API returns; it never invents a
/// point for a day the instance has no price for, so a gap in the history
/// stays a shorter series instead of becoming a flat or zero segment.
class BitcoinPricePoint extends Equatable {
  final DateTime date;
  final double price;

  const BitcoinPricePoint({required this.date, required this.price});

  @override
  List<Object?> get props => [date, price];
}
