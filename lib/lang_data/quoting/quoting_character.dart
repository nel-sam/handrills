import 'package:handrills/lang_data/quoting/quoting_pose.dart';

/// The people in the quoting scenes. [name] is how the sentences write them.
enum QuotingCharacter {
  jieun('지은'),
  minsu('민수'),
  teacher('선생님');

  const QuotingCharacter(this.name);

  final String name;

  /// Drawn facing right, toward the other character.
  String assetPath(QuotingPose pose) =>
      'assets/quoting/characters/${EnumName(this).name}_${pose.name}.svg';
}
