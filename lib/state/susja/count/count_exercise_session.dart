import 'package:flutter/foundation.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/state/susja/count/count_exercise_state.dart';
import 'package:handrills/state/susja/count/count_generator.dart';

/// One counting session: [itemCount] questions from [categories], created
/// as the learner reaches them.
class CountExerciseSession extends ChangeNotifier {
  CountExerciseSession({
    required this.itemCount,
    required Iterable<CountCategory> categories,
  }) : categories = Set.unmodifiable(categories) {
    if (itemCount < 1) {
      throw ArgumentError.value(itemCount, 'itemCount', 'Must be positive.');
    }
    if (this.categories.isEmpty) {
      throw ArgumentError.value(categories, 'categories', 'Must not be empty.');
    }
    _states.add(CountGenerator.createRandomExercise(this.categories));
  }

  final int itemCount;

  /// Questions only come from these categories.
  final Set<CountCategory> categories;
  final List<CountExerciseState> _states = [];
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;
  bool get canGoPrevious => _currentIndex > 0;
  bool get isLast => _currentIndex == itemCount - 1;
  CountExerciseState get activeState => _states[_currentIndex];

  void updateAnswer(String value) {
    activeState.updateCount(value);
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
      _states.add(CountGenerator.createRandomExercise(categories));
    }
    notifyListeners();
  }

  void setPrevious() {
    if (!canGoPrevious) return;
    _currentIndex--;
    notifyListeners();
  }
}
