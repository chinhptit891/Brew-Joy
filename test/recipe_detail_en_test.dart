import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:homayangi/models/recipe.dart';
import 'package:homayangi/l10n/app_localizations.dart';

// Verifies that the bilingual detail parser extracts ingredients + steps from
// ENGLISH content (not just Vietnamese). This guards against the regression
// where translating recipe content to English would silently drop steps.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('English detail parses ingredients and steps', () async {
    const file = 'recipes_details/baby-love-cocktail.json';
    // Asset must exist in the bundle.
    final bytes = await rootBundle.load('assets/data/$file.gz');
    expect(bytes.lengthInBytes, greaterThan(0));

    final detail = await RecipeDetail.load(file, 'en');
    expect(detail.title.isNotEmpty, isTrue,
        reason: 'English title should be filled');
    expect(detail.hasIngredients, isTrue,
        reason: 'English ingredients section must be detected');
    expect(detail.hasSteps, isTrue,
        reason: 'English steps section must be detected');
    debugPrint(
        'EN detail: title="${detail.title}", ingredients='
        '${detail.ingredients.length}, steps=${detail.steps.length}');
  });

  test('Vietnamese detail still parses', () async {
    const file = 'recipes_details/baby-love-cocktail.json';
    final detail = await RecipeDetail.load(file, 'vi');
    expect(detail.hasIngredients, isTrue);
    expect(detail.hasSteps, isTrue);
  });

  test('i18n minutes key renders localized prep time', () async {
    final vi = await AppLocalizations.delegate.load(const Locale('vi'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final d = RecipeDetail.empty().copyWith(prepMinutes: 15);
    expect(d.prepTime(vi), '15 phút');
    expect(d.prepTime(en), '15 min');
  });
}
