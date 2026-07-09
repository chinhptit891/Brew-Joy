import 'dart:convert' show jsonDecode, utf8;
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;

import '../l10n/app_localizations.dart';

/// A recipe shown in the "Công thức" grid. Loaded from the bundled
/// `assets/data/recipes_index.json` index.
class Recipe {
  const Recipe({
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.time,
    required this.category,
    this.detailFile,
  });

  final String name;
  final String imageUrl; // remote URL from the dataset
  final String rating; // e.g. "4.8"
  final String time; // e.g. "10 phút"
  final String category; // dataset key, e.g. "tra"
  final String? detailFile; // recipes_details/xxx.json

  static const String catAll = 'all';

  /// Dataset key -> i18n key for the category label.
  static const Map<String, String> _catKeys = {
    'cocktail': 'catCocktail',
    'mojito': 'catMojito',
    'soda': 'catSoda',
    'tra': 'catTra',
    'sua-chua-yogurt': 'catSuaChua',
    'da-xay': 'catDaXay',
    'lam-kem': 'catKem',
  };

  /// Localized category label. Falls back to the raw key when unknown.
  static String catLabel(String key, AppLocalizations l) {
    if (key == catAll) return l.t('catAll');
    final i18nKey = _catKeys[key];
    return i18nKey != null ? l.t(i18nKey) : (key == 'drink' ? l.t('catFallback') : key);
  }

  /// Reverse lookup: given a dataset key, return it (chips now store keys).
  static String? keyForLabel(String key) => key;

  /// Pick the localized value from a bilingual `{vi, en}` field.
  static String bilingualPick(Map<String, dynamic>? field, String locale) {
  if (field == null) return '';
  final en = field['en'] as String? ?? '';
  final vi = field['vi'] as String? ?? '';
  return (locale == 'en' && en.isNotEmpty) ? en : vi;
}

  /// Loads the bundled `recipes_index.json.gz`. Defensive: any malformed entry
  /// is skipped and a parse failure returns an empty list (so the UI shows its
  /// "not found" state instead of spinning forever).
  static Future<List<Recipe>> loadAll(String locale) async {
    try {
      final bytes = await rootBundle.load('assets/data/recipes_index.json.gz');
      final json = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
      final data = jsonDecode(json);
      if (data is! Map<String, dynamic>) return const [];
      final items = <Recipe>[];
      for (final entry in data.entries) {
        final key = entry.key;
        final list = entry.value;
        if (list is! List) continue;
        for (final raw in list) {
          if (raw is! Map<String, dynamic>) continue;
          final m = raw;
          final ratingMap = m['rating'] is Map<String, dynamic>
              ? m['rating'] as Map<String, dynamic>
              : null;
          final name = Recipe.bilingualPick(
            m['title'] is Map<String, dynamic>
                ? m['title'] as Map<String, dynamic>
                : null,
            locale,
          );
          final imageUrl = m['featured_image'];
          // A recipe needs at least a name and image to be shown.
          if (name.isEmpty || imageUrl is! String) continue;
          items.add(Recipe(
            name: name,
            imageUrl: imageUrl,
            rating: ratingMap?['value']?.toString() ?? '0',
            time: '${ratingMap?['count'] is int ? ratingMap!['count'] as int : 0}',
            category: key,
            detailFile: m['detail_file'] is String ? m['detail_file'] as String : null,
          ));
        }
      }
      return items;
    } catch (e) {
      // Never let a malformed asset block the whole tab.
      debugPrint('Recipe.loadAll failed: $e');
      return const [];
    }
  }

  /// Category dataset keys (with [catAll] first) derived from the data.
  static List<String> categoriesOf(List<Recipe> recipes) {
    final keys = <String>{};
    for (final r in recipes) {
      keys.add(r.category);
    }
    final ordered = <String>[catAll];
    for (final k in _catKeys.keys) {
      if (keys.contains(k)) ordered.add(k);
    }
    return ordered;
  }
}

