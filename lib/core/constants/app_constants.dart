/// Core constants used throughout the Live Metal Prices application.
class AppConstants {
  AppConstants._();

  /// App Name
  static const String appName = 'Metal Price App';

  /// Default polling interval in seconds
  static const int defaultRefreshInterval = 5;

  /// Default currency for display
  static const String defaultCurrency = 'INR';

  /// Default unit for precious metals (grams)
  static const String defaultPreciousUnit = 'g';

  /// Default unit for base metals (tons or pounds)
  static const String defaultBaseUnit = 'ton';

  /// Supported Currencies
  static const List<String> supportedCurrencies = ['USD', 'EUR', 'GBP', 'AUD', 'CAD', 'JPY', 'INR'];

  /// Refresh intervals in seconds
  static const List<int> refreshIntervals = [5, 15, 30, 60, 120];

  /// Shared Preferences Keys
  static const String keyFavorites = 'pref_favorite_metals';
  static const String keySettings = 'pref_user_settings';

  /// Supported Indian States with custom price markups
  static const List<Map<String, dynamic>> indianStates = [
    {'name': 'India', 'code': 'IN', 'markup': 1.000, 'city': 'National Base'},
    {'name': 'Maharashtra', 'code': 'MH', 'markup': 1.002, 'city': 'Mumbai'},
    {'name': 'Tamil Nadu', 'code': 'TN', 'markup': 1.008, 'city': 'Chennai'},
    {'name': 'Delhi', 'code': 'DL', 'markup': 1.000, 'city': 'New Delhi'},
    {'name': 'West Bengal', 'code': 'WB', 'markup': 1.004, 'city': 'Kolkata'},
    {'name': 'Karnataka', 'code': 'KA', 'markup': 1.006, 'city': 'Bengaluru'},
    {'name': 'Kerala', 'code': 'KL', 'markup': 1.011, 'city': 'Kochi'},
    {'name': 'Gujarat', 'code': 'GJ', 'markup': 1.003, 'city': 'Ahmedabad'},
    {'name': 'Telangana', 'code': 'TS', 'markup': 1.007, 'city': 'Hyderabad'},
    {'name': 'Andhra Pradesh', 'code': 'AP', 'markup': 1.007, 'city': 'Vijayawada'},
    {'name': 'Uttar Pradesh', 'code': 'UP', 'markup': 1.001, 'city': 'Lucknow'},
    {'name': 'Rajasthan', 'code': 'RJ', 'markup': 1.002, 'city': 'Jaipur'},
    {'name': 'Punjab', 'code': 'PB', 'markup': 1.003, 'city': 'Chandigarh'},
  ];

  /// Supported Metals Configuration
  static const List<MetalConfig> supportedMetals = [
    MetalConfig(
      symbol: 'XAU',
      name: 'Gold (24K)',
      category: 'Precious',
      unit: 'oz',
      description: 'Pure 24 Carat Gold (99.9% purity), typically used for investment coins and bars.',
    ),
    MetalConfig(
      symbol: 'XAU22K',
      name: 'Gold (22K)',
      category: 'Precious',
      unit: 'oz',
      description: '22 Carat Gold (91.6% purity), the standard gold purity used for making jewelry in India.',
    ),
    MetalConfig(
      symbol: 'XAG',
      name: 'Silver',
      category: 'Precious',
      unit: 'oz',
      description: 'Silver is a soft, white, lustrous transition metal that exhibits the highest electrical conductivity of any element.',
    ),
    MetalConfig(
      symbol: 'XPT',
      name: 'Platinum',
      category: 'Precious',
      unit: 'oz',
      description: 'Platinum is a dense, malleable, ductile, highly unreactive, precious, silver-ish-white transition metal.',
    ),
    MetalConfig(
      symbol: 'XPD',
      name: 'Palladium',
      category: 'Precious',
      unit: 'oz',
      description: 'Palladium is a rare and lustrous silvery-white metal that is used extensively in catalytic converters.',
    ),
    MetalConfig(
      symbol: 'XCU',
      name: 'Copper',
      category: 'Base',
      unit: 'ton',
      description: 'Copper is a soft, malleable, and ductile metal with very high thermal and electrical conductivity.',
    ),
    MetalConfig(
      symbol: 'XAL',
      name: 'Aluminum',
      category: 'Base',
      unit: 'ton',
      description: 'Aluminum is a silvery-white, lightweight, nonmagnetic and ductile metal in the boron group.',
    ),
    MetalConfig(
      symbol: 'XZN',
      name: 'Zinc',
      category: 'Base',
      unit: 'ton',
      description: 'Zinc is a slightly brittle metal at room temperature, with a blue-silvery appearance when oxidation is removed.',
    ),
    MetalConfig(
      symbol: 'XNI',
      name: 'Nickel',
      category: 'Base',
      unit: 'ton',
      description: 'Nickel is a silvery-white lustrous metal with a slight golden tinge. It is hard and ductile.',
    ),
  ];
}

/// Configuration details for a specific metal type.
class MetalConfig {
  /// Unique symbol representing the metal (e.g. XAU)
  final String symbol;

  /// Human readable name
  final String name;

  /// Category (Precious or Base)
  final String category;

  /// Unit of measurement
  final String unit;

  /// Description of the metal
  final String description;

  /// Constructor
  const MetalConfig({
    required this.symbol,
    required this.name,
    required this.category,
    required this.unit,
    required this.description,
  });
}
