import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../screens/home_screen.dart';
import '../screens/recipes_screen.dart';
import '../screens/journal_screen.dart';
import '../l10n/app_localizations.dart';

/// The primary app shell: holds the bottom navigation bar and swaps the active
/// tab screen. Each tab screen owns its own state (see [HomeScreen],
/// [RecipesScreen], [JournalScreen]).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0; // 0: Home, 1: Recipes, 2: Journal

  static const _tabs = <Widget>[
    HomeScreen(),
    RecipesScreen(),
    JournalScreen(),
  ];

  static const _navItems = <_NavItem>[
    _NavItem(
      icon: 'assets/images/tab-home-icon.svg',
      labelKey: 'tabHome',
      iconSize: Size(16, 18),
    ),
    _NavItem(
      icon: 'assets/images/tab-recipes-icon.svg',
      labelKey: 'tabRecipes',
      iconSize: Size(18, 20),
    ),
    _NavItem(
      icon: 'assets/images/tab-journal-icon.svg',
      labelKey: 'tabJournal',
      iconSize: Size(22, 16),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: SafeArea(
        top: false,
        bottom: false,
        child: IndexedStack(
          index: _selectedTab,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: _BottomNavBar(
        selected: _selectedTab,
        items: _navItems,
        onTap: (i) => setState(() => _selectedTab = i),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.labelKey,
    required this.iconSize,
  });
  final String icon;
  final String labelKey;
  final Size iconSize;
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.selected,
    required this.items,
    required this.onTap,
  });

  final int selected;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: AppTheme.navBar,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, -4),
            blurRadius: 20,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 24),
              _NavTab(
                index: i,
                item: items[i],
                active: selected == i,
                onTap: onTap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.index,
    required this.item,
    required this.active,
    required this.onTap,
  });

  final int index;
  final _NavItem item;
  final bool active;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = active ? AppTheme.primary : AppTheme.muted;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 88,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppTheme.primary.withValues(alpha: 0.08) : null,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SmartAsset(
              item.icon,
              width: item.iconSize.width,
              height: item.iconSize.height,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              l.t(item.labelKey),
              style: TextStyle(
                fontFamily: AppTheme.font,
                fontWeight: FontWeight.w500,
                fontSize: 12,
                height: 16 / 12,
                color: color,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
