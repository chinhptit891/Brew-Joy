// Smoke test: boots the real app and verifies the language screen renders.
import 'package:flutter_test/flutter_test.dart';

import 'package:homayangi/main.dart';
import 'package:homayangi/l10n/locale_provider.dart';

void main() {
  testWidgets('App boots to the language screen', (WidgetTester tester) async {
    final provider = await LocaleProvider.init();
    await tester.pumpWidget(
      MTBrewApp(seenLanguage: false),
    );
    await tester.pumpAndSettle();

    // Language picker shows the "choose language" heading.
    expect(find.textContaining('Chọn ngôn ngữ'), findsWidgets);
    expect(provider, isNotNull);
  });
}
