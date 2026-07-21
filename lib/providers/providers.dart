import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_service.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/services/local_storage_service.dart';
import '../models/metal_price.dart';
import '../models/user_settings.dart';
import '../models/portfolio_item.dart';
import '../models/price_alert.dart';
import '../repository/metal_repository.dart';
import '../repository/metal_repository_impl.dart';
import 'connectivity_provider.dart';

// --- Base Dependency Providers ---

/// Exposes the global [ApiClient] instance.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

/// Exposes the [ApiService] implementation.
final apiServiceProvider = Provider<ApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ApiServiceImpl(apiClient);
});

/// Exposes the [MetalRepository] contract.
final metalRepositoryProvider = Provider<MetalRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return MetalRepositoryImpl(apiService);
});

/// Exposes the [SharedPreferences] instance.
/// This must be overridden in `main.dart` during app startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences has not been initialized in ProviderScope.');
});

/// Exposes the global [LocalStorageService] instance.
/// This must be overridden in `main.dart` during app startup.
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('LocalStorageService has not been initialized in ProviderScope.');
});

// --- Settings State Management ---

/// Manages the [UserSettings] state and local persistence.
class SettingsNotifier extends StateNotifier<UserSettings> {
  final SharedPreferences _prefs;

  SettingsNotifier(this._prefs) : super(UserSettings.defaultSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    final rawSettings = _prefs.getString(AppConstants.keySettings);
    if (rawSettings != null) {
      try {
        state = UserSettings.fromJson(jsonDecode(rawSettings));
      } catch (e) {
        state = UserSettings.defaultSettings();
      }
    }
  }

  /// Updates the theme mode.
  Future<void> updateThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveSettings();
  }

  /// Updates the selected currency.
  Future<void> updateCurrency(String currency) async {
    state = state.copyWith(currency: currency);
    await _saveSettings();
  }

  /// Updates the refresh polling interval.
  Future<void> updateRefreshInterval(int seconds) async {
    state = state.copyWith(refreshInterval: seconds);
    await _saveSettings();
  }

  /// Updates the notification configuration.
  Future<void> toggleNotifications(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _saveSettings();
  }

  /// Updates the preferred precious metal unit ('oz' or 'g').
  Future<void> updatePreciousUnit(String unit) async {
    state = state.copyWith(preciousUnit: unit);
    await _saveSettings();
  }

  /// Updates the preferred base metal unit ('ton' or 'kg').
  Future<void> updateBaseUnit(String unit) async {
    state = state.copyWith(baseUnit: unit);
    await _saveSettings();
  }

  /// Updates the preferred language code ('en', 'hi', 'ta', 'ml').
  Future<void> updateLanguage(String languageCode) async {
    state = state.copyWith(language: languageCode);
    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    await _prefs.setString(AppConstants.keySettings, jsonEncode(state.toJson()));
  }
}

/// Provider exposing [SettingsNotifier] and its state.
final settingsProvider = StateNotifierProvider<SettingsNotifier, UserSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});

// --- Favorites State Management ---

/// Manages the list of favorite metal symbols.
class FavoritesNotifier extends StateNotifier<List<String>> {
  final SharedPreferences _prefs;

  FavoritesNotifier(this._prefs) : super([]) {
    _loadFavorites();
  }

  void _loadFavorites() {
    final list = _prefs.getStringList(AppConstants.keyFavorites);
    state = list ?? ['XAU', 'XAG'];
  }

  /// Toggles favorite status for a metal symbol.
  Future<void> toggleFavorite(String symbol) async {
    final upperSymbol = symbol.toUpperCase();
    if (state.contains(upperSymbol)) {
      state = state.where((item) => item != upperSymbol).toList();
    } else {
      state = [...state, upperSymbol];
    }
    await _prefs.setStringList(AppConstants.keyFavorites, state);
  }

  /// Checks if a metal is favorited.
  bool isFavorite(String symbol) {
    return state.contains(symbol.toUpperCase());
  }
}

/// Provider exposing [FavoritesNotifier] and its state.
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<String>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return FavoritesNotifier(prefs);
});

