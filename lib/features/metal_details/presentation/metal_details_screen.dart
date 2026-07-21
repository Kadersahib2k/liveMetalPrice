import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:equatable/equatable.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_error_widget.dart';
import '../../../models/historical_price.dart';
import '../../../models/metal_price.dart';
import '../../../providers/providers.dart';
import '../../../providers/connectivity_provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/constants/app_constants.dart';

/// Parameter input class for historical queries.
class HistoricalQuery extends Equatable {
  final String symbol;
  final String currency;
  final int days;

  const HistoricalQuery({
    required this.symbol,
    required this.currency,
    required this.days,
  });

  @override
  List<Object?> get props => [symbol, currency, days];
}

/// Family FutureProvider to load historical charts.
final historicalPricesProvider = FutureProvider.family<List<HistoricalPrice>, HistoricalQuery>((ref, query) async {
  final repo = ref.watch(metalRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final cacheKey = 'cached_history_${query.symbol}_${query.currency}_${query.days}';

  try {
    final isOnline = ref.read(connectivityProvider);
    if (!isOnline) {
      throw Exception('Device is offline');
    }
    
    final prices = await repo.getHistoricalPrices(query.symbol, query.currency, daysLimit: query.days);
    
    // Save to cache
    final pricesJson = jsonEncode(prices.map((p) => p.toJson()).toList());
    await prefs.setString(cacheKey, pricesJson);
    
    return prices;
  } catch (e) {
    // Attempt to load from cache on failure/offline
    final cachedJson = prefs.getString(cacheKey);
    if (cachedJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(cachedJson);
        return decoded.map((json) => HistoricalPrice.fromJson(json)).toList();
      } catch (_) {}
    }
    rethrow;
  }
});

/// Candle data representation for candlestick rendering.
class CandleData {
  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;

  CandleData({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });
}

/// A custom painter that draws candlesticks onto a canvas.
class CandlestickPainter extends CustomPainter {
  final List<CandleData> candles;
  final bool isDark;
  final double minPrice;
  final double maxPrice;

