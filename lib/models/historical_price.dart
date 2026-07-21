import 'package:equatable/equatable.dart';

/// Data model representing a historical price record for charting and trend analysis.
class HistoricalPrice extends Equatable {
  /// Date of the price recording.
  final DateTime date;

  /// Metal price value on this specific date.
  final double price;

  /// Constructor
  const HistoricalPrice({
    required this.date,
    required this.price,
  });

  @override
  List<Object?> get props => [date, price];

  /// Creates a copy of this object with parameters modified.
  HistoricalPrice copyWith({
    DateTime? date,
    double? price,
  }) {
    return HistoricalPrice(
      date: date ?? this.date,
      price: price ?? this.price,
    );
  }

  /// Maps a dynamic JSON structure to a [HistoricalPrice] instance.
  factory HistoricalPrice.fromJson(Map<String, dynamic> json) {
    return HistoricalPrice(
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      price: (json['price'] as num? ?? 0.0).toDouble(),
    );
  }

  /// Exports this record to a JSON Map format.
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'price': price,
    };
  }
}
