import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:live_metal_prices/models/metal_price.dart';
import 'package:live_metal_prices/models/user_settings.dart';

void main() {
  group('MetalPrice Model Tests', () {
    test('should parse MetalPrice from valid JSON', () {
      final json = {
        'symbol': 'XAU',
        'name': 'Gold',
        'price': 2335.50,
        'prev_close': 2310.20,
        'change': 25.30,
        'change_percent': 1.09,
        'high': 2340.00,
        'low': 2305.00,
        'open': 2315.00,
        'currency': 'USD',
        'unit': 'oz',
        'last_updated': '2026-07-14T10:00:00Z',
      };

      final price = MetalPrice.fromJson(json);

      expect(price.symbol, 'XAU');
      expect(price.name, 'Gold');
      expect(price.price, 2335.50);
      expect(price.change, 25.30);
      expect(price.changePercent, 1.09);
      expect(price.currency, 'USD');
      expect(price.unit, 'oz');
    });

    test('should export MetalPrice to valid JSON', () {
      final price = MetalPrice(
        symbol: 'XAG',
        name: 'Silver',
        price: 29.80,
        prevClosePrice: 29.50,
        change: 0.30,
        changePercent: 1.01,
        high: 30.00,
        low: 29.20,
        open: 29.40,
        close: 29.50,
        currency: 'USD',
        unit: 'oz',
        category: 'Precious',
        lastUpdated: DateTime.parse('2026-07-14T10:00:00Z'),
      );

      final json = price.toJson();

      expect(json['symbol'], 'XAG');
      expect(json['name'], 'Silver');
      expect(json['price'], 29.80);
      expect(json['currency'], 'USD');
    });
  });

  group('UserSettings Model Tests', () {
    test('should load default configurations', () {
      final settings = UserSettings.defaultSettings();
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.currency, 'INR');
      expect(settings.refreshInterval, 5);
      expect(settings.notificationsEnabled, false);
      expect(settings.preciousUnit, 'g');
    });

    test('should support copyWith modifications', () {
      final settings = UserSettings.defaultSettings();
      final updated = settings.copyWith(
        themeMode: ThemeMode.dark,
        currency: 'EUR',
        refreshInterval: 15,
      );

      expect(updated.themeMode, ThemeMode.dark);
      expect(updated.currency, 'EUR');
      expect(updated.refreshInterval, 15);
      // should preserve notification state
      expect(updated.notificationsEnabled, false);
    });
  });
}
