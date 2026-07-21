import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/local_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/connectivity_gate.dart';
import 'providers/providers.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  // Ensure Flutter engine bindings are initialized prior to async calls
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait layout for consistent UI styling
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Load environment configurations (.env)
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    // If the file is missing or fails, log it. The app will fallback to Simulation mode.
    debugPrint(
      'Dotenv initialization warning: $e. Fallback simulated mode will be active.',
    );
  }

  // Load Shared Preferences instance for local storage setup
  final sharedPrefs = await SharedPreferences.getInstance();

  // Instantiate local storage service
  final localStorageService = LocalStorageService(sharedPrefs);

  runApp(
    ProviderScope(
      overrides: [
        // Inject the pre-loaded SharedPreferences instance into Riverpod container
        sharedPreferencesProvider.overrideWithValue(sharedPrefs),
        localStorageServiceProvider.overrideWithValue(localStorageService),
      ],
      child: const MetalWatchApp(),
    ),
  );
}

/// The root Widget of the MetalWatch application.
class MetalWatchApp extends ConsumerWidget {
  /// Constructor
  const MetalWatchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch settings state to trigger reactive theme modifications dynamically
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'MetalWatch Pro',
      debugShowCheckedModeBanner: false,

      // Theme configurations
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,

      // Routing configuration
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppPages.onGenerateRoute,

      // Global network connectivity gatekeeper
      builder: (context, child) {
        return ConnectivityGate(
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}
