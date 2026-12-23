import 'package:handrills/hd_helpers.dart';
import 'package:handrills/state/config/config_notifier.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_login_button.dart';
import 'package:provider/provider.dart';

/// HanDrills' login button: loads the config again for the user who logged
/// in or out, since the API can answer differently per user.
class LoginButton extends StatelessWidget {
  const LoginButton({super.key, this.onLogin});

  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    final config = context.read<ConfigNotifier>();
    return NLoginButton(
      loginLabel: HD.t('login'),
      logoutLabel: HD.t('logout'),
      loginFailedMessage: HD.t('login_failed'),
      onLogin: () async {
        await config.load();
        onLogin?.call();
      },
      onLogout: config.load,
    );
  }
}