  CandlestickPainter({
    required this.candles,
    required this.isDark,
    required this.minPrice,
    required this.maxPrice,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    final priceRange = maxPrice - minPrice;
    final scaleY = priceRange > 0 ? (size.height / priceRange) : 1.0;

    // Draw horizontal grid lines
    final gridPaint = Paint()
      ..color = isDark ? Colors.white10 : Colors.black12
      ..strokeWidth = 1.0;
    
    canvas.drawLine(Offset(0, 0), Offset(size.width, 0), gridPaint);
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), gridPaint);
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), gridPaint);

    final candleWidth = size.width / candles.length;
    final wickPaint = Paint()
      ..color = isDark ? Colors.white54 : Colors.black38
      ..strokeWidth = 1.2;

    for (int i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final isGreen = candle.close >= candle.open;
      final bodyPaint = Paint()
        ..color = isGreen ? AppColors.trendUp : AppColors.trendDown
        ..style = PaintingStyle.fill;

      // X positions
      final centerX = (i * candleWidth) + (candleWidth / 2);
      final leftX = (i * candleWidth) + (candleWidth * 0.15);
      final rightX = (i * candleWidth) + (candleWidth * 0.85);

      // Y positions
      final yHigh = (maxPrice - candle.high) * scaleY;
      final yLow = (maxPrice - candle.low) * scaleY;
      final yOpen = (maxPrice - candle.open) * scaleY;
      final yClose = (maxPrice - candle.close) * scaleY;

      // Draw wick
      canvas.drawLine(Offset(centerX, yHigh), Offset(centerX, yLow), wickPaint);

      // Draw body
      final rect = Rect.fromLTRB(leftX, min(yOpen, yClose), rightX, max(yOpen, yClose));
      canvas.drawRect(rect, bodyPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Interactive Candlestick widget converting historical points into a candle layout.
class CandlestickChart extends StatelessWidget {
  final List<HistoricalPrice> history;
  final bool isDark;
  final String currency;
  final double? zoomMinX;
  final double? zoomMaxX;

  const CandlestickChart({
    super.key,
    required this.history,
    required this.isDark,
    required this.currency,
    this.zoomMinX,
    this.zoomMaxX,
  });

  @override
  Widget build(BuildContext context) {
    final startIndex = (zoomMinX ?? 0.0).round().clamp(0, history.length - 1);
    final endIndex = (zoomMaxX ?? (history.length - 1).toDouble()).round().clamp(0, history.length - 1);
    final visibleHistory = history.sublist(startIndex, max(startIndex + 1, endIndex + 1));

    final List<CandleData> candles = [];
    final random = Random(42);
    for (int i = 0; i < visibleHistory.length; i++) {
      final close = visibleHistory[i].price;
      final open = i > 0 ? visibleHistory[i - 1].price : close * 0.995;
      final bodyHeight = (close - open).abs();
      final variation = bodyHeight > 0 ? bodyHeight : close * 0.002;
      
      final high = max(open, close) + (random.nextDouble() * variation * 1.5);
      final low = min(open, close) - (random.nextDouble() * variation * 1.5);
      
      candles.add(CandleData(
        date: visibleHistory[i].date,
        open: open,
        high: high,
        low: low,
        close: close,
      ));
    }

    final prices = candles.map((e) => [e.high, e.low]).expand((x) => x).toList();
    final minPrice = prices.reduce(min);
    final maxPrice = prices.reduce(max);
    final priceRange = maxPrice - minPrice;
    final padding = priceRange * 0.1;

    final curSymbol = currency == 'USD' ? '\$' : '$currency ';
    final formatCur = NumberFormat.currency(symbol: curSymbol, decimalDigits: 0);

    return Row(
      children: [
        // Left Y Axis labels
        SizedBox(
          width: 65,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatCur.format(maxPrice + padding),
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
              Text(
                formatCur.format(minPrice + priceRange * 0.5),
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
              Text(
                formatCur.format(minPrice - padding),
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Custom Paint Canvas
        Expanded(
          child: CustomPaint(
            painter: CandlestickPainter(
              candles: candles,
              isDark: isDark,
              minPrice: minPrice - padding,
              maxPrice: maxPrice + padding,
            ),
          ),
        ),
      ],
    );
  }
}

/// A high-fidelity screen displaying granular market stats, trend sparklines, and interactive unit calculators.
class MetalDetailsScreen extends ConsumerStatefulWidget {
  /// Base metal price metrics.
  final MetalPrice metalPrice;

  /// Constructor
  const MetalDetailsScreen({
    super.key,
    required this.metalPrice,
  });

  @override
  ConsumerState<MetalDetailsScreen> createState() => _MetalDetailsScreenState();
}

class _MetalDetailsScreenState extends ConsumerState<MetalDetailsScreen> {
  int _selectedDays = 30;
  bool _isCandlestick = false;
  String? _comparisonSymbol;

  // Zooming & Gesture state variables
  double? _zoomMinX;
  double? _zoomMaxX;
  double _baseMinX = 0.0;
  double _baseMaxX = 0.0;
  double _lastFocalX = 0.0;

  // Currency Converter Controllers
  final TextEditingController _unitController = TextEditingController(text: '1');
  double _calculatedPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _calculatedPrice = widget.metalPrice.price;
    _unitController.addListener(_onUnitChanged);
  }

  @override
  void dispose() {
    _unitController.removeListener(_onUnitChanged);
    _unitController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MetalDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.metalPrice.price != widget.metalPrice.price ||
        oldWidget.metalPrice.unit != widget.metalPrice.unit) {
      _onUnitChanged();
    }
  }

  void _onUnitChanged() {
    final input = double.tryParse(_unitController.text) ?? 0.0;
    setState(() {
      _calculatedPrice = input * widget.metalPrice.price;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isUp = widget.metalPrice.change >= 0;

    final settings = ref.watch(settingsProvider);
    final lang = settings.language;

    final formatCurrency = NumberFormat.currency(
      symbol: widget.metalPrice.currency == 'USD' ? '\$' : '${widget.metalPrice.currency} ',
      decimalDigits: widget.metalPrice.price > 100 ? 2 : 4,
    );

    // Watch favorite status
    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.contains(widget.metalPrice.symbol.toUpperCase());

    final metalPrimaryColor = AppColors.getMetalColor(widget.metalPrice.symbol);

    // Watch historical provider
    final query = HistoricalQuery(
      symbol: widget.metalPrice.symbol,
      currency: widget.metalPrice.currency,
      days: _selectedDays,
    );
    final historyAsync = ref.watch(historicalPricesProvider(query));

    // Watch comparison history if active
    final comparisonQuery = _comparisonSymbol != null
        ? HistoricalQuery(
            symbol: _comparisonSymbol!,
            currency: widget.metalPrice.currency,
            days: _selectedDays,
          )
        : null;
    
    final comparisonAsync = comparisonQuery != null
        ? ref.watch(historicalPricesProvider(comparisonQuery))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.metalPrice.name} Market'),
        actions: [
          // Favorite Toggle
          IconButton(
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggleFavorite(widget.metalPrice.symbol);
            },
            icon: Icon(
              isFav ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isFav ? AppColors.gold : null,
              size: 26,
            ),
            tooltip: 'Add to Favorites',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Granular Live Price Headers
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatCurrency.format(widget.metalPrice.price),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                            color: isUp ? AppColors.trendUp : AppColors.trendDown,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${isUp ? '+' : ''}${widget.metalPrice.changePercent.toStringAsFixed(2)}%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: isUp ? AppColors.trendUp : AppColors.trendDown,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(${isUp ? '+' : ''}${formatCurrency.format(widget.metalPrice.change)})',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                      historyAsync.when(
                        data: (history) {
                          if (history.isEmpty) return const SizedBox.shrink();
                          final firstPrice = history.first.price;
                          final lastPrice = history.last.price;
                          final change = lastPrice - firstPrice;
                          final changePercent = firstPrice > 0 ? (change / firstPrice) * 100 : 0.0;
                          final isTfUp = change >= 0;
                          final tfName = _selectedDays == 1
                              ? 'today'
                              : _selectedDays == 7
                                  ? 'this week'
                                  : _selectedDays == 30
                                      ? 'this month'
                                      : 'this year';
                          final tfColor = isTfUp ? AppColors.trendUp : AppColors.trendDown;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Row(
                              children: [
                                Text(
                                  '${widget.metalPrice.name} is ',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${isTfUp ? 'up' : 'down'} ${changePercent.abs().toStringAsFixed(2)}%',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: tfColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  ' (${isTfUp ? '+' : ''}${formatCurrency.format(change)}) $tfName',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      ],
                    ),
                    // Metal Circle Badge
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: metalPrimaryColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                        border: Border.all(color: metalPrimaryColor, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          widget.metalPrice.symbol,
                          style: TextStyle(
                            color: metalPrimaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Timeframe + Chart Type + Asset Comparison Toolbar Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Timeframe Window Selectors
                    Row(
                      children: [1, 7, 30, 365].map((days) {
                        final isSelected = _selectedDays == days;
                        final labelText = days == 365
                            ? '1Y'
                            : days == 1
                                ? '1D'
                                : '${days}D';
                        return Padding(
                          padding: const EdgeInsets.only(right: 6.0),
                          child: ChoiceChip(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                            label: Text(
                              labelText,
                              overflow: TextOverflow.visible,
                              softWrap: false,
                            ),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                _selectedDays = days;
                                _zoomMinX = null;
                                _zoomMaxX = null;
                              });
                            },
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        );
                      }).toList(),
                    ),
                    // Segmented control toolbar for chart style & overlays
                    Row(
                      children: [
                        // Line vs Candlestick Toggle
                        IconButton(
                          icon: Icon(
                            _isCandlestick ? Icons.candlestick_chart_rounded : Icons.show_chart_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          tooltip: AppLocalizations.translate('chart_type', lang),
                          onPressed: () {
                            setState(() {
                              _isCandlestick = !_isCandlestick;
                              if (_isCandlestick) {
                                // Candlestick overlay compares not supported
                                _comparisonSymbol = null;
                              }
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        // Comparison Dropdown Menu
                        if (!_isCandlestick)
                          DropdownButton<String>(
                            value: _comparisonSymbol,
                            hint: Text(AppLocalizations.translate('compare_assets', lang), style: const TextStyle(fontSize: 11)),
                            style: theme.textTheme.bodySmall,
                            underline: const SizedBox.shrink(),
                            icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                            items: [
                              DropdownMenuItem<String>(
                                value: null,
                                child: Text('None', style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                              ),
                              ...AppConstants.supportedMetals
                                  .where((m) => m.symbol.toUpperCase() != widget.metalPrice.symbol.toUpperCase())
                                  .map((m) {
                                return DropdownMenuItem<String>(
                                  value: m.symbol,
                                  child: Text(m.symbol),
                                );
                              }),
                            ],
                            onChanged: (val) {
                              setState(() {
                                _comparisonSymbol = val;
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // FL Chart Card Render
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AspectRatio(
                  aspectRatio: 1.7,
                  child: Card(
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 20.0, left: 8.0, top: 24.0, bottom: 12.0),
                          child: historyAsync.when(
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (e, _) => CustomErrorWidget(
                              title: 'Chart Unavailable',
                              message: e.toString(),
                              error: e,
                            ),
                            data: (history) {
                              if (history.isEmpty) {
                                return const Center(child: Text('No historical data.'));
                              }
                              
                              final minX = _zoomMinX ?? 0.0;
                              final maxX = _zoomMaxX ?? (history.length - 1).toDouble();
                              final visibleRange = maxX - minX;

                              // Define the chart view depending on configuration
                              Widget chartView;
                              
                              if (_isCandlestick) {
                                chartView = CandlestickChart(
                                  history: history,
                                  isDark: isDark,
                                  currency: widget.metalPrice.currency,
                                  zoomMinX: _zoomMinX,
                                  zoomMaxX: _zoomMaxX,
                                );
                              } else if (_comparisonSymbol != null && comparisonAsync != null) {
                                chartView = comparisonAsync.when(
                                  loading: () => const Center(child: CircularProgressIndicator()),
                                  error: (compErr, _) => Center(child: Text('Overlay comparison error: $compErr')),
                                  data: (comparisonHistory) {
                                    if (comparisonHistory.isEmpty) {
                                      return const Center(child: Text('Comparison data empty.'));
                                    }

                                    final startMain = history.first.price;
                                    final mainSpots = history.asMap().entries.map((entry) {
                                      final pct = startMain > 0
                                          ? (((entry.value.price - startMain) / startMain) * 100)
                                          : 0.0;
                                      return FlSpot(entry.key.toDouble(), pct);
                                    }).toList();

                                    final startComp = comparisonHistory.first.price;
                                    final compSpots = comparisonHistory.asMap().entries.map((entry) {
                                      final pct = startComp > 0
                                          ? (((entry.value.price - startComp) / startComp) * 100)
                                          : 0.0;
                                      return FlSpot(entry.key.toDouble(), pct);
                                    }).toList();

                                    final allPcts = [...mainSpots.map((e) => e.y), ...compSpots.map((e) => e.y)];
                                    final minPct = allPcts.reduce(min);
                                    final maxPct = allPcts.reduce(max);
                                    final range = maxPct - minPct;
                                    final padding = (range > 0 ? range : 10.0) * 0.15;
                                    final compColor = isDark ? Colors.cyanAccent : Colors.teal;

                                    return LineChart(
                                      LineChartData(
                                        lineTouchData: LineTouchData(
                                          touchTooltipData: LineTouchTooltipData(
                                            fitInsideHorizontally: true,
                                            fitInsideVertically: true,
                                            getTooltipColor: (touchedSpot) => isDark
                                                ? AppColors.darkCard.withValues(alpha: 0.95)
                                                : Colors.white.withValues(alpha: 0.95),
                                            getTooltipItems: (touchedSpots) {
                                              return touchedSpots.map((spot) {
                                                final idx = spot.x.toInt();
                                                if (idx >= 0 && idx < history.length) {
                                                  final item = history[idx];
                                                  final formattedDate = _selectedDays == 1
                                                      ? DateFormat('HH:mm').format(item.date)
                                                      : DateFormat('MMM dd, yyyy').format(item.date);

                                                  if (spot.barIndex == 0) {
                                                    return LineTooltipItem(
                                                      '$formattedDate\n${widget.metalPrice.symbol}: ${formatCurrency.format(item.price)}',
                                                      TextStyle(
                                                        color: metalPrimaryColor,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 11,
                                                      ),
                                                    );
                                                  } else {
                                                    if (idx < comparisonHistory.length) {
                                                      final compItem = comparisonHistory[idx];
                                                      final compCurrency = widget.metalPrice.currency;
                                                      final formatCompCur = NumberFormat.currency(
                                                        symbol: compCurrency == 'USD' ? '\$' : '$compCurrency ',
                                                        decimalDigits: compItem.price > 100 ? 2 : 4,
                                                      );
                                                      return LineTooltipItem(
                                                        '$_comparisonSymbol: ${formatCompCur.format(compItem.price)} (${spot.y >= 0 ? '+' : ''}${spot.y.toStringAsFixed(2)}%)',
                                                        TextStyle(
                                                          color: compColor,
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 11,
                                                        ),
                                                      );
                                                    }
                                                  }
                                                }
                                                return null;
                                              }).toList();
                                            },
                                          ),
                                        ),
                                        gridData: FlGridData(
                                          show: true,
                                          drawVerticalLine: false,
                                          horizontalInterval: (range > 0 ? range : 10.0) / 3,
                                          getDrawingHorizontalLine: (value) => FlLine(
                                            color: isDark ? AppColors.darkBorder.withValues(alpha: 0.3) : AppColors.lightBorder,
                                            strokeWidth: 1,
                                          ),
                                        ),
                                        titlesData: FlTitlesData(
                                          show: true,
                                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 22,
                                              interval: (visibleRange / 3).clamp(1.0, 100.0),
                                              getTitlesWidget: (value, meta) {
                                                final idx = value.toInt();
                                                if (idx >= 0 && idx < history.length) {
                                                  final date = history[idx].date;
                                                  return SideTitleWidget(
                                                    axisSide: meta.axisSide,
                                                    child: Text(
                                                      _selectedDays == 1
                                                          ? DateFormat('HH:mm').format(date)
                                                          : DateFormat('MM/dd').format(date),
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                                      ),
                                                      maxLines: 1,
                                                      softWrap: false,
                                                    ),
                                                  );
                                                }
                                                return const SizedBox.shrink();
                                              },
                                            ),
                                          ),
                                          leftTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              reservedSize: 45,
                                              getTitlesWidget: (value, meta) {
                                                return SideTitleWidget(
                                                  axisSide: meta.axisSide,
                                                  child: Text(
                                                    '${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)}%',
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                                    ),
                                                    maxLines: 1,
                                                    softWrap: false,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        extraLinesData: ExtraLinesData(
                                          horizontalLines: [
                                            HorizontalLine(
                                              y: 0.0,
                                              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                                              strokeWidth: 1.5,
                                              dashArray: [5, 5],
                                              label: HorizontalLineLabel(
                                                show: true,
                                                alignment: Alignment.topRight,
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                                                ),
                                                labelResolver: (line) => 'Start (0%)',
                                              ),
                                            ),
                                          ],
                                        ),
                                        borderData: FlBorderData(show: false),
                                        minX: minX,
                                        maxX: maxX,
                                        minY: minPct - padding,
                                        maxY: maxPct + padding,
                                        lineBarsData: [
                                          LineChartBarData(
                                            spots: mainSpots,
                                            isCurved: true,
                                            color: metalPrimaryColor,
                                            barWidth: 3,
                                            isStrokeCapRound: true,
                                            dotData: const FlDotData(show: false),
                                          ),
                                          LineChartBarData(
                                            spots: compSpots,
                                            isCurved: true,
                                            color: compColor,
                                            barWidth: 2,
                                            isStrokeCapRound: true,
                                            dotData: const FlDotData(show: false),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              } else {
                                final spots = history.asMap().entries.map((entry) {
                                  return FlSpot(entry.key.toDouble(), entry.value.price);
                                }).toList();

                                final prices = history.map((e) => e.price).toList();
                                final minPrice = prices.reduce(min);
                                final maxPrice = prices.reduce(max);
                                final padding = (maxPrice - minPrice) * 0.15;
                                
                                final isTrendUp = history.last.price >= history.first.price;
                                final trendColor = isTrendUp ? AppColors.trendUp : AppColors.trendDown;
                                final yAxisFormatter = NumberFormat.currency(
                                  symbol: '',
                                  decimalDigits: widget.metalPrice.price > 100 ? 0 : 2,
                                );

                                chartView = LineChart(
                                  LineChartData(
                                    lineTouchData: LineTouchData(
                                      touchTooltipData: LineTouchTooltipData(
                                        fitInsideHorizontally: true,
                                        fitInsideVertically: true,
                                        getTooltipColor: (touchedSpot) => isDark
                                            ? AppColors.darkCard.withValues(alpha: 0.95)
                                            : Colors.white.withValues(alpha: 0.95),
                                        getTooltipItems: (touchedSpots) {
                                          return touchedSpots.map((spot) {
                                            final idx = spot.x.toInt();
                                            if (idx >= 0 && idx < history.length) {
                                              final item = history[idx];
                                              final formattedDate = _selectedDays == 1
                                                  ? DateFormat('HH:mm').format(item.date)
                                                  : DateFormat('MMM dd, yyyy').format(item.date);
                                              return LineTooltipItem(
                                                '$formattedDate\n${widget.metalPrice.symbol}: ${formatCurrency.format(item.price)}',
                                                TextStyle(
                                                  color: trendColor,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                  ),
                                                );
                                              }
                                              return null;
                                            }).toList();
                                          },
                                        ),
                                      ),
                                      gridData: FlGridData(
                                        show: true,
                                        drawVerticalLine: false,
                                        horizontalInterval: (maxPrice - minPrice) / 3,
                                        getDrawingHorizontalLine: (value) => FlLine(
                                          color: isDark ? AppColors.darkBorder.withValues(alpha: 0.3) : AppColors.lightBorder,
                                          strokeWidth: 1,
                                        ),
                                      ),
                                      titlesData: FlTitlesData(
                                        show: true,
                                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 22,
                                            interval: (visibleRange / 3).clamp(1.0, 100.0),
                                            getTitlesWidget: (value, meta) {
                                              final idx = value.toInt();
                                              if (idx >= 0 && idx < history.length) {
                                                final date = history[idx].date;
                                                return SideTitleWidget(
                                                  axisSide: meta.axisSide,
                                                  child: Text(
                                                    _selectedDays == 1
                                                        ? DateFormat('HH:mm').format(date)
                                                        : DateFormat('MM/dd').format(date),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                                    ),
                                                    maxLines: 1,
                                                    softWrap: false,
                                                  ),
                                                );
                                              }
                                              return const SizedBox.shrink();
                                            },
                                          ),
                                        ),
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 60,
                                            getTitlesWidget: (value, meta) {
                                              return SideTitleWidget(
                                                axisSide: meta.axisSide,
                                                child: Text(
                                                  yAxisFormatter.format(value),
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                                  ),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    extraLinesData: ExtraLinesData(
                                      horizontalLines: [
                                        HorizontalLine(
                                          y: history.first.price,
                                          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                                          strokeWidth: 1.5,
                                          dashArray: [5, 5],
                                          label: HorizontalLineLabel(
                                            show: true,
                                            alignment: Alignment.topRight,
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.5),
                                            ),
                                            labelResolver: (line) => 'Start: ${formatCurrency.format(line.y)}',
                                          ),
                                        ),
                                      ],
                                    ),
                                    borderData: FlBorderData(show: false),
                                    minX: minX,
                                    maxX: maxX,
                                    minY: minPrice - padding,
                                    maxY: maxPrice + padding,
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: spots,
                                        isCurved: true,
                                        color: trendColor,
                                        barWidth: 3,
                                        isStrokeCapRound: true,
                                        dotData: const FlDotData(show: false),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              trendColor.withValues(alpha: 0.2),
                                              trendColor.withValues(alpha: 0.0),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return GestureDetector(
                                onDoubleTap: () {
                                  setState(() {
                                    _zoomMinX = null;
                                    _zoomMaxX = null;
                                  });
                                },
                                onScaleStart: (details) {
                                  _lastFocalX = details.focalPoint.dx;
                                  _baseMinX = _zoomMinX ?? 0.0;
                                  _baseMaxX = _zoomMaxX ?? (history.length - 1).toDouble();
                                },
                                onScaleUpdate: (details) {
                                  final length = history.length;
                                  if (length <= 1) return;

                                  final dx = details.focalPoint.dx - _lastFocalX;
                                  _lastFocalX = details.focalPoint.dx;

                                  setState(() {
                                    final scale = details.horizontalScale;
                                    if (scale != 1.0) {
                                      final currentRange = _baseMaxX - _baseMinX;
                                      final midPoint = (_baseMinX + _baseMaxX) / 2;
                                      final newRange = (currentRange / scale).clamp(4.0, length.toDouble());
                                      _zoomMinX = (midPoint - newRange / 2).clamp(0.0, length - 1.0);
                                      _zoomMaxX = (midPoint + newRange / 2).clamp(0.0, length - 1.0);
                                    }

                                    if ((scale - 1.0).abs() < 0.15 && dx != 0.0) {
                                      final currentMin = _zoomMinX ?? 0.0;
                                      final currentMax = _zoomMaxX ?? (length - 1).toDouble();
                                      final viewportRange = currentMax - currentMin;
                                      final indexDelta = -(dx / 300.0) * viewportRange;

                                      double newMin = currentMin + indexDelta;
                                      double newMax = currentMax + indexDelta;

                                      if (newMin < 0.0) {
                                        newMax -= newMin;
                                        newMin = 0.0;
                                      }
                                      if (newMax > length - 1.0) {
                                        newMin -= (newMax - (length - 1.0));
                                        newMax = length - 1.0;
                                      }

                                      _zoomMinX = newMin.clamp(0.0, length - 1.0);
                                      _zoomMaxX = newMax.clamp(0.0, length - 1.0);
                                    }
                                  });
                                },
                                child: chartView,
                              );
                            },
                          ),
                        ),
                        // Reset Zoom floating action button
                        if (_zoomMinX != null || _zoomMaxX != null)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Material(
                              color: Colors.transparent,
                              child: IconButton(
                                icon: const Icon(Icons.zoom_out_map_rounded, size: 18),
                                tooltip: 'Reset Zoom',
                                style: IconButton.styleFrom(
                                  backgroundColor: (isDark ? AppColors.darkCard : Colors.white).withValues(alpha: 0.8),
                                  padding: const EdgeInsets.all(4),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _zoomMinX = null;
                                    _zoomMaxX = null;
                                  });
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Market Details Text Panel
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Market Key Metrics',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Metrics Grid (Open, Close, High, Low, Bid, Ask)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.3,
                  ),
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    late String label;
                    late String value;
                    final mp = widget.metalPrice;

                    switch (index) {
                      case 0:
                        label = 'Open';
                        value = formatCurrency.format(mp.open);
                        break;
                      case 1:
                        label = 'Prev Close';
                        value = formatCurrency.format(mp.prevClosePrice);
                        break;
                      case 2:
                        label = '24h High';
                        value = formatCurrency.format(mp.high);
                        break;
                      case 3:
                        label = '24h Low';
                        value = formatCurrency.format(mp.low);
                        break;
                    }

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard.withValues(alpha: 0.6) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder.withValues(alpha: 0.3) : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            value,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Quick Calculator Converter Panel
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  color: isDark ? AppColors.darkCard.withValues(alpha: 0.5) : AppColors.lightSurface,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live Asset Calculator',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Convert weight units to fiat currency rates instantly.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            // Input box
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _unitController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: 'Amount (${widget.metalPrice.unit})',
                                  prefixIcon: const Icon(Icons.fitness_center_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Result block
                            Expanded(
                              flex: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Value',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        formatCurrency.format(_calculatedPrice),
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      );
  }
}