/// A step in a recipe's preparation (mapped from a detail section).
class RecipeStep {
  const RecipeStep({required this.index, required this.body});

  final int index;
  final String body;
}

/// One ingredient row (name + optional amount).
class RecipeIngredient {
  const RecipeIngredient({required this.name, this.amount = ''});

  final String name;
  final String amount;
}

/// Full recipe detail, loaded from `assets/data/recipes_details/<id>.json`.
class RecipeDetail {
  const RecipeDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.ratingCount,
    required this.categoryLabel,
    required this.prepMinutes,
    required this.difficulty,
    required this.servings,
    required this.note,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String rating;
  final int ratingCount;
  final String categoryLabel;
  final int prepMinutes;
  final String difficulty;
  final String servings;
  final String note;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;

  /// Prep time, localized as "X min".
  String prepTime(AppLocalizations l) =>
      l.tp('minutes', {'count': '$prepMinutes'});

  bool get hasIngredients => ingredients.isNotEmpty;
  bool get hasSteps => steps.isNotEmpty;

  static final _stepRe = RegExp(
    r'^(?:Bước|Step)\s*(\d+)\s*[:：.]?\s*(.+)$',
    caseSensitive: false,
  );

  static final _amountRe = RegExp(
    r'^([\d.,/\s]+(?:muỗng canh|thìa cà phê|chén|cốc|ml|g|quả|ly|lít|muỗng|'
    r'gram|kg|tablespoon|teaspoons?|tbsp|tsp|cups?|oz|lb|liter|litre|'
    r'slice|slices|piece|pieces|can|cans|bottle|bottles|drops?|pinch|'
    r'pinches))\s+(.+)$',
    caseSensitive: false,
  );

  static RecipeIngredient _parseIngredient(String raw) {
    var text = raw.trim();
    if (text.endsWith('.')) {
      text = text.substring(0, text.length - 1);
    }
    final match = _amountRe.firstMatch(text);
    if (match != null) {
      return RecipeIngredient(
        amount: match.group(1)!.trim(),
        name: match.group(2)!.trim(),
      );
    }
    return RecipeIngredient(name: text);
  }

  // Bilingual section-header detection (Vietnamese + English) so detail pages
  // work after the recipe content is translated.
  static final _enIngredientRe = RegExp(
    r'\b(ingredient|ingredients|material|materials|recipe|recipes)\b',
    caseSensitive: false,
  );
  static final _enStepRe = RegExp(
    r'\b(step|steps|instruction|instructions|method|process|make|making|'
    r'prepare|preparation|preparing|direction|directions|how to|execution|'
    r'procedure|cooking|do it|guide)\b',
    caseSensitive: false,
  );

  static bool _isIngredientSection(String header) {
    final h = header.toLowerCase();
    return h.contains('nguyên liệu') ||
        h.contains('công thức pha chế') ||
        h.startsWith('công thức') ||
        _enIngredientRe.hasMatch(h);
  }

  // A section holds the preparation procedure when its header mentions steps
  // or execution. These hold steps as prose, not only numbered "Bước N:".
  static bool _isStepSection(String header) {
    final h = header.toLowerCase();
    return h.contains('bước') ||
        h.contains('thực hiện') ||
        h.contains('cách làm') ||
        h.contains('quy trình') ||
        h.contains('hướng dẫn') ||
        h.contains('chế biến') ||
        _enStepRe.hasMatch(h);
  }

