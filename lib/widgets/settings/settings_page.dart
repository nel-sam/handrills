import 'package:material_ui/material_ui.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/auth/account_section.dart';
import 'package:handrills/widgets/settings/settings_section_label.dart';
import 'package:handrills/widgets/shared/hd_page_header.dart';

/// The app's settings. For now only the account.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: HdPageHeader(title: HD.t('settings')),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  SettingsSectionLabel(HD.t('account')),
                  const AccountSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
