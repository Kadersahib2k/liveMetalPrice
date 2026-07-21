import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/portfolio_item.dart';
import '../../models/price_alert.dart';

/// Service managing local data storage persistence using [SharedPreferences].
/// This acts as the single source of truth for user portfolios and price alerts.
class LocalStorageService {
  final SharedPreferences _prefs;

  static const String _keyPortfolio = 'pref_portfolio_holdings';
  static const String _keyAlerts = 'pref_price_alerts';

  /// Constructor
  LocalStorageService(this._prefs);

  // --- Portfolio Operations ---

  /// Fetches user holdings from local storage.
  Future<List<PortfolioItem>> getPortfolioHoldings() async {
    final raw = _prefs.getString(_keyPortfolio);
    if (raw != null) {
      try {
        final List<dynamic> decoded = jsonDecode(raw);
        return decoded.map((item) => PortfolioItem.fromJson(item)).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  /// Saves a purchase transaction locally.
  Future<void> addPortfolioHolding(PortfolioItem item) async {
    final list = await getPortfolioHoldings();
    list.add(item);
    await _prefs.setString(_keyPortfolio, jsonEncode(list.map((i) => i.toJson()).toList()));
  }

  /// Deletes a transaction from local storage.
  Future<void> removePortfolioHolding(String id) async {
    final list = (await getPortfolioHoldings()).where((item) => item.id != id).toList();
    await _prefs.setString(_keyPortfolio, jsonEncode(list.map((i) => i.toJson()).toList()));
  }

  /// Wipes the portfolio list from local storage.
  Future<void> clearPortfolio() async {
    await _prefs.remove(_keyPortfolio);
  }

  // --- Price Alerts Operations ---

  /// Fetches price alerts from local storage.
  Future<List<PriceAlert>> getPriceAlerts() async {
    final raw = _prefs.getString(_keyAlerts);
    if (raw != null) {
      try {
        final List<dynamic> decoded = jsonDecode(raw);
        return decoded.map((item) => PriceAlert.fromJson(item)).toList();
      } catch (_) {
        return [];
      }
    }
    return [];
  }

  /// Saves an alert locally.
  Future<void> addPriceAlert(PriceAlert alert) async {
    final list = await getPriceAlerts();
    list.add(alert);
    await _prefs.setString(_keyAlerts, jsonEncode(list.map((i) => i.toJson()).toList()));
  }

  /// Removes an alert from local storage.
  Future<void> removePriceAlert(String id) async {
    final list = (await getPriceAlerts()).where((item) => item.id != id).toList();
    await _prefs.setString(_keyAlerts, jsonEncode(list.map((i) => i.toJson()).toList()));
  }

  /// Toggles activation state of a price alert.
  Future<void> updatePriceAlert(PriceAlert alert) async {
    final list = (await getPriceAlerts()).map((item) {
      if (item.id == alert.id) {
        return alert;
      }
      return item;
    }).toList();
    await _prefs.setString(_keyAlerts, jsonEncode(list.map((i) => i.toJson()).toList()));
  }
}