// --- Portfolio State Management ---

/// Manages user purchase transactions and holdings.
class PortfolioNotifier extends StateNotifier<List<PortfolioItem>> {
  final LocalStorageService _storageService;

  PortfolioNotifier(this._storageService) : super([]) {
    _loadHoldings();
  }

  Future<void> _loadHoldings() async {
    final holdings = await _storageService.getPortfolioHoldings();
    state = holdings;
  }

  Future<void> addHolding(PortfolioItem item) async {
    state = [...state, item];
    await _storageService.addPortfolioHolding(item);
  }

  Future<void> removeHolding(String id) async {
    state = state.where((item) => item.id != id).toList();
    await _storageService.removePortfolioHolding(id);
  }

  Future<void> clearPortfolio() async {
    state = [];
    await _storageService.clearPortfolio();
  }
}

final portfolioProvider = StateNotifierProvider<PortfolioNotifier, List<PortfolioItem>>((ref) {
  final storageService = ref.watch(localStorageServiceProvider);
  return PortfolioNotifier(storageService);
});

// --- Alerts State Management ---

/// Manages price target alerts.
class AlertsNotifier extends StateNotifier<List<PriceAlert>> {
  final LocalStorageService _storageService;

  AlertsNotifier(this._storageService) : super([]) {
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final alerts = await _storageService.getPriceAlerts();
    state = alerts;
  }

  Future<void> addAlert(PriceAlert alert) async {
    state = [...state, alert];
    await _storageService.addPriceAlert(alert);
  }

  Future<void> removeAlert(String id) async {
    state = state.where((item) => item.id != id).toList();
    await _storageService.removePriceAlert(id);
  }

  Future<void> toggleAlertActive(String id, bool active) async {
    PriceAlert? updatedAlert;
    state = state.map((item) {
      if (item.id == id) {
        updatedAlert = item.copyWith(isActive: active);
        return updatedAlert!;
      }
      return item;
    }).toList();

    if (updatedAlert != null) {
      await _storageService.updatePriceAlert(updatedAlert!);
    }
  }
}

final alertsProvider = StateNotifierProvider<AlertsNotifier, List<PriceAlert>>((ref) {
  final storageService = ref.watch(localStorageServiceProvider);
  return AlertsNotifier(storageService);
});

/// Exposes the most recently triggered alert to raise UI alerts/SnackBars.
final triggeredAlertProvider = StateProvider<PriceAlert?>((ref) => null);

// --- Live Metal Prices Polling Provider ---

/// Manages live price data fetching and coordinates automatic periodic refresh polling.
class MetalPricesNotifier extends StateNotifier<AsyncValue<List<MetalPrice>>> {
  final MetalRepository _repository;
  final Ref _ref;
  Timer? _timer;

  MetalPricesNotifier(this._repository, this._ref) : super(const AsyncLoading()) {
    fetchPrices();
    _startPolling();
    
    _ref.listen(settingsProvider, (previous, next) {
      if (previous?.currency != next.currency ||
          previous?.preciousUnit != next.preciousUnit ||
          previous?.baseUnit != next.baseUnit) {
        fetchPrices();
      }
      if (previous?.refreshInterval != next.refreshInterval) {
        _startPolling();
      }
    });

    _ref.listen(selectedStateProvider, (previous, next) {
      fetchPrices();
    });
  }

