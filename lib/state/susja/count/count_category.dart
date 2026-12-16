import 'package:material_ui/material_ui.dart';

/// The counting categories, in the order the categories screen shows them.
///
/// [key] is the translation key for the name and what saved data uses.
/// [counter] follows the number in the answer, and [isSino] says which
/// numbers it takes. [maxCount] is the largest count asked.
enum CountCategory {
  people('people', '명', Icons.person, isSino: false, maxCount: 98),
  animals('animals', '마리', Icons.pets, isSino: false, maxCount: 98),
  bottles('bottles', '병', Icons.wine_bar, isSino: false, maxCount: 98),
  things('things', '개', Icons.bike_scooter, isSino: false, maxCount: 98),
  books('books', '권', Icons.book_outlined, isSino: false, maxCount: 98),
  slices('slices', '조각', Icons.local_pizza_outlined,
      isSino: false, maxCount: 98),
  carsMachines('cars_machines', '대', Icons.directions_car_outlined,
      isSino: false, maxCount: 98),
  days('days', '일', Icons.calendar_today_outlined, isSino: true, maxCount: 31),
  months('months', '개월', Icons.calendar_month_outlined,
      isSino: true, maxCount: 24),
  years('years', '년', Icons.event_available, isSino: true, maxCount: 30);

  const CountCategory(
    this.key,
    this.counter,
    this.icon, {
    required this.isSino,
    required this.maxCount,
  });

  final String key;
  final String counter;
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
