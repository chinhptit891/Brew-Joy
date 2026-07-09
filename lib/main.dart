import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'shell/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/language_screen.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/log_drink_screen.dart';
import 'screens/journal_detail_screen.dart';
import 'models/journal_entry.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_provider.dart';
import 'services/journal_store.dart';

/// MT_Brew Joy — entry point.
///
/// Screens are organised per file under `lib/screens/`. The bottom navigation
/// lives only in [HomeShell]; child screens never re-declare it.
///
/// First launch: Language → Onboarding → Home. On later launches the chosen
/// language is restored and the app opens straight to Home.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JournalStore.instance.load();
  final localeProvider = await LocaleProvider.init();
  final seenLanguage = await LocaleProvider.hasChoice();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
      ],
      child: MTBrewApp(seenLanguage: seenLanguage),
    ),
  );
}

class MTBrewApp extends StatelessWidget {
  const MTBrewApp({super.key, required this.seenLanguage});

  final bool seenLanguage;

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      child: MaterialApp(
        title: 'MT_Brew Joy',
        debugShowCheckedModeBanner: false,
        locale: localeProvider.locale,
        supportedLocales: const [
          Locale('vi'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: AppTheme.white,
          fontFamily: AppTheme.font,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppTheme.primary,
            brightness: Brightness.light,
          ),
          textTheme: const TextTheme().apply(
            bodyColor: AppTheme.dark,
            displayColor: AppTheme.dark,
            decoration: TextDecoration.none,
            decorationColor: Colors.transparent,
          ),
        ),
        initialRoute: seenLanguage ? '/home' : '/language',
        routes: {
          '/language': (_) => const LanguageScreen(),
          '/onboarding': (_) => const OnboardingScreen(),
          '/home': (_) => const HomeShell(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/detail') {
            final file = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => RecipeDetailScreen(detailFile: file),
            );
          }
          if (settings.name == '/log') {
            final args = settings.arguments;
            String? name;
            String? image;
            if (args is Map) {
              name = args['name'] as String?;
              image = args['image'] as String?;
            }
            return MaterialPageRoute(
              builder: (_) =>
                  LogDrinkScreen(initialName: name, initialImage: image),
            );
          }
          if (settings.name == '/journal-detail') {
            final entry = settings.arguments as JournalEntry;
            return MaterialPageRoute(
              builder: (_) => JournalDetailScreen(entry: entry),
            );
          }
          return null;
        },
      ),
    );
  }
}
