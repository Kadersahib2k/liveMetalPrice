import 'package:flutter/material.dart';

import '../features/home/presentation/home_screen.dart';
import '../features/metal_details/presentation/metal_details_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../models/metal_price.dart';
import 'app_routes.dart';

/// AppPages handles route parsing, parameter loading, and transitions.
class AppPages {
  AppPages._();

  /// Default route mapping generator.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      case AppRoutes.details:
        final args = settings.arguments;
        
        // Ensure robust type checking or fallbacks
        if (args is MetalPrice) {
          return MaterialPageRoute(
            builder: (_) => MetalDetailsScreen(metalPrice: args),
            settings: settings,
          );
        }
        
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(
              child: Text('Invalid arguments passed to Metal Details Screen.'),
            ),
          ),
        );

      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
          settings: settings,
        );

      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: Center(
              child: Text('No route defined for path: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
