import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:handrills/constants.dart';
import 'package:handrills/widgets/keyboard_message/keyboard_setup_card.dart';
import 'package:handrills/widgets/keyboard_message/korean_keyboard_preview.dart';
import 'package:material_ui/material_ui.dart';

/// First-run page: the app needs a Korean keyboard, with links to each
/// platform's instructions for adding one.
class KeyboardMessagePage extends StatelessWidget {
  const KeyboardMessagePage({
    super.key,
    required this.detailsText,
    required this.instructionsButtonText,
    required this.continueText,
    required this.onContinue,
  });

  final String detailsText;
  final String instructionsButtonText;
  final String continueText;
  final Future<void> Function() onContinue;

  static final _androidUrl =
      Uri.parse('https://support.google.com/gboard/answer/7068494');
  static final _iosUrl = Uri.parse(
    'https://support.apple.com/guide/iphone/add-or-change-keyboards-iph73b71eb/ios',
  );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth < 350 ? 20.0 : 24.0;
            final verticalPadding = constraints.maxHeight < 650 ? 16.0 : 24.0;

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            APP_NAME,
                            style: textTheme.titleLarge?.copyWith(
                              color: colorScheme.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            detailsText,
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 22,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const KoreanKeyboardPreview(),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: KeyboardSetupCard(
                                  title: 'iPhone & iPad',
                                  subtitle: instructionsButtonText,
                                  uri: _iosUrl,
                                ),
                              ),
                              // App Review rejects mentions of Android in the iOS app.
                              if (defaultTargetPlatform !=
                                  TargetPlatform.iOS) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: KeyboardSetupCard(
                                    title: 'Android',
                                    subtitle: instructionsButtonText,
                                    uri: _androidUrl,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      onPressed: onContinue,
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        shape: const StadiumBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            continueText,
                            style: textTheme.titleMedium?.copyWith(
                              color: colorScheme.onPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward,
                            size: 17,
                            color: colorScheme.onPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
