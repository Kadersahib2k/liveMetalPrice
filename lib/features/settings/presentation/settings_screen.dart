import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/providers.dart';
import '../../../core/localization/app_localizations.dart';

/// Settings screen for configuring theme preferences, polling intervals, default currency, and alerts.
class SettingsScreen extends ConsumerWidget {
  /// Constructor
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch the active settings state
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.translate('settings', settings.language)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        children: [
          // Theme Settings Card Section
          _buildSectionHeader(context, AppLocalizations.translate('appearance', settings.language)),
          Card(
            child: Column(
              children: [
                _buildListTile(
                  icon: Icons.brightness_6_rounded,
                  title: AppLocalizations.translate('theme_mode', settings.language),
                  subtitle: _getThemeLabel(settings.themeMode, settings.language),
                  trailing: DropdownButton<ThemeMode>(
                    value: settings.themeMode,
                    underline: const SizedBox(),
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(
                          settings.language == 'hi' ? 'लाइट' :
                          settings.language == 'ta' ? 'லைட்' :
                          settings.language == 'ml' ? 'ലൈറ്റ്' : 'Light',
                        ),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(
                          settings.language == 'hi' ? 'डार्क' :
                          settings.language == 'ta' ? 'டார்க்' :
                          settings.language == 'ml' ? 'ഡാർക്ക്' : 'Dark',
                        ),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(
                          settings.language == 'hi' ? 'सिस्टम' :
                          settings.language == 'ta' ? 'கணினி' :
                          settings.language == 'ml' ? 'സിസ്റ്റം' : 'System',
                        ),
                      ),
                    ],
                    onChanged: (newMode) {
                      if (newMode != null) {
                        settingsNotifier.updateThemeMode(newMode);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // App Language Picker Dropdown
                _buildListTile(
                  icon: Icons.language_rounded,
                  title: AppLocalizations.translate('app_language', settings.language),
                  subtitle: AppLocalizations.translate('language_desc', settings.language),
                  trailing: DropdownButton<String>(
                    value: settings.language,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English (EN)')),
                      DropdownMenuItem(value: 'hi', child: Text('हिंदी (HI)')),
                      DropdownMenuItem(value: 'ta', child: Text('தமிழ் (TA)')),
                      DropdownMenuItem(value: 'ml', child: Text('മലയാളം (ML)')),
                    ],
                    onChanged: (newLang) {
                      if (newLang != null) {
                        settingsNotifier.updateLanguage(newLang);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),

          // Market Configuration Section
          _buildSectionHeader(context, AppLocalizations.translate('market_prices', settings.language)),
          Card(
            child: Column(
              children: [
                // Currency dropdown
                _buildListTile(
                  icon: Icons.monetization_on_rounded,
                  title: AppLocalizations.translate('default_currency', settings.language),
                  subtitle: AppLocalizations.translate('currency_desc', settings.language),
                  trailing: DropdownButton<String>(
                    value: settings.currency,
                    underline: const SizedBox(),
                    items: AppConstants.supportedCurrencies
                      .map((cur) => DropdownMenuItem(value: cur, child: Text(cur)))
                      .toList(),
                    onChanged: (newCur) {
                      if (newCur != null) {
                        settingsNotifier.updateCurrency(newCur);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // Precious metals unit dropdown
                _buildListTile(
                  icon: Icons.fitness_center_rounded,
                  title: AppLocalizations.translate('precious_unit', settings.language),
                  subtitle: AppLocalizations.translate('precious_desc', settings.language),
                  trailing: DropdownButton<String>(
                    value: settings.preciousUnit,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'oz', child: Text('Ounce (oz)')),
                      DropdownMenuItem(value: 'g', child: Text('Gram (g)')),
                      DropdownMenuItem(value: '10g', child: Text('10 Grams (10g)')),
                    ],
                    onChanged: (newUnit) {
                      if (newUnit != null) {
                        settingsNotifier.updatePreciousUnit(newUnit);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // Base metals unit dropdown
                _buildListTile(
                  icon: Icons.scale_rounded,
                  title: AppLocalizations.translate('base_unit', settings.language),
                  subtitle: AppLocalizations.translate('base_desc', settings.language),
                  trailing: DropdownButton<String>(
                    value: settings.baseUnit,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'ton', child: Text('Ton (ton)')),
                      DropdownMenuItem(value: 'kg', child: Text('Kilogram (kg)')),
                    ],
                    onChanged: (newUnit) {
                      if (newUnit != null) {
                        settingsNotifier.updateBaseUnit(newUnit);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, indent: 56),
                // Refresh interval dropdown
                _buildListTile(
                  icon: Icons.timer_rounded,
                  title: AppLocalizations.translate('refresh_prices', settings.language),
                  subtitle: AppLocalizations.translate('refresh_prices', settings.language),
                  trailing: DropdownButton<int>(
                    value: settings.refreshInterval,
                    underline: const SizedBox(),
                    items: AppConstants.refreshIntervals
                      .map((sec) => DropdownMenuItem(value: sec, child: Text('${sec}s')))
                      .toList(),
                    onChanged: (newSec) {
                      if (newSec != null) {
                        settingsNotifier.updateRefreshInterval(newSec);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Informational Section
          _buildSectionHeader(context, AppLocalizations.translate('about_app', settings.language)),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppLocalizations.translate('app_title', settings.language)} v1.0.0',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.translate('about_desc', settings.language),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      height: 1.4,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.trendNeutral),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.translate('mock_chart_desc', settings.language),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              letterSpacing: 1.2,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: trailing,
    );
  }

  String _getThemeLabel(ThemeMode mode, String language) {
    switch (mode) {
      case ThemeMode.light:
        return language == 'hi'
            ? 'लाइट मोड सक्रिय है'
            : language == 'ta'
                ? 'லைட் பயன்முறை செயலில் உள்ளது'
                : language == 'ml'
                    ? 'ലൈറ്റ് മോഡ് സജീവം'
                    : 'Light Mode active';
      case ThemeMode.dark:
        return language == 'hi'
            ? 'डार्क मोड सक्रिय है'
            : language == 'ta'
                ? 'டார்க் பயன்முறை செயலில் உள்ளது'
                : language == 'ml'
                    ? 'ഡാർക്ക് മോഡ് സജീവം'
                    : 'Dark Mode active';
      case ThemeMode.system:
        return language == 'hi'
            ? 'सिस्टम सेटिंग्स का पालन करता है'
            : language == 'ta'
                ? 'கணினி அமைப்புகளைப் பின்பற்றுகிறது'
                : language == 'ml'
                    ? 'സിസ്റ്റം ക്രമീകരണം പിന്തുടരുന്നു'
                    : 'Follows system options';
    }
  }
}
