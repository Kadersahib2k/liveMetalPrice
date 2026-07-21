import 'package:equatable/equatable.dart';

/// Data model representing a target price alert rule.
class PriceAlert extends Equatable {
  final String id;
  final String symbol;
  final double targetPrice;
  final bool isAbove; // true if alert triggers when price >= target, false when price <= target
  final bool isActive;

  const PriceAlert({
    required this.id,
    required this.symbol,
    required this.targetPrice,
    required this.isAbove,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, symbol, targetPrice, isAbove, isActive];

  PriceAlert copyWith({
    String? id,
    String? symbol,
    double? targetPrice,
    bool? isAbove,
    bool? isActive,
  }) {
    return PriceAlert(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      targetPrice: targetPrice ?? this.targetPrice,
      isAbove: isAbove ?? this.isAbove,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'targetPrice': targetPrice,
      'isAbove': isAbove,
      'isActive': isActive,
    };
  }

  factory PriceAlert.fromJson(Map<String, dynamic> json) {
    return PriceAlert(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      targetPrice: (json['targetPrice'] as num).toDouble(),
      isAbove: json['isAbove'] as bool,
      isActive: json['isActive'] as bool,
    );
  }
}
