import 'package:flutter/material.dart';

/// AppColors defines the complete color system for the application.
/// It uses a cohesive, modern palette inspired by premium trading platforms
/// such as TradingView and CoinMarketCap.
class AppColors {
  AppColors._();

  // Common Colors
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color platinum = Color(0xFFE5E4E2);
  static const Color palladium = Color(0xFFCED4DA);
  static const Color copper = Color(0xFFB87333);
  static const Color aluminum = Color(0xFFD3D3D3);
  static const Color zinc = Color(0xFF7A8B99);
  static const Color nickel = Color(0xFFA1A1A1);

  // Trend Indicators
  static const Color trendUp = Color(0xFF00C853);      // Emerald Green
  static const Color trendDown = Color(0xFFFF1744);    // Crimson Red
  static const Color trendNeutral = Color(0xFF90A4AE); // Muted Slate

  // Dark Theme Palette
  static const Color darkBackground = Color(0xFF0A0F1D); // Dark obsidian blue
  static const Color darkSurface = Color(0xFF141B2D);    // Secondary dark slate
  static const Color darkCard = Color(0xFF1D263B);       // Card surfaces
  static const Color darkPrimary = Color(0xFF3F8CFF);    // Deep electric blue
  static const Color darkSecondary = Color(0xFF00F2FE);  // Electric cyan
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF8A99AD);
  static const Color darkBorder = Color(0xFF263352);

  // Light Theme Palette
  static const Color lightBackground = Color(0xFFF7F9FC); // Clean grayish white
  static const Color lightSurface = Color(0xFFFFFFFF);    // Pure white
  static const Color lightCard = Color(0xFFFFFFFF);       // Card surfaces
  static const Color lightPrimary = Color(0xFF1A56DB);    // Royal blue
  static const Color lightSecondary = Color(0xFF06B6D4);  // Ocean cyan
  static const Color lightTextPrimary = Color(0xFF0F172A); // Midnight blue/black
  static const Color lightTextSecondary = Color(0xFF64748B); // Slate gray
  static const Color lightBorder = Color(0xFFE2E8F0);     // Light gray border

  /// Returns the corresponding color for a metal symbol.
  static Color getMetalColor(String symbol) {
    switch (symbol.toUpperCase()) {
      case 'XAU': return gold;
      case 'XAG': return silver;
      case 'XPT': return platinum;
      case 'XPD': return palladium;
      case 'XCU': return copper;
      case 'XAL': return aluminum;
      case 'XZN': return zinc;
      case 'XNI': return nickel;
      default: return lightPrimary;
    }
  }
}
