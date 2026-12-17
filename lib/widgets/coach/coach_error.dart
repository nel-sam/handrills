import 'package:handrills/hd_helpers.dart';
import 'package:handrills/services/lang_coach_service.dart';
import 'package:material_ui/material_ui.dart';

/// Friendly error view with a retry button, shared by the question-loading
/// and results-fetching states of the Coach.
class CoachError extends StatelessWidget {
  const CoachError({
    super.key,
    required this.message,
    required this.error,
    required this.onRetry,
  });

  final String message;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final error = this.error;
    final rateLimited = error is LangCoachException && error.isRateLimited;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              rateLimited
                  ? Icons.hourglass_top_outlined
                  : Icons.cloud_off_outlined,
              size: 64,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  rateLimited ? HD.t('coach_rate_limited') : '$error',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            if (!rateLimited)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(HD.t('retry')),
              ),
          ],
        ),
      ),
    );
  }
}
