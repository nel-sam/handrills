import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A button that opens a platform's instructions for adding a keyboard.
class KeyboardSetupCard extends StatelessWidget {
  const KeyboardSetupCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.uri,
  });

  final String title;
  final String subtitle;
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return OutlinedButton(
      onPressed: () => launchUrl(uri, mode: LaunchMode.externalApplication),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 58),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.25),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        foregroundColor: colorScheme.onSurface,
        backgroundColor: colorScheme.surfaceContainerLow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontSize: 11.5,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 9.5,
                    height: 1.15,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.open_in_new, size: 14, color: colorScheme.primary),
        ],
      ),
    );
  }
}
