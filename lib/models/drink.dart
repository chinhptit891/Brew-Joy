import 'journal_entry.dart';

/// A drink the user has recorded in their journal / home feed.
class Drink {
  const Drink({
    required this.name,
    required this.image,
    required this.time,
    this.rating = '😍',
  });

  final String name;
  final String image; // local asset path (PNG)
  final String time; // e.g. "09:30 AM"
  final String rating; // emoji glyph

  Drink copyWith({
    String? name,
    String? image,
    String? time,
    String? rating,
  }) =>
      Drink(
        name: name ?? this.name,
        image: image ?? this.image,
        time: time ?? this.time,
        rating: rating ?? this.rating,
      );
}

/// A group of recorded drinks sharing a date label (home "history" section).
class DrinkGroup {
  const DrinkGroup({required this.date, required this.entries});

  final String date; // e.g. "16 tháng 5, 2025"
  final List<JournalEntry> entries;
}
