import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/main.dart';
import 'package:handrills/widgets/keyboard_message/keyboard_message_page.dart';
import 'package:handrills/widgets/keyboard_message/korean_keyboard_preview.dart';
import 'package:handrills/widgets/menus/main_menu.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/app.dart';
import 'support/local_config_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch asks for a Korean keyboard once', (tester) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();

    await tester.pumpWidget(
      HandrillsApp(showAds: false, configService: LocalConfigService()),
    );
    await settle(tester);

    expect(find.byType(KeyboardMessagePage), findsOneWidget);
    expect(find.text(HD.t('korean_keyboard_needed')), findsOneWidget);
    expect(find.byType(KoreanKeyboardPreview), findsOneWidget);
    await pause(tester);

    await tapAndSettle(tester, find.text(HD.t('continue')));

    expect(find.byType(KeyboardMessagePage), findsNothing);
    expect(find.byType(MainMenu), findsOneWidget);
    expect(preferences.getBool('isFirstTime'), isFalse);

    // A later launch goes straight to the menu.
    await tester.pumpWidget(
      HandrillsApp(showAds: false, configService: LocalConfigService()),
    );
    await settle(tester);
    expect(find.byType(KeyboardMessagePage), findsNothing);
    expect(find.byType(MainMenu), findsOneWidget);
  });
}
