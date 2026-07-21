import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/price_alert.dart';
import '../../../providers/providers.dart';

/// Screen managing price alerts and user target alerts.
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  String _selectedSymbol = 'XAU';
  final TextEditingController _targetPriceController = TextEditingController();
  bool _isAbove = true;

  @override
  void dispose() {
    _targetPriceController.dispose();
    super.dispose();
  }

  void _showAddAlertDialog(BuildContext context, String lang, String preciousUnit, String baseUnit, String curSymbol) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final config = AppConstants.supportedMetals.firstWhere((m) => m.symbol == _selectedSymbol);
            final unitLabel = config.category == 'Precious' ? preciousUnit : baseUnit;

            return AlertDialog(
              title: Text(AppLocalizations.translate('set_alert', lang)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Asset symbol selector
                    DropdownButtonFormField<String>(
                      value: _selectedSymbol,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.translate('commodities', lang),
                      ),
                      items: AppConstants.supportedMetals.map((metal) {
                        return DropdownMenuItem<String>(
                          value: metal.symbol,
                          child: Text(metal.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            _selectedSymbol = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    // Direction Switch (Above / Below)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isAbove
                              ? AppLocalizations.translate('is_above', lang)
                              : AppLocalizations.translate('is_below', lang),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Switch(
                          value: _isAbove,
                          onChanged: (val) {
                            setDialogState(() {
                              _isAbove = val;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Target Price
                    TextField(
                      controller: _targetPriceController,
                      decoration: InputDecoration(
                        labelText: '${AppLocalizations.translate('target_price', lang)} ($curSymbol per $unitLabel)',
                        hintText: 'e.g. 6400.0',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.translate('cancel', lang)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final price = double.tryParse(_targetPriceController.text) ?? 0.0;

                    if (price > 0) {
                      final newAlert = PriceAlert(
                        id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
                        symbol: _selectedSymbol,
                        targetPrice: price,
                        isAbove: _isAbove,
                        isActive: true,
                      );

                      ref.read(alertsProvider.notifier).addAlert(newAlert);
                      _targetPriceController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: Text(AppLocalizations.translate('add', lang)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final settings = ref.watch(settingsProvider);
    final lang = settings.language;
    final currency = settings.currency;
    final preciousUnit = settings.preciousUnit;
    final baseUnit = settings.baseUnit;

    final alerts = ref.watch(alertsProvider);

    final currencySymbol = currency == 'USD' ? '\$' : '$currency ';
    final formatCur = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 2);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alert Settings Card Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.notifications_active_rounded, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.translate('active_alerts', lang),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${alerts.where((a) => a.isActive).length} active triggers configured.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.translate('active_alerts', lang),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddAlertDialog(context, lang, preciousUnit, baseUnit, currencySymbol),
                  icon: const Icon(Icons.add_alert_rounded, size: 18),
                  label: Text(AppLocalizations.translate('set_alert', lang)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Alerts List
            Expanded(
              child: alerts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 64,
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.translate('no_favorites', lang), // reusable empty label
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap Set Alert to configure your first price target trigger.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: alerts.length,
                      itemBuilder: (context, index) {
                        final alert = alerts[index];
                        final metalConfig = AppConstants.supportedMetals.firstWhere(
                          (m) => m.symbol.toUpperCase() == alert.symbol.toUpperCase(),
                          orElse: () => AppConstants.supportedMetals.first,
                        );

                        final itemColor = AppColors.getMetalColor(alert.symbol);
                        final unitLabel = metalConfig.category == 'Precious' ? preciousUnit : baseUnit;

                        return Dismissible(
                          key: Key(alert.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: AppColors.trendDown,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.delete_rounded, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            ref.read(alertsProvider.notifier).removeAlert(alert.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Alert deleted')),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  // Metal badge
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: itemColor.withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        alert.symbol,
                                        style: TextStyle(
                                          color: itemColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  // Trigger description
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          metalConfig.name,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              alert.isAbove
                                                  ? Icons.keyboard_double_arrow_up_rounded
                                                  : Icons.keyboard_double_arrow_down_rounded,
                                              color: alert.isAbove ? AppColors.trendUp : AppColors.trendDown,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${alert.isAbove ? '>= ' : '<= '}${formatCur.format(alert.targetPrice)} / $unitLabel',
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Active Toggle Switch
                                  Switch(
                                    value: alert.isActive,
                                    activeColor: theme.colorScheme.primary,
                                    onChanged: (val) {
                                      ref.read(alertsProvider.notifier).toggleAlertActive(alert.id, val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
