import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../providers/providers.dart';

/// Screen offering financial calculators for SIP investment estimates and purchase savings goals.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Monthly SIP Controllers
  final TextEditingController _sipAmountController = TextEditingController(text: '5000');
  final TextEditingController _sipMonthsController = TextEditingController(text: '12');

  // Goal Calculator Controllers
  final TextEditingController _goalWeightController = TextEditingController(text: '10');
  final TextEditingController _goalMonthsController = TextEditingController(text: '12');

  // Calculated Results
  double _sipInvested = 0.0;
  double _sipGramsAccumulated = 0.0;
  double _sipFutureValue = 0.0;

  double _goalTotalCost = 0.0;
  double _goalMonthlyNeeded = 0.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _performCalculations());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _sipAmountController.dispose();
    _sipMonthsController.dispose();
    _goalWeightController.dispose();
    _goalMonthsController.dispose();
    super.dispose();
  }

  void _performCalculations() {
    final pricesAsync = ref.read(metalPricesProvider);
    pricesAsync.whenData((prices) {
      // Find Gold 24K price
      final gold = prices.firstWhere(
        (p) => p.symbol == 'XAU',
        orElse: () => prices.first,
      );

      final goldPrice = gold.price;

      // 1. Calculate Monthly Gold SIP
      final sipAmount = double.tryParse(_sipAmountController.text) ?? 0.0;
      final sipMonths = double.tryParse(_sipMonthsController.text) ?? 0.0;

      if (sipAmount > 0 && sipMonths > 0) {
        _sipInvested = sipAmount * sipMonths;
        // Total grams bought = sum of purchases. Assume purchase at current spot rate for average
        _sipGramsAccumulated = _sipInvested / goldPrice;
        // Assume realistic average 8% annual appreciation for commodities futures estimation
        const annualGrowth = 0.08;
        final monthlyGrowth = annualGrowth / 12;
        
        // Future value of compounding regular monthly payments
        double fv = 0.0;
        for (int i = 0; i < sipMonths; i++) {
          fv += sipAmount * (1 + monthlyGrowth * (sipMonths - i));
        }
        _sipFutureValue = fv;
      } else {
        _sipInvested = 0.0;
        _sipGramsAccumulated = 0.0;
        _sipFutureValue = 0.0;
      }

      // 2. Calculate Gold Goal target requirements
      final goalWeight = double.tryParse(_goalWeightController.text) ?? 0.0;
      final goalMonths = double.tryParse(_goalMonthsController.text) ?? 0.0;

      if (goalWeight > 0 && goalMonths > 0) {
        _goalTotalCost = goalWeight * goldPrice;
        _goalMonthlyNeeded = _goalTotalCost / goalMonths;
      } else {
        _goalTotalCost = 0.0;
        _goalMonthlyNeeded = 0.0;
      }

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final settings = ref.watch(settingsProvider);
    final lang = settings.language;
    final currency = settings.currency;
    final preciousUnit = settings.preciousUnit;

    final currencySymbol = currency == 'USD' ? '\$' : '$currency ';
    final formatCur = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          child: TabBar(
            controller: _tabController,
            indicatorColor: theme.colorScheme.primary,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            tabs: [
              Tab(text: AppLocalizations.translate('gold_sip', lang)),
              Tab(text: AppLocalizations.translate('savings_goal', lang)),
            ],
            onTap: (_) => _performCalculations(),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. SIP Calculator Tab View
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Input Fields Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _sipAmountController,
                          decoration: InputDecoration(
                            labelText: '${AppLocalizations.translate('monthly_sip', lang)} ($currencySymbol)',
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (_) => _performCalculations(),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _sipMonthsController,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.translate('duration_months', lang),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (_) => _performCalculations(),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Result Panel Header
                Text(
                  'Estimated Growth Projection',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                
                const SizedBox(height: 12),

                // SIP Output Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Column(
                    children: [
                      // Total Future Value
                      Text(
                        AppLocalizations.translate('est_future_value', lang).toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatCur.format(_sipFutureValue),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      // Details Grid
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.translate('total_invested', lang),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatCur.format(_sipInvested),
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                AppLocalizations.translate('est_gold_accumulated', lang),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_sipGramsAccumulated.toStringAsFixed(2)} $preciousUnit',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. Goal Savings Tab View
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Input Fields Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _goalWeightController,
                          decoration: InputDecoration(
                            labelText: '${AppLocalizations.translate('target_weight', lang)} ($preciousUnit)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => _performCalculations(),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _goalMonthsController,
                          decoration: InputDecoration(
                            labelText: AppLocalizations.translate('duration_months', lang),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (_) => _performCalculations(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Result Panel Header
                Text(
                  'Monthly Allocation Required',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                // Goal Output Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Column(
                    children: [
                      // Monthly Savings Needed
                      Text(
                        AppLocalizations.translate('required_monthly_savings', lang).toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatCur.format(_goalMonthlyNeeded),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.trendUp,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      // Details Grid
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Target Metal',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Gold (24K)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Estimated Target Price',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatCur.format(_goalTotalCost),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
