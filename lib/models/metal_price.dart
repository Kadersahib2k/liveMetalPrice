import 'package:equatable/equatable.dart';

/// Data model representing the live pricing and market metrics of a specific metal.
class MetalPrice extends Equatable {
  /// Unique identifier or trading symbol of the metal (e.g., 'XAU' for Gold).
  final String symbol;

  /// Human-readable name of the metal (e.g., 'Gold').
  final String name;

  /// Current market spot price.
  final double price;

  /// Market price from the previous session close.
  final double prevClosePrice;

  /// Nominal price difference (current price minus previous close).
  final double change;

  /// Percentage change value (e.g. +1.25%).
  final double changePercent;

  /// Highest price point achieved during the current trading session.
  final double high;

  /// Lowest price point reached during the current session.
  final double low;

  /// Price at which the current trading session opened.
  final double open;

  /// Price at which the previous trading session closed.
  final double close;

  /// Selected fiat currency for price conversion (e.g. 'USD', 'EUR').
  final String currency;

  /// Unit of measurement (e.g. 'oz' for ounce, 'ton' for base metals).
  final String unit;

  /// Category of the metal ('Precious' or 'Base').
  final String category;

  /// Timestamp of the last successful price update.
  final DateTime lastUpdated;

  /// Constructor
  const MetalPrice({
    required this.symbol,
    required this.name,
    required this.price,
    required this.prevClosePrice,
    required this.change,
    required this.changePercent,
    required this.high,
    required this.low,
    required this.open,
    required this.close,
    required this.currency,
    required this.unit,
    required this.category,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [
        symbol,
        name,
        price,
        prevClosePrice,
        change,
        changePercent,
        high,
        low,
        open,
        close,
        currency,
        unit,
        category,
        lastUpdated,
      ];

  /// Creates a copy of this MetalPrice object but with the given fields replaced with the new values.
  MetalPrice copyWith({
    String? symbol,
    String? name,
    double? price,
    double? prevClosePrice,
    double? change,
    double? changePercent,
    double? high,
    double? low,
    double? open,
    double? close,
    String? currency,
    String? unit,
    String? category,
    DateTime? lastUpdated,
  }) {
    return MetalPrice(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      price: price ?? this.price,
      prevClosePrice: prevClosePrice ?? this.prevClosePrice,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
      high: high ?? this.high,
      low: low ?? this.low,
      open: open ?? this.open,
      close: close ?? this.close,
      currency: currency ?? this.currency,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Maps a dynamic JSON map structure to a [MetalPrice] instance.
  factory MetalPrice.fromJson(Map<String, dynamic> json) {
    // Helper to safely parse numbers that might arrive as double, int, or String
    double toDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? 0.0;
      return 0.0;
    }

    return MetalPrice(
      symbol: json['symbol'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: toDouble(json['price']),
      prevClosePrice: toDouble(json['prev_close_price'] ?? json['prev_close']),
      change: toDouble(json['change']),
      changePercent: toDouble(json['change_percent'] ?? json['chg_pct'] ?? json['pc']),
      high: toDouble(json['high']),
      low: toDouble(json['low']),
      open: toDouble(json['open']),
      close: toDouble(json['close'] ?? json['prev_close']),
      currency: json['currency'] as String? ?? 'USD',
      unit: json['unit'] as String? ?? 'oz',
      category: json['category'] as String? ?? 'Precious',
      lastUpdated: json['last_updated'] != null
          ? DateTime.tryParse(json['last_updated'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  /// Exports this [MetalPrice] instance to a JSON Map format.
  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'price': price,
      'prev_close_price': prevClosePrice,
      'change': change,
      'change_percent': changePercent,
      'high': high,
      'low': low,
      'open': open,
      'close': close,
      'currency': currency,
      'unit': unit,
      'category': category,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  /// Converts the current price metrics to display versions based on the user's preferred weight units.
  ///
  /// [preferredPreciousUnit] Preferred troy ounce ('oz') or gram ('g') unit.
  /// [preferredBaseUnit] Preferred metric ton ('ton') or kilogram ('kg') unit.
  MetalPrice toDisplayPrice(String preferredPreciousUnit, String preferredBaseUnit) {
    if (unit == 'oz' && preferredPreciousUnit == 'g') {
      const conversionFactor = 31.1034768; // 1 Troy oz = 31.1034768 grams
      return copyWith(
        price: price / conversionFactor,
        prevClosePrice: prevClosePrice / conversionFactor,
        change: change / conversionFactor,
        high: high / conversionFactor,
        low: low / conversionFactor,
        open: open / conversionFactor,
        close: close / conversionFactor,
        unit: 'g',
      );
    } else if (unit == 'oz' && preferredPreciousUnit == '10g') {
      const conversionFactor = 3.11034768; // 1 Troy oz = 3.11034768 of 10g units
      return copyWith(
        price: price / conversionFactor,
        prevClosePrice: prevClosePrice / conversionFactor,
        change: change / conversionFactor,
        high: high / conversionFactor,
        low: low / conversionFactor,
        open: open / conversionFactor,
        close: close / conversionFactor,
        unit: '10g',
      );
    } else if (unit == 'ton' && preferredBaseUnit == 'kg') {
      const conversionFactor = 1000.0; // 1 Metric Ton = 1000 kg
      return copyWith(
        price: price / conversionFactor,
        prevClosePrice: prevClosePrice / conversionFactor,
        change: change / conversionFactor,
        high: high / conversionFactor,
        low: low / conversionFactor,
        open: open / conversionFactor,
        close: close / conversionFactor,
        unit: 'kg',
      );
    }
    return this;
  }
}
