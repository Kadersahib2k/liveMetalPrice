/// API Endpoints for fetching live metal prices.
/// This configuration is ready to map to external APIs like GoldAPI.io.
class Endpoints {
  Endpoints._();

  /// Gets the full URL path for a given metal symbol and currency.
  /// Example for Gold (XAU) in USD: https://api.goldapi.io/api/XAU/USD
  ///
  /// [symbol] The metal symbol, e.g. XAU, XAG.
  /// [currency] The currency, e.g. USD, EUR.
  static String livePrice(String symbol, String currency) {
    return '/$symbol/$currency';
  }

  /// Optional endpoint to fetch historical series data.
  ///
  /// [symbol] The metal symbol.
  /// [currency] The currency.
  /// [date] The target date format (e.g. YYYYMMDD).
  static String historicalPrice(String symbol, String currency, String date) {
    return '/$symbol/$currency/$date';
  }
}
