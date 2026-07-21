import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../network/api_exceptions.dart';

/// A beautiful and informative error display widget to guide users during network or server failures.
class CustomErrorWidget extends StatelessWidget {
  /// The default error message to show if none can be inferred.
  final String message;

  /// Optional title for the error. Defaults to "Request Failed".
  final String title;

  /// Callback action when the user triggers the "Retry" button.
  final VoidCallback? onRetry;

  /// Optional raw error object or exception.
  final Object? error;

  /// Optional custom icon to override default inference.
  final IconData? icon;

  /// Constructor
  const CustomErrorWidget({
    super.key,
    required this.message,
    this.title = 'Request Failed',
    this.onRetry,
    this.error,
    this.icon,
  });

  String _getFriendlyMessage(Object? err, String fallbackMessage) {
    if (err == null) return fallbackMessage;
    if (err is ApiException) {
      return err.message;
    }
    final errStr = err.toString();
    if (errStr.contains('Device is offline') || 
        errStr.contains('SocketException') || 
        errStr.contains('Network is unreachable') ||
        errStr.contains('NoInternetException')) {
      return 'No internet connection detected. Please check your network settings.';
    }
    if (errStr.contains('TimeoutException') || errStr.contains('timed out')) {
      return 'Connection timed out. The server took too long to respond.';
    }
    if (errStr.contains('ServerException') || errStr.contains('500') || errStr.contains('server error')) {
      return 'Server error occurred. Please try again later.';
    }
    if (errStr.startsWith('Exception:')) {
      return errStr.replaceFirst('Exception:', '').trim();
    }
    return fallbackMessage;
  }

  IconData _getIconForError(Object? err, String msg) {
    if (err is NoInternetException) {
      return Icons.wifi_off_rounded;
    }
    if (err is TimeoutException) {
      return Icons.timer_off_rounded;
    }
    if (err is ServerException) {
      return Icons.cloud_off_rounded;
    }
    final errStr = (err?.toString() ?? msg).toLowerCase();
    if (errStr.contains('offline') || errStr.contains('internet') || errStr.contains('network') || errStr.contains('socket')) {
      return Icons.wifi_off_rounded;
    }
    if (errStr.contains('timeout') || errStr.contains('time out')) {
      return Icons.timer_off_rounded;
    }
    if (errStr.contains('server') || errStr.contains('500') || errStr.contains('502') || errStr.contains('503')) {
      return Icons.dns_rounded;
    }
    return Icons.error_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final displayMessage = _getFriendlyMessage(error, message);
    final displayIcon = icon ?? _getIconForError(error, displayMessage);

    return LayoutBuilder(
      builder: (context, constraints) {
        final useCompact = constraints.maxHeight < 250;

        return Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(useCompact ? 12.0 : 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon Container with gradient background
                  Container(
                    padding: EdgeInsets.all(useCompact ? 12 : 20),
                    decoration: BoxDecoration(
                      color: AppColors.trendDown.withValues(alpha: isDark ? 0.15 : 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      displayIcon,
                      size: useCompact ? 32 : 48,
                      color: AppColors.trendDown,
                    ),
                  ),
                  SizedBox(height: useCompact ? 12 : 24),
                  // Error Title
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: useCompact ? 16 : 20,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: useCompact ? 6 : 12),
                  // Error Description
                  Text(
                    displayMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      fontSize: useCompact ? 13 : null,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  // Retry Action Button
                  if (onRetry != null) ...[
                    SizedBox(height: useCompact ? 16 : 32),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: onRetry,
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                          label: const Text('Try Again'),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
