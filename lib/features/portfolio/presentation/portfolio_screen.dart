import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/constants/app_constants.dart';
import '../../../models/portfolio_item.dart';
import '../../../providers/providers.dart';
import '../../../core/widgets/fade_slide_in.dart';

/// Screen managing user metal holdings and displaying overall portfolio metrics and yields.
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  // Controller inputs for transaction form
  String _selectedSymbol = 'XAU';
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showAddTransactionDialog(BuildContext context, String lang, String preciousUnit, String baseUnit, String curSymbol) {
    // Determine target unit based on selected asset category
    final config = AppConstants.supportedMetals.firstWhere((m) => m.symbol == _selectedSymbol);
    final unitLabel = config.category == 'Precious' ? preciousUnit : baseUnit;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(AppLocalizations.translate('add_transaction', lang)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Asset Dropdown Selector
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
                    const SizedBox(height: 12),
                    // Weight Input Field
                    TextField(
                      controller: _weightController,
                      decoration: InputDecoration(
                        labelText: '${AppLocalizations.translate('weight', lang)} ($unitLabel)',
                        hintText: 'e.g. 10.0',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 12),
                    // Price Paid Input Field
                    TextField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: '${AppLocalizations.translate('purchase_price', lang)} ($curSymbol)',
                        hintText: 'e.g. 6200.0',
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
                    final weight = double.tryParse(_weightController.text) ?? 0.0;
                    final price = double.tryParse(_priceController.text) ?? 0.0;

                    if (weight > 0 && price > 0) {
                      final newItem = PortfolioItem(
                        id: 'port_${DateTime.now().millisecondsSinceEpoch}',
                        symbol: _selectedSymbol,
                        weight: weight,
                        purchasePrice: price,
                        purchaseDate: DateTime.now(),
                        unit: unitLabel,
                      );

                      ref.read(portfolioProvider.notifier).addHolding(newItem);
                      _weightController.clear();
                      _priceController.clear();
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

    final portfolio = ref.watch(portfolioProvider);
    final pricesAsync = ref.watch(metalPricesProvider);

    final currencySymbol = currency == 'USD' ? '\$' : '$currency ';

    return Scaffold(
      body: pricesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading prices: $err')),
        data: (prices) {
          // Calculations
          double totalInvested = 0.0;
          double totalCurrentValue = 0.0;

          for (final item in portfolio) {
            totalInvested += item.weight * item.purchasePrice;
            
            // Find live display price for the symbol
            final live = prices.firstWhere(
              (p) => p.symbol.toUpperCase() == item.symbol.toUpperCase(),
              orElse: () => prices.first,
            );

            if (live.symbol.toUpperCase() == item.symbol.toUpperCase()) {
              totalCurrentValue += item.weight * live.price;
            }
          }

          final totalProfit = totalCurrentValue - totalInvested;
          final pctReturn = totalInvested > 0 ? (totalProfit / totalInvested) * 100 : 0.0;
          final isProfit = totalProfit >= 0;

          final formatCur = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 2);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Portfolio Header Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isProfit
                          ? [theme.colorScheme.primary, theme.colorScheme.secondary]
                          : [AppColors.trendDown, AppColors.trendDown.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: (isProfit ? theme.colorScheme.primary : AppColors.trendDown).withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.translate('total_value', lang).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatCur.format(totalCurrentValue),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.translate('total_invested', lang),
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatCur.format(totalInvested),
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isProfit ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${isProfit ? '+' : ''}${pctReturn.toStringAsFixed(2)}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Transactions Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.translate('portfolio', lang),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddTransactionDialog(context, lang, preciousUnit, baseUnit, currencySymbol),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(AppLocalizations.translate('add', lang)),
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

                // Transactions List
                Expanded(
                  child: portfolio.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.wallet_rounded,
                                size: 64,
                                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                AppLocalizations.translate('no_holdings', lang),
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppLocalizations.translate('no_holdings_desc', lang),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: portfolio.length,
                          itemBuilder: (context, index) {
                            final item = portfolio[index];
                            final livePrice = prices.firstWhere(
                              (p) => p.symbol.toUpperCase() == item.symbol.toUpperCase(),
                              orElse: () => prices.first,
                            );

                            final currentValue = item.weight * livePrice.price;
                            final costBasis = item.weight * item.purchasePrice;
                            final profit = currentValue - costBasis;
                            final pctGain = costBasis > 0 ? (profit / costBasis) * 100 : 0.0;
                            final itemColor = AppColors.getMetalColor(item.symbol);

                            return FadeSlideIn(
                              delay: Duration(milliseconds: index * 55),
                              child: Dismissible(
                                key: Key(item.id),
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
                                  ref.read(portfolioProvider.notifier).removeHolding(item.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Transaction deleted'),
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        onPressed: () => ref.read(portfolioProvider.notifier).addHolding(item),
                                      ),
                                    ),
                                  );
                                },
                                child: Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Row(
                                      children: [
                                        // Metal icon indicator
                                        Container(
                                          width: 50,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: itemColor.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                                child: Text(
                                                  item.symbol,
                                                  style: TextStyle(
                                                    color: itemColor,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        // Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${item.weight} ${item.unit}',
                                                style: theme.textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Avg: ${formatCur.format(item.purchasePrice)}',
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Returns
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              formatCur.format(currentValue),
                                              style: theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Icon(
                                                  profit >= 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
                                                  color: profit >= 0 ? AppColors.trendUp : AppColors.trendDown,
                                                  size: 20,
                                                ),
                                                Text(
                                                  '${profit >= 0 ? '+' : ''}${pctGain.toStringAsFixed(1)}%',
                                                  style: TextStyle(
                                                    color: profit >= 0 ? AppColors.trendUp : AppColors.trendDown,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