  // Imperative cooking verbs: a prose sentence starting with one is a step,
  // even inside a section whose header doesn't mention "bước". Bilingual.
  static final _cookRe = RegExp(
    r'^(cắt|cho|trộn|khuấy|đun|đảo|rót|thêm|ướp|dầm|xay|đánh|ngâm|lọc|nấu|'
    r'gạn|trình bày|trang trí|thưởng thức|đổ|ủ|làm|tạo|hoàn thành|sên|rim|'
    r'luộc|hấp|rang|quấy|tắt|bật|gọt|vớt|múc|khuấy đều|pha|trộn đều|'
    r'cut|add|mix|stir|boil|fry|pour|put|marinate|mash|blend|whisk|soak|'
    r'strain|cook|filter|serve|decorate|enjoy|brew|combine|place|fill|top|'
    r'chill|refrigerate|dissolve|simmer|heat|cool|peel|scoop|shake|whip|'
    r'garnish|taste|squeeze|crush|freeze|melt|roast|bake|grill|layer|wrap|'
    r'rinse|drain|sprinkle|drizzle|brush|coat|roll|fold|steam|set aside)\b',
    caseSensitive: false,
  );

  static Future<RecipeDetail> load(String detailFile, String locale) async {
    try {
      final file = detailFile.replaceFirst('recipes_details/', '');
      final bytes =
          await rootBundle.load('assets/data/recipes_details/$file.gz');
      final json = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
      final m = jsonDecode(json);
      if (m is! Map<String, dynamic>) {
        return RecipeDetail.empty();
      }
      final ratingMap = m['rating'] is Map<String, dynamic>
          ? m['rating'] as Map<String, dynamic>
          : <String, dynamic>{};
      final id = (m['id'] as String?) ?? '';

      final ingredients = <RecipeIngredient>[];
      final steps = <RecipeStep>[];
      final sections = (m['sections'] is List ? m['sections'] as List : []);

      for (final s in sections) {
        if (s is! Map<String, dynamic>) continue;
        final sec = s;
        final header =
            Recipe.bilingualPick(sec['header'] is Map<String, dynamic>
                ? sec['header'] as Map<String, dynamic>
                : null, locale);
        final content = (sec['content'] is List ? sec['content'] as List : []);
        final isIngredientSection = _isIngredientSection(header);
        final isStepSection = !isIngredientSection && _isStepSection(header);

        for (final c in content) {
          if (c is! Map<String, dynamic>) continue;
          final cm = c;
          final type = cm['type'] as String?;
          if (type == 'list' && isIngredientSection) {
            for (final item in (cm['items'] is List ? cm['items'] as List : [])) {
              final textMap = item is Map<String, dynamic> ? item : null;
              final text = Recipe.bilingualPick(textMap, locale);
              if (text.isNotEmpty) ingredients.add(_parseIngredient(text));
            }
          } else if (type == 'paragraph') {
            final textMap = cm['text'] is Map<String, dynamic>
                ? cm['text'] as Map<String, dynamic>
                : null;
            final text = Recipe.bilingualPick(textMap, locale);
            final match = _stepRe.firstMatch(text.trim());
            if (match != null) {
              steps.add(RecipeStep(
                index: int.tryParse(match.group(1)!) ?? steps.length + 1,
                body: match.group(2)!.trim(),
              ));
            } else if (isStepSection) {
              // Prose step inside a step section: keep it as a numbered step.
              final clean = text.trim();
              if (clean.isNotEmpty) {
                steps.add(RecipeStep(
                  index: steps.length + 1,
                  body: clean,
                ));
              }
            } else if (!isIngredientSection) {
              // Fallback: a paragraph that reads as a cooking instruction
              // (starts with an imperative verb) counts as a step too.
              final sentences = text.split(RegExp(r'[.!?\n]'));
              for (final sentence in sentences) {
                final s2 = sentence.trim();
                if (s2.length > 8 && _cookRe.hasMatch(s2)) {
                  steps.add(RecipeStep(
                    index: steps.length + 1,
                    body: s2,
                  ));
                }
              }
            }
          } else if (type == 'list') {
            for (final item in (cm['items'] is List ? cm['items'] as List : [])) {
            final textMap = item is Map<String, dynamic> ? item : null;
            final text =
                Recipe.bilingualPick(textMap, locale).trim();
              final match = _stepRe.firstMatch(text);
              if (match != null) {
                steps.add(RecipeStep(
                  index: int.tryParse(match.group(1)!) ?? steps.length + 1,
                  body: match.group(2)!.trim(),
                ));
              } else if (isStepSection && text.isNotEmpty) {
                steps.add(RecipeStep(
                  index: steps.length + 1,
                  body: text,
                ));
              } else if (!isIngredientSection && text.isNotEmpty) {
                steps.add(RecipeStep(
                  index: steps.length + 1,
                  body: text,
                ));
              }
            }
          }
        }
      }

      final categoryLabel = await _categoryLabelForId(id, locale) ?? 'drink';
      final stepCount = steps.length;
      // Store the prep time as a plain number of minutes; the UI localizes it.
      final prepMinutes = stepCount <= 3
          ? 10
          : stepCount <= 5
              ? 15
              : 20;

      final intro = Recipe.bilingualPick(m['introduction'] is Map<String, dynamic>
          ? m['introduction'] as Map<String, dynamic>
          : null, locale);
      final note =
          intro.length > 120 ? '${intro.substring(0, 120)}...' : intro;

      return RecipeDetail(
        id: id,
        title: Recipe.bilingualPick(m['title'] is Map<String, dynamic>
            ? m['title'] as Map<String, dynamic>
            : null, locale),
        description: Recipe.bilingualPick(m['description'] is Map<String, dynamic>
            ? m['description'] as Map<String, dynamic>
            : null, locale),
        imageUrl: (m['featured_image'] as String?) ?? '',
        rating: (ratingMap['value'] as String?) ?? '0',
        ratingCount: (ratingMap['count'] is int ? ratingMap['count'] as int : 0),
        categoryLabel: categoryLabel,
        prepMinutes: prepMinutes,
        difficulty: 'easy',
        servings: 'one',
        note: note.isNotEmpty
            ? note
            : Recipe.bilingualPick(m['description'] is Map<String, dynamic>
                ? m['description'] as Map<String, dynamic>
                : null, locale),
        ingredients: ingredients,
        steps: steps,
      );
    } catch (e) {
      debugPrint('RecipeDetail.load failed: $e');
      return RecipeDetail.empty();
    }
  }

