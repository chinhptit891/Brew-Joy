import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../widgets/any_image.dart';
import '../widgets/dashed_container.dart';
import '../models/drink.dart';
import '../models/journal_entry.dart';
import '../services/journal_store.dart';
import '../l10n/app_localizations.dart';

/// Tab 0 — "Trang chủ" (Figma nodes 5:11 / 14:1893).
///
/// Two states are driven by [_today] / [_history]:
///  * empty  (14:1893): only the "Đồ uống hôm nay" header + empty illustration.
///  * filled (5:11): header with a "N món" count, the today card grid, and a
///    dated history group rendered as a horizontal scroll list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    JournalStore.instance.load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// All entries whose drink name matches the search query (case-insensitive).
  List<JournalEntry> _filter(List<JournalEntry> entries) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return entries;
    return entries
        .where((e) => e.recipeName.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<JournalEntry>>(
      stream: JournalStore.instance.stream,
      initialData: JournalStore.instance.all,
      builder: (context, snap) {
        final entries = _filter(snap.data ?? const []);
        final today = entries
            .where((e) => JournalStore.instance.getToday().contains(e))
            .toList();
        final history = _buildHistory(entries);
        final top = MediaQuery.of(context).padding.top;

        return SingleChildScrollView(
          padding: EdgeInsets.only(top: top, bottom: 96),
          child: _MainContent(
            today: today,
            history: history,
            query: _query,
            searchCtrl: _searchCtrl,
            onQueryChanged: (v) => setState(() => _query = v),
            onLogNew: () => Navigator.of(context).pushNamed('/log'),
            onOpen: (e) => Navigator.of(context).pushNamed(
              '/journal-detail',
              arguments: e,
            ),
          ),
        );
      },
    );
  }

  /// Group non-today entries by their date label, newest first.
  List<DrinkGroup> _buildHistory(List<JournalEntry> entries) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final byDate = <String, List<JournalEntry>>{};
    final order = <String>[];
    for (final e in entries) {
      if (e.date.isAfter(start)) continue;
      final label = _dateLabel(e.date);
      byDate.putIfAbsent(label, () {
        order.add(label);
        return [];
      }).add(e);
    }
    return [
      for (final label in order) DrinkGroup(date: label, entries: byDate[label]!),
    ];
  }

  String _dateLabel(DateTime d) {
    final l = AppLocalizations.of(context);
    final monthKey = 'month${d.month}';
    return '${d.day} ${l.t(monthKey)}, ${d.year}';
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({
    required this.today,
    required this.history,
    required this.query,
    required this.searchCtrl,
    required this.onQueryChanged,
    required this.onLogNew,
    required this.onOpen,
  });

  final List<JournalEntry> today;
  final List<DrinkGroup> history;
  final String query;
  final TextEditingController searchCtrl;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onLogNew;
  final ValueChanged<JournalEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HeroSection(),
          const SizedBox(height: 24),
          _SearchField(
            controller: searchCtrl,
            value: query,
            onChanged: onQueryChanged,
          ),
          const SizedBox(height: 24),
          _ActionBanner(onTap: onLogNew),
          const SizedBox(height: 24),
          _TodayListSection(
            today: today,
            history: history,
            onOpen: onOpen,
          ),
        ],
      ),
    );
  }
}

/// Hero: greeting + coffee image (real PNG, not an SVG).
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                l.t('greeting'),
                style: _text(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppTheme.muted,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: _text(
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                    height: 32 / 26,
                    color: AppTheme.dark,
                  ),
                  children: [
                    TextSpan(text: l.t('heroPrompt1')),
                    TextSpan(
                      text: l.t('heroPrompt2'),
                      style: _text(
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                        height: 32 / 26,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        const _HeroCoffee(),
      ],
    );
  }
}

