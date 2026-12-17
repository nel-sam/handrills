import 'package:flutter/foundation.dart';
import 'package:handrills/state/quoting/quoting_exercise_state.dart';
import 'package:handrills/state/quoting/quoting_scene_picker.dart';

/// One quoting session: [itemCount] scenes, picked as the learner reaches
/// them so each pick sees the latest results.
class QuotingSession extends ChangeNotifier {
  QuotingSession({required this.itemCount, required this.picker}) {
    if (itemCount < 1) {
      throw ArgumentError.value(itemCount, 'itemCount', 'Must be positive.');
    }
    _states.add(QuotingExerciseState(scene: picker.next()));
  }

  final int itemCount;
  final QuotingScenePicker picker;
  final List<QuotingExerciseState> _states = [];
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;
  bool get canGoPrevious => _currentIndex > 0;
  bool get isLast => _currentIndex == itemCount - 1;
  QuotingExerciseState get activeState => _states[_currentIndex];

  void updateAnswer(String value) {
    activeState.userInput = value;
    notifyListeners();
  }

  void markCompleted() {
    activeState.attempt.completionHandled = true;
    notifyListeners();
  }

  /// Only Next counts as leaving a question: going back is free.
  void setNext() {
    if (isLast) return;
    activeState.attempt.leaveQuestion([activeState.answerField]);
    _currentIndex++;
    if (_currentIndex == _states.length) {
      final scene = picker.next(
        previousCombo: _states.last.scene.combo,
        usedSceneIds: {for (final state in _states) state.scene.id},
      );
      _states.add(QuotingExerciseState(scene: scene));
    }
    notifyListeners();
  }

  void setPrevious() {
    if (!canGoPrevious) return;
    _currentIndex--;
    notifyListeners();
  }
}
