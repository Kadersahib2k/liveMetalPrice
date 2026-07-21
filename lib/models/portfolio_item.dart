import 'package:equatable/equatable.dart';

/// Data model representing a user holdings transaction in the metal portfolio.
class PortfolioItem extends Equatable {
  final String id;
  final String symbol;
  final double weight;
  final double purchasePrice; // Purchase price per unit (oz or gram)
  final DateTime purchaseDate;
  final String unit; // 'oz' or 'g'

  const PortfolioItem({
    required this.id,
    required this.symbol,
    required this.weight,
    required this.purchasePrice,
    required this.purchaseDate,
    required this.unit,
  });

  @override
  List<Object?> get props => [id, symbol, weight, purchasePrice, purchaseDate, unit];

  PortfolioItem copyWith({
    String? id,
    String? symbol,
    double? weight,
    double? purchasePrice,
    DateTime? purchaseDate,
    String? unit,
  }) {
    return PortfolioItem(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      weight: weight ?? this.weight,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'weight': weight,
      'purchasePrice': purchasePrice,
      'purchaseDate': purchaseDate.toIso8601String(),
      'unit': unit,
    };
  }

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      weight: (json['weight'] as num).toDouble(),
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      unit: json['unit'] as String,
    );
  }
}
