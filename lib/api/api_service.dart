import 'dart:math';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/constants/endpoints.dart';
import '../core/network/api_client.dart';
import '../models/historical_price.dart';
import '../models/metal_price.dart';

/// Abstract API Service outlining data-retrieval contracts for metal pricing.
abstract class ApiService {
  /// Fetches the current live spot price metrics for a metal symbol in a specific fiat currency.
  ///
  /// [symbol] The metal symbol (e.g., 'XAU', 'XAG').
  /// [currency] The target currency (e.g., 'USD', 'EUR').
  Future<MetalPrice> fetchMetalPrice(String symbol, String currency);

  /// Fetches historical prices for trend charts.
  ///
  /// [symbol] The metal symbol.
  /// [currency] The target currency.
  /// [daysLimit] The count of historical days to fetch.
  Future<List<HistoricalPrice>> fetchHistoricalPrices(String symbol, String currency, {int daysLimit = 30});
}

/// Concrete implementation of [ApiService] utilizing the [ApiClient].
/// Supports both Live querying (if API key is present) and Simulation mode.
class ApiServiceImpl implements ApiService {
  final ApiClient _apiClient;
  final Random _random = Random();

  /// Constructor
  ApiServiceImpl(this._apiClient);

  /// Checks if a valid API key is configured.
  bool get _isLiveMode => (dotenv.env['API_KEY'] ?? '').isNotEmpty;

  @override
  Future<MetalPrice> fetchMetalPrice(String symbol, String currency) async {
    final upperSymbol = symbol.toUpperCase();
    if (upperSymbol == 'XAU22K') {
      final pureGold = await fetchMetalPrice('XAU', currency);
      const factor = 22.0 / 24.0;
      return pureGold.copyWith(
        symbol: 'XAU22K',
        name: 'Gold (22K)',
        price: pureGold.price * factor,
        prevClosePrice: pureGold.prevClosePrice * factor,
        change: pureGold.change * factor,
        high: pureGold.high * factor,
        low: pureGold.low * factor,
        open: pureGold.open * factor,
        close: pureGold.close * factor,
      );
    }

    if (_isLiveMode) {
      return _fetchLivePrice(symbol, currency);
    } else {
      return _fetchSimulatedPrice(symbol, currency);
    }
  }

  @override
  Future<List<HistoricalPrice>> fetchHistoricalPrices(String symbol, String currency, {int daysLimit = 30}) async {
    final upperSymbol = symbol.toUpperCase();
    if (upperSymbol == 'XAU22K') {
      final pureGoldHistory = await fetchHistoricalPrices('XAU', currency, daysLimit: daysLimit);
      const factor = 22.0 / 24.0;
      return pureGoldHistory.map((hp) => hp.copyWith(price: hp.price * factor)).toList();
    }

    if (_isLiveMode) {
      return _fetchLiveHistorical(symbol, currency, daysLimit);
    } else {
      return _fetchSimulatedHistorical(symbol, currency, daysLimit);
    }
  }

  // --- Live API Handlers ---

  Future<MetalPrice> _fetchLivePrice(String symbol, String currency) async {
    final endpoint = Endpoints.livePrice(symbol.toUpperCase(), currency.toUpperCase());
    
    // Perform GET request
    final response = await _apiClient.get<Map<String, dynamic>>(endpoint);
    final data = response.data;

    // GoldAPI returns properties like price, low, high, open, chg (change), pc (prev close)
    return MetalPrice(
      symbol: symbol.toUpperCase(),
      name: _getMetalName(symbol),
      price: (data['price'] as num? ?? 0.0).toDouble(),
      prevClosePrice: (data['prev_close_price'] ?? data['prev_close'] ?? data['open'] ?? 0.0).toDouble(),
      change: (data['chg'] ?? data['change'] ?? 0.0).toDouble(),
      changePercent: (data['chg_pct'] ?? data['change_percent'] ?? 0.0).toDouble(),
      high: (data['high'] ?? data['price'] ?? 0.0).toDouble(),
      low: (data['low'] ?? data['price'] ?? 0.0).toDouble(),
      open: (data['open'] ?? data['price'] ?? 0.0).toDouble(),
      close: (data['close'] ?? data['price'] ?? 0.0).toDouble(),
      currency: currency.toUpperCase(),
      unit: _getMetalUnit(symbol),
      category: _getMetalCategory(symbol),
      lastUpdated: DateTime.now(),
    );
  }

  Future<List<HistoricalPrice>> _fetchLiveHistorical(String symbol, String currency, int daysLimit) async {
    // Note: GoldAPI historical fetches usually require individual date queries.
    // For this implementation plan, we will fallback to generated trend charts 
    // to provide visual TradingView-like charts even in live testing mode 
    // unless an enterprise API containing bulk series is configured.
    // This is marked with a TODO comment to allow developer scaling.
    
    // TODO: Integrate enterprise-level multi-day history API query if available.
    return _fetchSimulatedHistorical(symbol, currency, daysLimit);
  }

  // --- High-Fidelity Simulation Handlers ---

