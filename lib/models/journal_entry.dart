import '../models/drink.dart';
import '../l10n/ratings.dart';
import '../l10n/app_localizations.dart';

/// A single recorded drink log entry, persisted in shared preferences.
class JournalEntry {
  JournalEntry({
    required this.id,
    required this.recipeName,
    required this.recipeImage,
    required this.ratingIndex,
    required this.date,
    this.note = '',
    this.photos = const [],
  });

  final String id;
  final String recipeName;
  final String recipeImage; // local asset path (PNG)
  final int ratingIndex; // 0..4 — indexes into [Ratings]
  final DateTime date;
  final String note;
  final List<String> photos;

  String ratingLabel(AppLocalizations l) => Ratings.label(ratingIndex, l);
  String get ratingEmoji => Ratings.emoji(ratingIndex);

  /// Short "HH:MM" time label for the home feed.
  String get timeLabel {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipeName': recipeName,
        'recipeImage': recipeImage,
        'ratingIndex': ratingIndex,
        'date': date.toIso8601String(),
        'note': note,
        'photos': photos,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        recipeName: json['recipeName'] as String,
        recipeImage: json['recipeImage'] as String,
        ratingIndex: (json['ratingIndex'] as int?) ?? 0,
        date: DateTime.parse(json['date'] as String),
        note: (json['note'] as String?) ?? '',
        photos: (json['photos'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
      );

  JournalEntry copyWith({
    String? id,
    String? recipeName,
    String? recipeImage,
    int? ratingIndex,
    DateTime? date,
    String? note,
    List<String>? photos,
  }) =>
      JournalEntry(
        id: id ?? this.id,
        recipeName: recipeName ?? this.recipeName,
        recipeImage: recipeImage ?? this.recipeImage,
        ratingIndex: ratingIndex ?? this.ratingIndex,
        date: date ?? this.date,
        note: note ?? this.note,
        photos: photos ?? this.photos,
      );

  /// Convert to the lightweight [Drink] viewmodel used by home cards.
  Drink toDrink() => Drink(
        name: recipeName,
        image: recipeImage,
        time: timeLabel,
        rating: ratingEmoji,
      );
}
