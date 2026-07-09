import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/locale_provider.dart';
import '../theme/app_theme.dart';

/// First-launch language picker. Selecting a language persists it via
/// [LocaleProvider] and moves on to onboarding (or home if already seen).
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  Locale _selected = const Locale('vi');

  static const _options = [
    _Lang(locale: Locale('vi'), flag: '🇻🇳', key: 'languageVietnamese'),
    _Lang(locale: Locale('en'), flag: '🇬🇧', key: 'languageEnglish'),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.t('chooseLanguage'),
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w700,
                  fontSize: 28,
                  height: 34 / 28,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap your language to continue',
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppTheme.muted,
                ),
              ),
              const Spacer(),
              // Centered 1x2 vertical grid of language cards.
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    children: [
                      for (var i = 0; i < _options.length; i++) ...[
                        if (i > 0) const SizedBox(height: 16),
                        _LanguageOption(
                          option: _options[i],
                          title: l.t(_options[i].key),
                          selected:
                              _selected.languageCode == _options[i].locale.languageCode,
                          onTap: () =>
                              setState(() => _selected = _options[i].locale),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  final provider = context.read<LocaleProvider>();
                  // Apply immediately so the next screen is already localized.
                  await provider.setLocale(_selected);
                  if (!mounted) return;
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pushReplacementNamed('/onboarding');
                },
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      l.t('confirmLanguage'),
                      style: const TextStyle(
                        fontFamily: AppTheme.font,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        height: 32 / 20,
                        color: AppTheme.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Lang {
  const _Lang({
    required this.locale,
    required this.flag,
    required this.key,
  });
  final Locale locale;
  final String flag;
  final String key;
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.option,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final _Lang option;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 96,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.searchBorder,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.25),
                    offset: const Offset(0, 8),
                    blurRadius: 20,
                    spreadRadius: -6,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(
              option.flag,
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: selected ? AppTheme.white : AppTheme.dark,
                ),
              ),
            ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: selected ? 1 : 0,
              child: const Icon(Icons.check_circle,
                  color: AppTheme.white, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}