  Future<MetalPrice> _fetchSimulatedPrice(String symbol, String currency) async {
    // Simulate network latency (200 - 800ms)
    await Future.delayed(Duration(milliseconds: 300 + _random.nextInt(500)));

    final basePrice = _getSimulatedBasePrice(symbol, currency);
    
    // Generate slight live price fluctuation (-0.8% to +0.8%)
    final fluctuationPercent = (_random.nextDouble() * 1.6) - 0.8;
    final livePrice = basePrice * (1 + fluctuationPercent / 100);
    
    // Previous session close price
    final prevClosePercent = (_random.nextDouble() * 1.2) - 0.6;
    final prevClose = basePrice * (1 + prevClosePercent / 100);

    final change = livePrice - prevClose;
    final changePercent = (change / prevClose) * 100;

    // High and Low calculations
    final highSpread = _random.nextDouble() * 0.5;
    final lowSpread = _random.nextDouble() * 0.5;
    final high = max(livePrice, prevClose) * (1 + highSpread / 100);
    final low = min(livePrice, prevClose) * (1 - lowSpread / 100);

    return MetalPrice(
      symbol: symbol.toUpperCase(),
      name: _getMetalName(symbol),
      price: livePrice,
      prevClosePrice: prevClose,
      change: change,
      changePercent: changePercent,
      high: high,
      low: low,
      open: prevClose * (1 + (_random.nextDouble() * 0.2 - 0.1) / 100),
      close: prevClose,
      currency: currency.toUpperCase(),
      unit: _getMetalUnit(symbol),
      category: _getMetalCategory(symbol),
      lastUpdated: DateTime.now(),
    );
  }

  Future<List<HistoricalPrice>> _fetchSimulatedHistorical(String symbol, String currency, int daysLimit) async {
    final basePrice = _getSimulatedBasePrice(symbol, currency);
    final List<HistoricalPrice> history = [];
    final now = DateTime.now();

    double currentPrice = basePrice;
    
    if (daysLimit == 1) {
      // Generate 24 hourly points for 1D chart
      for (int i = 0; i < 24; i++) {
        final date = now.subtract(Duration(hours: i));
        
        // Slightly smaller walk for hourly changes (-0.3% to +0.3%)
        final walk = (_random.nextDouble() * 0.6) - 0.3;
        currentPrice = currentPrice * (1 + walk / 100);

        history.add(HistoricalPrice(
          date: date,
          price: currentPrice,
        ));
      }
    } else {
      // Generate historical points moving backwards
      for (int i = 0; i < daysLimit; i++) {
        final date = now.subtract(Duration(days: i));
        
        // Random walk price change
        final walk = (_random.nextDouble() * 2.0) - 1.0; // -1% to +1%
        currentPrice = currentPrice * (1 + walk / 100);

        history.add(HistoricalPrice(
          date: DateTime(date.year, date.month, date.day),
          price: currentPrice,
        ));
      }
    }

    // Return chronological order (oldest first)
    return history.reversed.toList();
  }

  // --- Helper Utility Methods ---

  String _getMetalName(String symbol) {
    switch (symbol.toUpperCase()) {
      case 'XAU': return 'Gold (24K)';
      case 'XAU22K': return 'Gold (22K)';
      case 'XAG': return 'Silver';
      case 'XPT': return 'Platinum';
      case 'XPD': return 'Palladium';
      case 'XCU': return 'Copper';
      case 'XAL': return 'Aluminum';
      case 'XZN': return 'Zinc';
      case 'XNI': return 'Nickel';
      default: return 'Metal ($symbol)';
    }
  }

  String _getMetalUnit(String symbol) {
    switch (symbol.toUpperCase()) {
      case 'XAU':
      case 'XAU22K':
      case 'XAG':
      case 'XPT':
      case 'XPD':
        return 'oz';
      default:
        return 'ton';
    }
  }

  String _getMetalCategory(String symbol) {
    switch (symbol.toUpperCase()) {
      case 'XAU':
      case 'XAU22K':
      case 'XAG':
      case 'XPT':
      case 'XPD':
        return 'Precious';
      default:
        return 'Base';
    }
  }

  double _getSimulatedBasePrice(String symbol, String currency) {
    // Base prices in USD (adjusted for actual July 2026 spot values)
    double usdBase = 4463.50;
    switch (symbol.toUpperCase()) {
      case 'XAU': usdBase = 4463.50; break; // Gold 24K (~$4463/oz)
      case 'XAU22K': usdBase = 4463.50 * (22.0 / 24.0); break; // Gold 22K
      case 'XAG': usdBase = 70.75; break;   // Silver (~$70.75/oz)
      case 'XPT': usdBase = 1194.50; break; // Platinum (~$1194.50/oz)
      case 'XPD': usdBase = 1005.90; break; // Palladium (~$1005.90/oz)
      case 'XCU': usdBase = 9520.00; break; // Copper
      case 'XAL': usdBase = 2480.00; break; // Aluminum
      case 'XZN': usdBase = 2780.00; break; // Zinc
      case 'XNI': usdBase = 16800.00; break; // Nickel
    }

    // Quick approximate conversion rates for USD to currency
    double conversionRate = 1.0;
    switch (currency.toUpperCase()) {
      case 'EUR': conversionRate = 0.92; break;
      case 'GBP': conversionRate = 0.79; break;
      case 'AUD': conversionRate = 1.51; break;
      case 'CAD': conversionRate = 1.37; break;
      case 'JPY': conversionRate = 158.20; break;
      case 'INR': 
        // 83.50 base exchange rate * 1.185 local markup (includes 15% import duties + 3% GST + agricultural cess)
        conversionRate = 83.50 * 1.185; 
        break;
    }

    return usdBase * conversionRate;
  }
}
