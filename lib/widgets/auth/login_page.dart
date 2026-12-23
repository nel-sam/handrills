import 'package:flutter_svg/flutter_svg.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/auth/login_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_login_page.dart';

/// Asks the user to sign in, on first launch and while logged out.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key, this.onLogin, this.onSkip});

  final VoidCallback? onLogin;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return NLoginPage(
      banner: SvgPicture.asset(
        'assets/banners/verbs_hero.svg',
        fit: BoxFit.cover,
      ),
      appName: APP_NAME,
      title: HD.t('login_banner_title'),
      details: HD.t('login_banner_details'),
      loginButton: LoginButton(onLogin: onLogin),
      skipLabel: HD.t('skip'),
      onSkip: onSkip,
    );
  }
}
