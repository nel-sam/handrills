import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/lang_data/particles/particle_course.dart';
import 'package:handrills/widgets/auth/pro_pages.dart';
import 'package:handrills/widgets/coach/coach.dart';
import 'package:handrills/widgets/menus/cards/hero_menu_card.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_menu.dart';
import 'package:handrills/widgets/menus/numbers_menu.dart';
import 'package:handrills/widgets/menus/quoting/quoting_menu.dart';
import 'package:handrills/state/config/config_notifier.dart';
import 'package:handrills/widgets/reference_guides/reference_guides_page.dart';
import 'package:handrills/widgets/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nrs_flutter_lib/spotlight/n_spotlight_patterns_page.dart';
import 'package:nrs_flutter_lib/widgets/n_pro_banner.dart';
import 'package:nrs_flutter_lib/widgets/n_reference_row_card.dart';
import 'package:nrs_flutter_lib/widgets/n_settings_button.dart';
import 'package:provider/provider.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  void _open(BuildContext context, Widget destination) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _MenuHeader(),
              const SizedBox(height: 14),
              NProBanner(
                title: HD.t('pro_banner'),
                benefits: [
                  HD.t('pro_benefit_coach'),
                  HD.t('pro_benefit_no_ads'),
                ],
                failed: HD.t('account_action_failed'),
                proPages: proPages,
              ),
              HeroMenuCard(
                transLabel: HD.t('coach'),
                label: '코치',
                imageAssetPath: 'assets/banners/verbs_hero.svg',
                onTap: () => _open(context, const Coach()),
              ),
              const SizedBox(height: 14),
              NReferenceRowCard(
                icon: Icons.menu_book_outlined,
                title: HD.t('referenceGuides'),
                onTap: () => _open(context, const ReferenceGuidesPage()),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SquareMenuCard(
                      transLabel: HD.t('numbersExercise'),
                      label: '숫자',
                      watermarkChar: '숫',
                      onTap: () => _open(context, const NumbersMenu()),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SquareMenuCard(
                      transLabel: HD.t('verbs'),
                      label: '동사',
                      watermarkChar: '동',
                      isBoldMode: true,
                      onTap: () => _open(context, const DongsaMenu()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: WideMenuCard(
                      transLabel: HD.t('quotingExercise'),
                      label: '인용',
                      onTap: () => _open(context, const QuotingMenu()),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: WideMenuCard(
                      transLabel: HD.t('spotlight_menu'),
                      label: '조사',
                      onTap: () => _open(
                        context,
                        const NSpotlightPatternsPage(course: particleCourse),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final enableAuth = context.select<ConfigNotifier, bool>(
        (config) => config.state.config.enableAuth);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                APP_NAME,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  letterSpacing: -1.0,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '한국어를 배우자',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        // Settings only holds the account for now.
        if (enableAuth)
          NSettingsButton(
            tooltip: HD.t('settings'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
      ],
    );
  }
}
