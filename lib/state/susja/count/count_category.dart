import 'package:handrills/lang_data/tested_ability.dart';
import 'package:material_ui/material_ui.dart';

/// The counting categories, in the order the categories screen shows them.
///
/// [key] is the translation key for the name and what saved data uses.
/// [counter] follows the number in the answer, and [isSino] says which
/// numbers it takes. [maxCount] is the largest count asked.
enum CountCategory {
  people('people', '명', TestedAbility.counterPeople, Icons.person,
      isSino: false, maxCount: 98),
  animals('animals', '마리', TestedAbility.counterAnimals, Icons.pets,
      isSino: false, maxCount: 98),
  bottles('bottles', '병', TestedAbility.counterBottles, Icons.wine_bar,
      isSino: false, maxCount: 98),
  things('things', '개', TestedAbility.counterThings, Icons.bike_scooter,
      isSino: false, maxCount: 98),
  books('books', '권', TestedAbility.counterBooks, Icons.book_outlined,
      isSino: false, maxCount: 98),
  slices(
      'slices', '조각', TestedAbility.counterSlices, Icons.local_pizza_outlined,
      isSino: false, maxCount: 98),
  carsMachines('cars_machines', '대', TestedAbility.counterCarsMachines,
      Icons.directions_car_outlined,
      isSino: false, maxCount: 98),
  days('days', '일', TestedAbility.counterDays, Icons.calendar_today_outlined,
      isSino: true, maxCount: 31),
  months('months', '개월', TestedAbility.counterMonths,
      Icons.calendar_month_outlined,
      isSino: true, maxCount: 24),
  years('years', '년', TestedAbility.counterYears, Icons.event_available,
      isSino: true, maxCount: 30);

  const CountCategory(
    this.key,
    this.counter,
    this.ability,
    this.icon, {
    required this.isSino,
    required this.maxCount,
  });

  /// Part of the saved progress, so don't change it.
  final String key;
  final String counter;
  final TestedAbility ability;
  final IconData icon;
  final bool isSino;
  final int maxCount;

  static CountCategory? fromKey(String key) {
    for (final category in values) {
      if (category.key == key) return category;
    }
    return null;
  }
}
