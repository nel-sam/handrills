import 'package:handrills/hd_helpers.dart';
import 'package:handrills/widgets/menus/cards/square_menu_card.dart';
import 'package:handrills/widgets/menus/cards/wide_menu_card.dart';
import 'package:handrills/widgets/menus/counting_categories/counting_categories_menu.dart';
import 'package:handrills/widgets/menus/menu_page_header.dart';
import 'package:handrills/widgets/susja_exercise/age/age_exercise.dart';
import 'package:handrills/widgets/susja_exercise/sigan_exercise/sigan_exercise.dart';
import 'package:material_ui/material_ui.dart';

class NumbersMenu extends StatelessWidget {
  const NumbersMenu({super.key});

  void _open(BuildContext context, Widget destination) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 40 - 12) / 2;
            final cardHeight = (cardWidth * 0.89).clamp(0.0, 200.0);

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MenuPageHeader(title: HD.t('numbers')),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: SquareMenuCard(
                          transLabel: HD.t('time'),
                          label: '시간',
                          watermarkChar: '시',
                          height: cardHeight,
                          onTap: () => _open(context, const SiganExercise()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SquareMenuCard(
                          transLabel: HD.t('age'),
                          label: '나이',
                          watermarkChar: '나',
                          isBoldMode: true,
                          height: cardHeight,
                          onTap: () => _open(context, const AgeExercise()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  WideMenuCard(
                    transLabel: HD.t('counting'),
                    label: '수 세기',
                    onTap: () => _open(context, const CountingCategoriesMenu()),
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
