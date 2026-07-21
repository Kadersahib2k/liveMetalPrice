import '../models/historical_price.dart';
import '../models/metal_price.dart';

/// Contract representing data-fetch methods for metal pricing.
/// Decouples the presentation layer from the networking details.
abstract class MetalRepository {
  /// Retrieves pricing for a single metal symbol.
  ///
  /// [symbol] The metal identifier, e.g. 'XAU'.
  /// [currency] The currency code, e.g. 'USD'.
  Future<MetalPrice> getMetalPrice(String symbol, String currency);

  /// Retrieves pricing for a batch of metals in a single call.
  ///
  /// [symbols] List of metal symbol strings.
  /// [currency] The currency code.
  Future<List<MetalPrice>> getAllMetalPrices(List<String> symbols, String currency);

  /// Retrieves historical metrics for charting.
  ///
  /// [symbol] The metal symbol.
  /// [currency] The currency code.
  /// [daysLimit] The count of historical points.
  Future<List<HistoricalPrice>> getHistoricalPrices(String symbol, String currency, {int daysLimit = 30});
}
