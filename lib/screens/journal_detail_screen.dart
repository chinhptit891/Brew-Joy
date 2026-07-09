import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/any_image.dart';
import '../models/journal_entry.dart';
import '../services/journal_store.dart';
import '../l10n/app_localizations.dart';

/// "Xem lại nhật ký" — read-only review of a single [JournalEntry].
///
/// Opened from a card on the home feed or the journal tab. Shows the cover
/// image, date/time, rating, note and any photos, and offers a delete action
/// that returns to the previous screen.
class JournalDetailScreen extends StatelessWidget {
  const JournalDetailScreen({super.key, required this.entry});

  final JournalEntry entry;

  String _dateLabel(BuildContext context) {
    final d = entry.date;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  String get _timeLabel {
    final d = entry.date;
    return '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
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

    return Scaffold(
      backgroundColor: AppTheme.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(top: top + 64, bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                  child: AnyImage(
                    entry.recipeImage,
                    width: double.infinity,
                    height: 240,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        entry.recipeName,
                        style: _text(
                          fontWeight: FontWeight.w700,
                          fontSize: 26,
                          height: 32 / 26,
                          color: AppTheme.dark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _InfoTile(
                            icon: Icons.calendar_today_outlined,
                            label: l.t('journalDate'),
                            value: _dateLabel(context),
                          ),
                          const SizedBox(width: 12),
                          _InfoTile(
                            icon: Icons.access_time,
                            label: l.t('journalTime'),
                            value: _timeLabel,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: pillBg.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Text(
                              l.t('journalRating'),
                              style: _text(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                                height: 20 / 14,
                                color: AppTheme.chipText,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              entry.ratingEmoji,
                              style: const TextStyle(
                                  fontSize: 20, height: 24 / 20),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              entry.ratingLabel(l),
                              style: _text(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                height: 20 / 14,
                                color: ratingColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l.t('journalNote'),
                        style: _text(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          height: 24 / 18,
                          color: AppTheme.dark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.note.isNotEmpty
                            ? entry.note
                            : l.t('journalNoNote'),
                        style: _text(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          height: 22.75 / 14,
                          color: entry.note.isNotEmpty
                              ? AppTheme.chipText
                              : AppTheme.emptySub,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (entry.photos.isNotEmpty) ...[
                        Text(
                          l.t('journalPhoto'),
                          style: _text(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            height: 24 / 18,
                            color: AppTheme.dark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final p in entry.photos) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: AnyImage(
                                    p,
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                            ],
                          ),
                        ),
                      ] else
                        Text(
                          l.t('journalNoPhoto'),
                          style: _text(
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            height: 22.75 / 14,
                            color: AppTheme.emptySub,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _TopBar(entry: entry),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final l = AppLocalizations.of(context);
    return Container(
      height: top + 64,
      color: AppTheme.white,
      padding: EdgeInsets.fromLTRB(24, top, 24, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.arrow_back, color: AppTheme.primary, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              l.t('journalDetailTitle'),
              style: _text(
                fontWeight: FontWeight.w700,
                fontSize: 26,
                height: 32 / 26,
                color: AppTheme.primary,
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.t('journalDelete')),
                  content: Text(entry.recipeName),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await JournalStore.instance.remove(entry.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.delete_outline,
                  color: AppTheme.primary, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.searchBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.searchBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: _text(
                      fontWeight: FontWeight.w400,
                      fontSize: 11,
                      height: 16 / 11,
                      color: AppTheme.emptySub,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: _text(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      height: 20 / 14,
                      color: AppTheme.dark,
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
