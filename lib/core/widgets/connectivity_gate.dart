import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import '../localization/app_localizations.dart';
import '../../providers/providers.dart';
import '../../providers/connectivity_provider.dart';

/// ConnectivityGate intercepts user interaction and blocks the application
/// with a fullscreen, beautiful, and localized "No Internet Connection" overlay
/// when the device is detected to be offline and no cached prices are found.
/// If cached prices exist, it allows navigation and overlays an offline warning banner.
class ConnectivityGate extends ConsumerStatefulWidget {
  /// The app child widget to show when online.
  final Widget child;

  /// Constructor
  const ConnectivityGate({super.key, required this.child});

  @override
  ConsumerState<ConnectivityGate> createState() => _ConnectivityGateState();
}

class _ConnectivityGateState extends ConsumerState<ConnectivityGate> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    setState(() {
      _isRetrying = true;
    });

    // Force a fresh connectivity check
    await ref.read(connectivityProvider.notifier).forceCheck();

    // Small delay to prevent visual stutter and give realistic user response feedback
    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      setState(() {
        _isRetrying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(connectivityProvider);
    final settings = ref.watch(settingsProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final cacheKey = 'cached_prices_${settings.currency}';
    final hasCachedPrices = prefs.getString(cacheKey) != null;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final showFullScreenOffline = !isOnline && !hasCachedPrices;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Keep the main Navigator / widget tree mounted to preserve route state
          Offstage(
            offstage: showFullScreenOffline,
            child: widget.child,
          ),
          if (showFullScreenOffline)
            Positioned.fill(
              child: Scaffold(
                backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Glowing circular warning background for the offline state
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.trendDown.withValues(alpha: isDark ? 0.12 : 0.08),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.trendDown.withValues(alpha: isDark ? 0.25 : 0.15),
                                width: 2.0,
                              ),
                              boxShadow: [
                                if (isDark)
                                  BoxShadow(
                                    color: AppColors.trendDown.withValues(alpha: 0.05),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                            child: const Icon(
                              Icons.wifi_off_rounded,
                              size: 56,
                              color: AppColors.trendDown,
                            ),
                          ),
                          const SizedBox(height: 32),
                          
                          // Translated Title
                          Text(
                            AppLocalizations.translate('offline_title', settings.language),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              letterSpacing: -0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          
                          // Translated Message
                          Text(
                            AppLocalizations.translate('offline_message', settings.language),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 36),
                          
                          // Retry Button Container
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _isRetrying ? null : _handleRetry,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.5),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: _isRetrying
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.refresh_rounded, size: 20),
                                          const SizedBox(width: 8),
                                          Text(
                                            AppLocalizations.translate('retry_button', settings.language),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            _OfflineBanner(isOnline: isOnline),
        ],
      ),
    );
  }
}

/// An animated status bar banner overlay that displays when the device is offline.
class _OfflineBanner extends ConsumerStatefulWidget {
  final bool isOnline;

  const _OfflineBanner({required this.isOnline});

  @override
  ConsumerState<_OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<_OfflineBanner> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  bool _showBanner = false;
  bool _localOnline = true;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _localOnline = widget.isOnline;
    _showBanner = !widget.isOnline;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1.5), // Start offscreen (top)
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    if (_showBanner) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _OfflineBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOnline != widget.isOnline) {
      _dismissTimer?.cancel();
      if (!widget.isOnline) {
        // Device went offline
        setState(() {
          _localOnline = false;
          _showBanner = true;
        });
        _controller.forward();
      } else {
        // Device came back online
        setState(() {
          _localOnline = true;
        });
        // Keep the banner green ("Back Online") for 3 seconds, then slide out
        _dismissTimer = Timer(const Duration(seconds: 3), () {
          _controller.reverse().then((_) {
            if (mounted) {
              setState(() {
                _showBanner = false;
              });
            }
          });
        });
      }
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showBanner) return const SizedBox.shrink();

    final settings = ref.watch(settingsProvider);
    final bannerColor = _localOnline 
        ? AppColors.trendUp.withValues(alpha: 0.95)
        : AppColors.trendDown.withValues(alpha: 0.95);

    final title = _localOnline
        ? AppLocalizations.translate('online_banner_title', settings.language)
        : AppLocalizations.translate('offline_banner_title', settings.language);

    final desc = _localOnline
        ? AppLocalizations.translate('online_banner_desc', settings.language)
        : AppLocalizations.translate('offline_banner_desc', settings.language);

    final icon = _localOnline
        ? Icons.wifi_rounded
        : Icons.wifi_off_rounded;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _offsetAnimation,
        child: Material(
          color: Colors.transparent,
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bannerColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white24,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        desc,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
