import 'package:flutter_test/flutter_test.dart';
import 'package:handrills/state/susja/count/count_category.dart';
import 'package:handrills/state/susja/count/count_generator.dart';

void main() {
  test('native counts use the short forms before the counter', () {
    expect(CountGenerator.answersFor(CountCategory.people, 1), ['한 명', '한명']);
    expect(CountGenerator.answersFor(CountCategory.animals, 4).first, '네 마리');
    expect(CountGenerator.answersFor(CountCategory.books, 20).first, '스무 권');
    expect(CountGenerator.answersFor(CountCategory.slices, 21).first, '스물한 조각');
    expect(CountGenerator.answersFor(CountCategory.things, 5).first, '다섯 개');
  });

  test('Sino counts use Sino numbers', () {
    expect(CountGenerator.answersFor(CountCategory.months, 6), ['육 개월', '육개월']);
    expect(CountGenerator.answersFor(CountCategory.days, 31).first, '삼십일 일');
    expect(CountGenerator.answersFor(CountCategory.years, 10).first, '십 년');
  });

  test('counts stay between 1 and the category maximum', () {
    for (final category in CountCategory.values) {
      for (var i = 0; i < 200; i++) {
        final state = CountGenerator.createExercise(category);
        expect(state.count, inInclusiveRange(1, category.maxCount));
        expect(state.category, category);
      }
    }
  });

  test('only asks the given categories', () {
    final picked = {CountCategory.days, CountCategory.bottles};
    for (var i = 0; i < 100; i++) {
      expect(
        picked,
        contains(CountGenerator.createRandomExercise(picked).category),
      );
    }
    expect(() => CountGenerator.createRandomExercise(const []),
        throwsArgumentError);
  });
}
