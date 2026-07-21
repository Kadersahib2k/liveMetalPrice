import '../api/api_service.dart';
import '../models/historical_price.dart';
import '../models/metal_price.dart';
import 'metal_repository.dart';

/// Concrete implementation of the [MetalRepository] pattern.
/// Acts as the coordinator for API data extraction.
class MetalRepositoryImpl implements MetalRepository {
  final ApiService _apiService;

  /// Constructor
  MetalRepositoryImpl(this._apiService);

  @override
  Future<MetalPrice> getMetalPrice(String symbol, String currency) async {
    try {
      return await _apiService.fetchMetalPrice(symbol, currency);
    } catch (e) {
      // Re-throw custom API Exception mapped from the API client / exception handler
      rethrow;
    }
  }

  @override
  Future<List<MetalPrice>> getAllMetalPrices(List<String> symbols, String currency) async {
    try {
      // Fetch prices in parallel for optimal network performance
      final futures = symbols.map((symbol) => getMetalPrice(symbol, currency)).toList();
      final results = await Future.wait(futures);
      return results;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<HistoricalPrice>> getHistoricalPrices(String symbol, String currency, {int daysLimit = 30}) async {
    try {
      return await _apiService.fetchHistoricalPrices(symbol, currency, daysLimit: daysLimit);
    } catch (e) {
      rethrow;
    }
  }
}
