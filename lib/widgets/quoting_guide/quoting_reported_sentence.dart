import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The quote of [scene] as someone reports it, with the quoted verb
/// highlighted.
class QuotingReportedSentence extends StatelessWidget {
  const QuotingReportedSentence({super.key, required this.scene, this.style});

  final QuotingScene scene;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '${scene.before} ',
        children: [
          TextSpan(
            text: scene.answer,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          TextSpan(text: ' ${scene.after}.'),
        ],
      ),
      style: style,
    );
  }
}
