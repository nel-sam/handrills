import 'package:flutter_svg/flutter_svg.dart';
import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/auth/login_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/widgets/n_pro_login_page.dart';

/// Asks a logged-out user to sign in on the way to Pro, and says why: Pro
/// belongs to the account. They can also buy first; then, [purchased], the
/// page asks them to make an account to keep Pro.
class ProLoginPage extends StatelessWidget {
  const ProLoginPage({
    super.key,
    this.onLogin,
    this.onSkip,
    this.onBuyFirst,
    this.purchased = false,
  });

  final VoidCallback? onLogin;
  final VoidCallback? onSkip;
  final VoidCallback? onBuyFirst;

  /// Shown after buying Pro without an account.
  final bool purchased;

  @override
  Widget build(BuildContext context) {
    return NProLoginPage(
      banner: SvgPicture.asset(
        'assets/banners/verbs_hero.svg',
        fit: BoxFit.cover,
      ),
      appName: APP_NAME,
      title: HD.t(purchased ? 'pro_account_title' : 'pro_login_title'),
      details: HD.t(purchased ? 'pro_account_details' : 'pro_login_details'),
      benefits: [
        if (!purchased) ...[
          HD.t('pro_benefit_coach'),
          HD.t('pro_benefit_backup'),
          HD.t('pro_benefit_no_ads'),
        ],
      ],
      otherLabel: purchased ? null : HD.t('pro_buy_first'),
      onOther: onBuyFirst,
      loginButton: LoginButton(onLogin: onLogin),
      skipLabel: HD.t('not_now'),
      onSkip: onSkip,
    );
  }
}
