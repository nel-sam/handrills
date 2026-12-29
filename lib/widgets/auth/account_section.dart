import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/auth/login_button.dart';
import 'package:handrills/widgets/auth/pro_pages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_account_section.dart';
import 'package:nrs_flutter_lib/widgets/n_account_section_labels.dart';

/// HanDrills's account on the Settings page: the login button and, while
/// logged in, clearing the progress and deleting the account.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return NAccountSection(
      loginButton: const LoginButton(),
      proPages: proPages,
      labels: NAccountSectionLabels(
        clearProgress: HD.t('clear_progress'),
        clearProgressMessage: HD.t('clear_progress_message'),
        deleteAccount: HD.t('delete_account'),
        deleteAccountMessage: HD.t('delete_account_message'),
        deleteAccountFinalMessage: HD.t('delete_account_final_message'),
        cancel: HD.t('cancel'),
        failed: HD.t('account_action_failed'),
        getPro: HD.t('get_pro'),
        proActive: HD.t('pro_active'),
        loginBackupHint: HD.t('login_backup_hint'),
      ),
    );
  }
}
