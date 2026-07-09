import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../shell/home_shell.dart';
import '../l10n/app_localizations.dart';

/// Onboarding flow (Figma nodes 15:2028 / 15:2055 / 15:2069). Stateful: a
/// [PageView] tracks the active page; the last page's button opens the app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _page = PageController();
  int _pageIndex = 0;

  static const _pages = [
    _Page(
      titleKey: 'onboardingTitle1',
      subtitleKey: 'onboardingSub1',
      image: 'assets/images/onboarding/hero-1.png',
    ),
    _Page(
      titleKey: 'onboardingTitle2',
      subtitleKey: 'onboardingSub2',
      image: 'assets/images/onboarding/hero-2.png',
    ),
    _Page(
      titleKey: 'onboardingTitle3',
      subtitleKey: 'onboardingSub3',
      image: 'assets/images/onboarding/hero-3.png',
    ),
  ];

  void _next() {
    if (_pageIndex < _pages.length - 1) {
      _page.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        child: Column(
          children: [
          Expanded(
            child: PageView.builder(
              controller: _page,
              onPageChanged: (i) => setState(() => _pageIndex = i),
              itemCount: _pages.length,
              itemBuilder: (_, i) => _PageView(p: _pages[i]),
            ),
          ),
          // Dots (Figma #15:2048: gap 6, active w24/primary, inactive w8/primary@0.1)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _pageIndex == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _pageIndex == i
                          ? AppTheme.primary
                          : AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
              ],
            ),
          ),
          // Button (Figma #15:2033: h56, primary, radius 16, text 20 white)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GestureDetector(
              onTap: _next,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    _pageIndex == _pages.length - 1
                        ? l.t('onboardingStart')
                        : l.t('onboardingNext'),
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
          ),
          const SizedBox(height: 32),
        ],
        ),
      ),
    );
  }
}

class _Page {
  const _Page({
    required this.titleKey,
    required this.subtitleKey,
    required this.image,
  });
  final String titleKey;
  final String subtitleKey;
  final String image;
}

class _PageView extends StatelessWidget {
  const _PageView({required this.p});

  final _Page p;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Figma #15:2088: hero image is full-bleed at the top (~62% of the
    // screen height), cover-fit — NOT letterboxed or side-padded.
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;
    final imageH = (screenH * 0.56).clamp(360.0, 540.0);

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            width: screenW,
            height: imageH,
            child: SmartAsset(
              p.image,
              width: screenW,
              height: imageH,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
            child: Column(
              children: [
                Text(
                  l.t(p.titleKey),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.font,
                    fontWeight: FontWeight.w700,
                    fontSize: 28,
                    height: 32 / 28,
                    color: AppTheme.dark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.t(p.subtitleKey),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.font,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 18 / 14,
                    color: Color(0xFFA9A9A9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