  /// Fetches latest prices from the Repository.
  Future<void> fetchPrices() async {
    final settings = _ref.read(settingsProvider);
    final prefs = _ref.read(sharedPreferencesProvider);
    final cacheKey = 'cached_prices_${settings.currency}';

    try {
      state = AsyncLoading<List<MetalPrice>>().copyWithPrevious(state);
      
      final isOnline = _ref.read(connectivityProvider);
      if (!isOnline) {
        throw Exception('Device is offline');
      }
      
      final selectedState = _ref.read(selectedStateProvider);
      final symbols = AppConstants.supportedMetals.map((m) => m.symbol).toList();
      
      final prices = await _repository.getAllMetalPrices(symbols, settings.currency);
      
      // Save successfully fetched prices to local cache
      final pricesJson = jsonEncode(prices.map((p) => p.toJson()).toList());
      await prefs.setString(cacheKey, pricesJson);
      
      // Apply state-wise markup if the active currency is Indian Rupees (INR)
      final adjustedPrices = prices.map((p) {
        if (settings.currency == 'INR') {
          final markup = selectedState['markup'] as double;
          return p.copyWith(
            price: p.price * markup,
            prevClosePrice: p.prevClosePrice * markup,
            change: p.change * markup,
            high: p.high * markup,
            low: p.low * markup,
            open: p.open * markup,
            close: p.close * markup,
          );
        }
        return p;
      }).toList();

      final displayPrices = adjustedPrices
          .map((p) => p.toDisplayPrice(settings.preciousUnit, settings.baseUnit))
          .toList();

      state = AsyncData(displayPrices);

      // Perform real-time trigger checking of user-defined target alerts
      _checkAlerts(displayPrices);
    } catch (e, st) {
      // Attempt to load from cache on failure/offline
      final cachedJson = prefs.getString(cacheKey);
      if (cachedJson != null) {
        try {
          final List<dynamic> decoded = jsonDecode(cachedJson);
          final cachedPrices = decoded.map((json) => MetalPrice.fromJson(json)).toList();
          
          final selectedState = _ref.read(selectedStateProvider);
          final adjustedPrices = cachedPrices.map((p) {
            if (settings.currency == 'INR') {
              final markup = selectedState['markup'] as double;
              return p.copyWith(
                price: p.price * markup,
                prevClosePrice: p.prevClosePrice * markup,
                change: p.change * markup,
                high: p.high * markup,
                low: p.low * markup,
                open: p.open * markup,
                close: p.close * markup,
              );
            }
            return p;
          }).toList();

          final displayPrices = adjustedPrices
              .map((p) => p.toDisplayPrice(settings.preciousUnit, settings.baseUnit))
              .toList();

          state = AsyncData(displayPrices);
          _checkAlerts(displayPrices);
          return;
        } catch (_) {
          // Fall through to error state if parse fails
        }
      }
      state = AsyncError(e, st);
    }
  }

  void _checkAlerts(List<MetalPrice> currentPrices) {
    final alerts = _ref.read(alertsProvider);
    final activeAlerts = alerts.where((a) => a.isActive).toList();
    if (activeAlerts.isEmpty) return;

    for (final alert in activeAlerts) {
      final match = currentPrices.firstWhere(
        (p) => p.symbol.toUpperCase() == alert.symbol.toUpperCase(),
        orElse: () => currentPrices.first,
      );
      if (match.symbol.toUpperCase() != alert.symbol.toUpperCase()) continue;

      bool isTriggered = false;
      if (alert.isAbove && match.price >= alert.targetPrice) {
        isTriggered = true;
      } else if (!alert.isAbove && match.price <= alert.targetPrice) {
        isTriggered = true;
      }

      if (isTriggered) {
        // Broadcast the triggered alert object to notification stream
        _ref.read(triggeredAlertProvider.notifier).state = alert;
        // Automatically deactivate it so it doesn't fire repeatedly
        _ref.read(alertsProvider.notifier).toggleAlertActive(alert.id, false);
      }
    }
  }

  void _startPolling() {
    _timer?.cancel();
    final settings = _ref.read(settingsProvider);
    _timer = Timer.periodic(Duration(seconds: settings.refreshInterval), (_) {
      fetchPrices();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// State provider storing the selected Indian State for markup pricing.
final selectedStateProvider = StateProvider<Map<String, dynamic>>((ref) {
  return AppConstants.indianStates.first; // Defaults to the first state in the list
});

/// Provider exposing the live prices list.
final metalPricesProvider = StateNotifierProvider<MetalPricesNotifier, AsyncValue<List<MetalPrice>>>((ref) {
  final repo = ref.watch(metalRepositoryProvider);
  return MetalPricesNotifier(repo, ref);
});