  /// Empty placeholder so the detail screen renders an "empty" state instead of
  /// hanging on a broken asset.
  factory RecipeDetail.empty() => const RecipeDetail(
        id: '',
        title: '',
        description: '',
        imageUrl: '',
        rating: '0',
        ratingCount: 0,
        categoryLabel: 'drink',
        prepMinutes: 0,
        difficulty: 'easy',
        servings: 'one',
        note: '',
        ingredients: [],
        steps: [],
      );

  RecipeDetail copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? rating,
    int? ratingCount,
    String? categoryLabel,
    int? prepMinutes,
    String? difficulty,
    String? servings,
    String? note,
    List<RecipeIngredient>? ingredients,
    List<RecipeStep>? steps,
  }) =>
      RecipeDetail(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        imageUrl: imageUrl ?? this.imageUrl,
        rating: rating ?? this.rating,
        ratingCount: ratingCount ?? this.ratingCount,
        categoryLabel: categoryLabel ?? this.categoryLabel,
        prepMinutes: prepMinutes ?? this.prepMinutes,
        difficulty: difficulty ?? this.difficulty,
        servings: servings ?? this.servings,
        note: note ?? this.note,
        ingredients: ingredients ?? this.ingredients,
        steps: steps ?? this.steps,
      );

  // Memoized index so we don't reload all 219 recipes on every detail open.
  static List<Recipe>? _indexCache;

  static Future<String?> _categoryLabelForId(String id, String locale) async {
    if (id.isEmpty) return null;
    _indexCache ??= await Recipe.loadAll(locale);
    for (final r in _indexCache!) {
      if (r.detailFile != null && r.detailFile!.contains(id)) {
        return r.category;
      }
    }
    return null;
  }
}
