import 'package:handrills/constants.dart';
import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/coach/coach.dart';
import 'package:handrills/widgets/menus/cards/hero_menu_card.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/dongsa/dongsa_menu.dart';
import 'package:handrills/widgets/menus/numbers_menu.dart';
import 'package:handrills/widgets/menus/quoting/quoting_menu.dart';
import 'package:material_ui/material_ui.dart';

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
              const SizedBox(height: 14),
              HeroMenuCard(
                transLabel: HD.t('coach'),
                label: '코치',
                imageAssetPath: 'assets/banners/verbs_hero.svg',
                onTap: () => _open(context, const Coach()),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: SquareMenuCard(
                        transLabel: HD.t('numbersExercise'),
                        label: '숫자',
                        watermarkChar: '숫',
                        onTap: () => _open(context, const NumbersMenu()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: SquareMenuCard(
                        transLabel: HD.t('verbs'),
                        label: '동사',
                        watermarkChar: '동',
                        isBoldMode: true,
                        onTap: () => _open(context, const DongsaMenu()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              WideMenuCard(
                transLabel: HD.t('quotingExercise'),
                label: '인용',
                onTap: () => _open(context, const QuotingMenu()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
