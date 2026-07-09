import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../widgets/any_image.dart';
import '../models/journal_entry.dart';
import '../services/journal_store.dart';
import '../l10n/app_localizations.dart';

/// Tab 2 — "Nhật ký" (Figma node 16:2262). Monthly overview + today's drinks
/// + the full synced list of every logged entry (newest first). Tapping any
/// card opens the detail/review screen.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  @override
  void initState() {
    super.initState();
    JournalStore.instance.load();
  }

  /// All entries except today's, grouped by date label, newest first.
  List<_EntryGroup> _buildHistory(List<JournalEntry> entries) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final byDate = <String, List<JournalEntry>>{};
    final order = <String>[];
    for (final e in entries) {
      if (e.date.isAfter(start) || e.date.isAtSameMomentAs(start)) continue;
      final label = _dateLabel(e.date);
      byDate.putIfAbsent(label, () {
        order.add(label);
        return [];
      }).add(e);
    }
    return [
      for (final label in order)
        _EntryGroup(date: label, entries: byDate[label]!),
    ];
  }

  String _dateLabel(DateTime d) {
    final l = AppLocalizations.of(context);
    final monthKey = 'month${d.month}';
    return '${d.day} ${l.t(monthKey)}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<JournalEntry>>(
      stream: JournalStore.instance.stream,
      initialData: JournalStore.instance.all,
      builder: (context, snap) {
        final entries = snap.data ?? const [];
        final today = JournalStore.instance.getToday();
        final history = _buildHistory(entries);
        final top = MediaQuery.of(context).padding.top;
        final l = AppLocalizations.of(context);

        return SingleChildScrollView(
          padding: EdgeInsets.only(top: top, bottom: 96),
          child: Column(
            children: [
              SizedBox(
                height: 64,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l.t('journalTitle'),
                      style: const TextStyle(
                        fontFamily: AppTheme.font,
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                        height: 32 / 26,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MonthlyOverview(entries: entries),
                    const SizedBox(height: 24),
                    _DailyLog(
                      entries: today,
                      onOpen: (e) => Navigator.of(context).pushNamed(
                        '/journal-detail',
                        arguments: e,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (history.isNotEmpty)
                      for (final g in history) ...[
                        _DateHeader(date: g.date),
                        const SizedBox(height: 12),
                        for (var i = 0; i < g.entries.length; i++) ...[
                          _JournalDrinkCard(
                            entry: g.entries[i],
                            onTap: () => Navigator.of(context).pushNamed(
                              '/journal-detail',
                              arguments: g.entries[i],
                            ),
                          ),
                          if (i < g.entries.length - 1)
                            const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 24),
                      ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EntryGroup {
  const _EntryGroup({required this.date, required this.entries});
  final String date;
  final List<JournalEntry> entries;
}

class _MonthlyOverview extends StatelessWidget {
  const _MonthlyOverview({required this.entries});

  final List<JournalEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final monthCount = JournalStore.instance.countInMonth(now.year, now.month);
    final dist = JournalStore.instance.ratingDistribution();
    // Rating buckets: 0 (Tuyệt vời/Ngon) -> rất ngon, 2 (Ổn) -> ổn,
    // 3-4 (Không ngon/Tệ) -> cần cải thiện.
    final veryGood = (dist[0] ?? 0) + (dist[1] ?? 0);
    final ok = dist[2] ?? 0;
    final improve = (dist[3] ?? 0) + (dist[4] ?? 0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.journalBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 4),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.pillPeach,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const SmartAsset(
                  'assets/images/tab-journal-icon.svg',
                  width: 20,
                  height: 20,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l.tp('monthOverview', {'month': l.t('month${now.month}')}),
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  height: 28 / 18,
                  color: AppTheme.journalText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatTile(emoji: '🍵', value: '$monthCount', label: l.t('statDrinksMade')),
              _StatTile(emoji: '😊', value: '$veryGood', label: l.t('statVeryGood'), bg: AppTheme.pillOn),
              _StatTile(emoji: '😐', value: '$ok', label: l.t('statOk'), bg: AppTheme.pillAmber),
              _StatTile(emoji: '☹️', value: '$improve', label: l.t('statImprove'), bg: AppTheme.pillPeach),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.emoji,
    required this.value,
    required this.label,
    this.bg = AppTheme.pillOn,
  });

  final String emoji;
  final String value;
  final String label;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: bg.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 20, height: 28 / 20),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: AppTheme.font,
            fontWeight: FontWeight.w700,
            fontSize: 20,
            height: 28 / 20,
            color: AppTheme.journalText,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppTheme.font,
            fontWeight: FontWeight.w400,
            fontSize: 10,
            height: 12.5 / 10,
            color: AppTheme.journalSub,
          ),
        ),
      ],
    );
  }
}

class _DailyLog extends StatelessWidget {
  const _DailyLog({required this.entries, required this.onOpen});

  final List<JournalEntry> entries;
  final ValueChanged<JournalEntry> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final dateLabel = l.tp('todayDate', {
      'day': '${now.day}',
      'month': l.t('month${now.month}'),
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const SmartAsset(
                  'assets/images/tab-journal-icon.svg',
                  width: 20,
                  height: 20,
                  color: AppTheme.journalText,
                ),
                const SizedBox(width: 8),
                Text(
                  dateLabel,
                  style: TextStyle(
                    fontFamily: AppTheme.font,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    height: 24 / 16,
                    color: AppTheme.journalText,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.pillOn.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                l.tp('todayCountPill', {'count': '${entries.length}'}),
                style: const TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  height: 16 / 12,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                l.t('todayEmpty'),
                style: TextStyle(
                  fontFamily: AppTheme.font,
                  fontSize: 14,
                  color: AppTheme.journalSub,
                ),
              ),
            ),
          )
        else
          for (var i = 0; i < entries.length; i++) ...[
            _JournalDrinkCard(
              entry: entries[i],
              onTap: () => onOpen(entries[i]),
            ),
            if (i < entries.length - 1) const SizedBox(height: 16),
          ],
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
          style: TextStyle(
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

class _JournalDrinkCard extends StatelessWidget {
  const _JournalDrinkCard({required this.entry, this.onTap});

  final JournalEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isGood = entry.ratingIndex <= 1;
    final isOk = entry.ratingIndex == 2;
    final pillBg = isGood
        ? AppTheme.pillOn
        : isOk
            ? AppTheme.pillAmber
            : AppTheme.pillPeach;
    final ratingColor = isGood
        ? AppTheme.pillOn
        : isOk
            ? AppTheme.badgeOn
            : AppTheme.pillPeach;

    final child = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.journalBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 4),
            blurRadius: 15,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AnyImage(
              entry.recipeImage,
              width: 96,
              height: 96,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.recipeName,
                  style: const TextStyle(
                    fontFamily: AppTheme.font,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    height: 20 / 16,
                    color: AppTheme.journalText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l.tp('alreadyBrewed', {'rating': entry.ratingLabel(l)}),
                  style: const TextStyle(
                    fontFamily: AppTheme.font,
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    height: 16 / 12,
                    color: AppTheme.journalSub,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: pillBg.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.ratingEmoji,
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          height: 15 / 10,
                          color: ratingColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        entry.ratingLabel(l),
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          height: 15 / 10,
                          color: ratingColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}
