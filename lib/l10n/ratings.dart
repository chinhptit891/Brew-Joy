import 'app_localizations.dart';

/// Shared rating scale used by the journal log and the home feed.
///
/// Index order is fixed: 0 = amazing … 4 = bad. Emojis are language-neutral;
/// labels are localized via [label].
class Ratings {
  const Ratings._();

  /// emoji glyphs, index-aligned with [labelKeys].
  static const List<String> emojis = [
    '😍',
    '😋',
    '😐',
    '😟',
    '😫',
  ];

  /// i18n keys for each rating label.
  static const List<String> labelKeys = [
    'ratingTuyetVoi',
    'ratingNgon',
    'ratingOn',
    'ratingKhongNgon',
    'ratingTe',
  ];

  static String emoji(int index) =>
      emojis[index.clamp(0, emojis.length - 1)];

  static String label(int index, AppLocalizations l) =>
      l.t(labelKeys[index.clamp(0, labelKeys.length - 1)]);

  static int get count => emojis.length;
}