/// The hero cup — uses SmartAsset so the real PNG is decoded correctly.
class _HeroCoffee extends StatelessWidget {
  const _HeroCoffee();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.blurTint.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
          ),
          const Positioned(
            left: 25,
            top: 4,
            child: SmartAsset(
              'assets/images/home/hero.png',
              width: 87,
              height: 130.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.value,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: AppTheme.searchBg,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: AppTheme.searchBorder.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const SmartAsset(
            'assets/images/search-icon.svg',
            width: 18,
            height: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: _text(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: AppTheme.dark,
              ),
              decoration: InputDecoration(
                hintText: l.t('searchHint'),
                hintStyle: _text(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: AppTheme.searchHint,
                ),
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (value.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: const Icon(
                Icons.close,
                size: 18,
                color: AppTheme.searchHint,
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionBanner extends StatelessWidget {
  const _ActionBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: DashedContainer(
        radius: 32,
        dashWidth: 6,
        dashGap: 4,
        strokeWidth: 2,
        color: AppTheme.bannerBorder.withValues(alpha: 0.2),
        padding: const EdgeInsets.all(18),
        fill: AppTheme.bannerBg.withValues(alpha: 0.05),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1A000000),
                    offset: Offset(0, 4),
                    blurRadius: 6,
                    spreadRadius: -4,
                  ),
                  BoxShadow(
                    color: Color(0x1A000000),
                    offset: Offset(0, 10),
                    blurRadius: 15,
                    spreadRadius: -3,
                  ),
                ],
              ),
              child: const Center(
                child: SmartAsset(
                  'assets/images/action-banner-icon.svg',
                  width: 14,
                  height: 14,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.t('bannerTitle'),
                    style: _text(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      height: 18 / 14,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.t('bannerSubtitle'),
                    style: _text(
                      fontWeight: FontWeight.w400,
                      fontSize: 11,
                      height: 16.5 / 11,
                      color: AppTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayListSection extends StatelessWidget {
  const _TodayListSection({
    required this.today,
    required this.history,
    required this.onOpen,
  });

  final List<JournalEntry> today;
  final List<DrinkGroup> history;
  final ValueChanged<JournalEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasToday = today.isNotEmpty;
    final hasHistory = history.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.t('todayDrinks'),
              style: _text(
                fontWeight: FontWeight.w600,
                fontSize: 20,
                height: 28 / 20,
                color: AppTheme.dark,
              ),
            ),
            if (hasToday)
              Text(
                l.tp('todayCount', {'count': '${today.length}'}),
                style: _text(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  height: 18 / 14,
                  color: AppTheme.primary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (!hasToday && !hasHistory) const _EmptyState(),
        if (hasToday)
          Center(
            child: SizedBox(
              width: 320,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final e in today)
                      _DrinkCard(
                        drink: e.toDrink(),
                        width: 154,
                        onTap: () => onOpen(e),
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (hasHistory)
          for (final g in history) ...[
            const SizedBox(height: 24),
            _DateHeader(date: g.date),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: Row(
                  children: [
                    for (var i = 0; i < g.entries.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      _DrinkCard(
                        drink: g.entries[i].toDrink(),
                        width: 154,
                        onTap: () => onOpen(g.entries[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        const SmartAsset(
          'assets/images/home/empty-state.png',
          width: 320,
          height: 168,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 24),
        Text(
          l.t('todayEmptyTitle'),
          textAlign: TextAlign.center,
          style: _text(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            height: 18 / 14,
            color: AppTheme.dark,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l.t('todayEmptySub'),
          textAlign: TextAlign.center,
          style: _text(
            fontWeight: FontWeight.w400,
            fontSize: 14,
            height: 18 / 14,
            color: AppTheme.emptySub,
          ),
        ),
      ],
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.date});

  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SmartAsset(
          'assets/images/tab-journal-icon.svg',
          width: 20,
          height: 20,
          color: AppTheme.dateText,
        ),
        const SizedBox(width: 8),
        Text(
          date,
          style: _text(
            fontFamily: AppTheme.jakarta,
            fontWeight: FontWeight.w500,
            fontSize: 16,
            height: 24 / 16,
            color: AppTheme.dateText,
          ),
        ),
      ],
    );
  }
}

class _DrinkCard extends StatelessWidget {
  const _DrinkCard({
    required this.drink,
    this.width = 154,
    this.onTap,
  });

  final Drink drink;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: AppTheme.cardBorder.withValues(alpha: 0.1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 4),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: AnyImage(
              drink.image,
              width: width,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  drink.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 18 / 14,
                    color: AppTheme.dark,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const SmartAsset(
                      'assets/images/action-banner-icon.svg',
                      width: 11.67,
                      height: 11.08,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      drink.rating,
                      style: _text(
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                        height: 16.5 / 11,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const SmartAsset(
                      'assets/images/time-icon.svg',
                      width: 11.67,
                      height: 11.67,
                      color: AppTheme.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        drink.time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _text(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          height: 16 / 12,
                          color: AppTheme.muted,
                        ),
                      ),
                    ),
                    const SmartAsset(
                      'assets/images/arrow-icon.svg',
                      width: 24,
                      height: 24,
                      color: AppTheme.muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  }
}

TextStyle _text({
  FontWeight fontWeight = FontWeight.w400,
  double fontSize = 14,
  double? height,
  Color color = AppTheme.dark,
  String fontFamily = AppTheme.font,
}) {
  return TextStyle(
    fontFamily: fontFamily,
    fontWeight: fontWeight,
    fontSize: fontSize,
    height: height,
    color: color,
    decoration: TextDecoration.none,
    decorationColor: Colors.transparent,
  );
}
