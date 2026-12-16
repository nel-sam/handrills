import 'package:handrills/widgets/keyboard_message/keyboard_preview_key.dart';
import 'package:material_ui/material_ui.dart';

/// A picture of the Korean 2-set (두벌식) phone keyboard, with the globe key
/// that switches keyboards highlighted.
///
/// Every row adds up to 20 flex units, so letter keys (2 units) line up
/// across rows like on a phone.
class KoreanKeyboardPreview extends StatelessWidget {
  const KoreanKeyboardPreview({super.key});

  static const _letterRows = [
    ['ㅂ', 'ㅈ', 'ㄷ', 'ㄱ', 'ㅅ', 'ㅛ', 'ㅕ', 'ㅑ', 'ㅐ', 'ㅔ'],
    ['ㅁ', 'ㄴ', 'ㅇ', 'ㄹ', 'ㅎ', 'ㅗ', 'ㅓ', 'ㅏ', 'ㅣ'],
    ['ㅋ', 'ㅌ', 'ㅊ', 'ㅍ', 'ㅠ', 'ㅜ', 'ㅡ'],
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Korean keyboard',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 342 / 230,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            children: [
              _row([for (final letter in _letterRows[0]) _letter(letter)]),
              _row([
                const Spacer(),
                for (final letter in _letterRows[1]) _letter(letter),
                const Spacer(),
              ]),
              _row([
                _function(
                    3,
                    const KeyboardPreviewKey(
                      icon: Icons.arrow_upward,
                      isFunctionKey: true,
                    )),
                for (final letter in _letterRows[2]) _letter(letter),
                _function(
                    3,
                    const KeyboardPreviewKey(
                      icon: Icons.backspace_outlined,
                      isFunctionKey: true,
                    )),
              ]),
              _row([
                _function(
                    4,
                    const KeyboardPreviewKey(
                      label: '123',
                      isFunctionKey: true,
                    )),
                _function(
                    3,
                    const KeyboardPreviewKey(
                      key: ValueKey('keyboard-preview-globe'),
                      icon: Icons.language,
                      isFunctionKey: true,
                      highlighted: true,
                    )),
                _function(9, const KeyboardPreviewKey(label: '스페이스')),
                _function(
                    4,
                    const KeyboardPreviewKey(
                      icon: Icons.keyboard_return,
                      isFunctionKey: true,
                    )),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(List<Widget> keys) => Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: keys,
        ),
      );

  Widget _letter(String letter) =>
      Expanded(flex: 2, child: KeyboardPreviewKey(label: letter));

  Widget _function(int flex, KeyboardPreviewKey key) =>
      Expanded(flex: flex, child: key);
}
