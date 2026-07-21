import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Data model representing user customization settings.
class UserSettings extends Equatable {
  /// Theme choice represented as an enum: [ThemeMode.light], [ThemeMode.dark], or [ThemeMode.system].
  final ThemeMode themeMode;

  /// Default currency code for metal price values (e.g. USD, EUR).
  final String currency;

  /// Polling frequency rate in seconds.
  final int refreshInterval;

  /// Flag indicating if push notifications are enabled (future setup).
  final bool notificationsEnabled;

  /// Preferred weight unit for precious metals ('oz' or 'g').
  final String preciousUnit;

  /// Preferred weight unit for base metals ('ton' or 'kg').
  final String baseUnit;

  /// Language code preference ('en', 'hi', 'ta', 'ml')
  final String language;

  /// Constructor
  const UserSettings({
    required this.themeMode,
    required this.currency,
    required this.refreshInterval,
    required this.notificationsEnabled,
    required this.preciousUnit,
    required this.baseUnit,
    required this.language,
  });

  /// Factory constructor to load default app preferences.
  factory UserSettings.defaultSettings() {
    return const UserSettings(
      themeMode: ThemeMode.system,
      currency: 'INR',
      refreshInterval: 5,
      notificationsEnabled: false,
      preciousUnit: 'g',
      baseUnit: 'ton',
      language: 'en',
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        currency,
        refreshInterval,
        notificationsEnabled,
        preciousUnit,
        baseUnit,
        language,
      ];

  /// Creates a copy of these configurations with selected parameters overridden.
  UserSettings copyWith({
    ThemeMode? themeMode,
    String? currency,
    int? refreshInterval,
    bool? notificationsEnabled,
    String? preciousUnit,
    String? baseUnit,
    String? language,
  }) {
    return UserSettings(
      themeMode: themeMode ?? this.themeMode,
      currency: currency ?? this.currency,
      refreshInterval: refreshInterval ?? this.refreshInterval,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      preciousUnit: preciousUnit ?? this.preciousUnit,
      baseUnit: baseUnit ?? this.baseUnit,
      language: language ?? this.language,
    );
  }

  /// Maps a dynamic JSON structure to a [UserSettings] instance.
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    ThemeMode parseThemeMode(String? themeStr) {
      switch (themeStr) {
        case 'light':
          return ThemeMode.light;
        case 'dark':
          return ThemeMode.dark;
        case 'system':
        default:
          return ThemeMode.system;
      }
    }

    return UserSettings(
      themeMode: parseThemeMode(json['theme_mode'] as String?),
      currency: json['currency'] as String? ?? 'INR',
      refreshInterval: json['refresh_interval'] as int? ?? 5,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? false,
      preciousUnit: json['precious_unit'] as String? ?? 'g',
      baseUnit: json['base_unit'] as String? ?? 'ton',
      language: json['language'] as String? ?? 'en',
    );
  }

  /// Exports configuration metrics to JSON Map formats.
  Map<String, dynamic> toJson() {
    String serializeThemeMode(ThemeMode mode) {
      switch (mode) {
        case ThemeMode.light:
          return 'light';
        case ThemeMode.dark:
          return 'dark';
        case ThemeMode.system:
          return 'system';
      }
    }

    return {
      'theme_mode': serializeThemeMode(themeMode),
      'currency': currency,
      'refresh_interval': refreshInterval,
      'notifications_enabled': notificationsEnabled,
      'precious_unit': preciousUnit,
      'base_unit': baseUnit,
      'language': language,
    };
  }
}
