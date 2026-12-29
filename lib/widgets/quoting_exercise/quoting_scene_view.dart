import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:handrills/lang_data/quoting/quoting_pose.dart';
import 'package:handrills/lang_data/quoting/quoting_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The scene's pixel art: its background, the speaker on the left in the
/// pose of what they said, and the listener mirrored on the right.
class QuotingSceneView extends StatelessWidget {
  const QuotingSceneView({super.key, required this.scene});

  final QuotingScene scene;

  // Sizes in art pixels: the backgrounds are 96x60, the characters 24x32.
  static const _artWidth = 96.0;
  static const _artHeight = 60.0;
  static const _characterWidth = 24.0;
  static const _characterHeight = 32.0;
  static const _characterTop = 26.0;
  static const _speakerLeft = 14.0;
  static const _listenerLeft = 58.0;

  /// Leaves room for the answer and the buttons on tablets.
  static const _maxHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fullHeight = constraints.maxWidth * _artHeight / _artWidth;
          // Cuts off the top: the characters stand at the bottom.
          return Align(
            alignment: Alignment.bottomCenter,
            heightFactor: math.min(1, _maxHeight / fullHeight),
            child: _scene(),
          );
        },
      ),
    );
  }

  Widget _scene() {
    return AspectRatio(
      aspectRatio: _artWidth / _artHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / _artWidth;
          return Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  scene.background.assetPath,
                  fit: BoxFit.fill,
                ),
              ),
              _character(
                key: const ValueKey('quoting-speaker'),
                assetPath: scene.speaker.assetPath(
                  QuotingPose.speakerPose(scene.type),
                ),
                left: _speakerLeft * scale,
                scale: scale,
              ),
              _character(
                key: const ValueKey('quoting-listener'),
                assetPath: scene.listener.assetPath(QuotingPose.listen),
                left: _listenerLeft * scale,
                scale: scale,
                flip: true,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _character({
    required Key key,
    required String assetPath,
    required double left,
    required double scale,
    bool flip = false,
  }) {
    return Positioned(
      key: key,
      left: left,
      top: _characterTop * scale,
      width: _characterWidth * scale,
      height: _characterHeight * scale,
      child: Transform.flip(
        flipX: flip,
        child: SvgPicture.asset(assetPath, fit: BoxFit.fill),
      ),
    );
  }
}
