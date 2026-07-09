import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../widgets/any_image.dart';
import '../widgets/dashed_container.dart';
import '../models/journal_entry.dart';
import '../services/journal_store.dart';
import '../l10n/app_localizations.dart';
import '../l10n/ratings.dart';

/// "Ghi lại đồ uống" (Figma node 6:879).
///
/// [initialName] / [initialImage] are passed from the recipe detail screen so
/// the user starts with the drink they just made pre-filled.
class LogDrinkScreen extends StatefulWidget {
  const LogDrinkScreen({
    super.key,
    this.initialName,
    this.initialImage,
  });

  final String? initialName;
  final String? initialImage;

  @override
  State<LogDrinkScreen> createState() => _LogDrinkScreenState();
}

class _LogDrinkScreenState extends State<LogDrinkScreen> {
  int _rating = 0;
  late DateTime _date = DateTime.now();
  late TimeOfDay _time = TimeOfDay.now();
  final TextEditingController _note = TextEditingController();
  late final TextEditingController _name = TextEditingController();

  // The image shown on the resulting journal entry card. Defaults to the
  // bundled sample, or the recipe image when opened from a recipe.
  late String _image = widget.initialImage ?? 'assets/images/journal/cafe-sua-da.png';

  // Picked photos are device file paths (from the Android image picker).
  final List<String> _photos = <String>[];

  final ImagePicker _picker = ImagePicker();

  static const _maxNoteLength = 300;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // initState() runs before the context can read Localizations; populate the
    // default field text here instead.
    final l = AppLocalizations.of(context);
    _name.text = widget.initialName ?? l.t('defaultDrinkName');
    _note.text = l.t('defaultNote');
  }

  @override
  void dispose() {
    _note.dispose();
    _name.dispose();
    super.dispose();
  }

  DateTime get _dateTime => DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      );

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final entry = JournalEntry(
      id: '',
      recipeName: _name.text.trim().isEmpty ? l.t('fallbackDrink') : _name.text.trim(),
      recipeImage: _image,
      ratingIndex: _rating,
      date: _dateTime,
      note: _note.text.trim(),
      photos: _photos,
    );
    await JournalStore.instance.add(entry);
    if (mounted) Navigator.of(context).pop();
  }

  /// Open the Android image picker (system intent) and add the chosen photo.
  Future<void> _pickPhoto() async {
    final xfile = await _picker.pickImage(source: ImageSource.gallery);
    if (xfile == null) return; // user cancelled the picker
    setState(() {
      _photos.add(xfile.path);
      _image = xfile.path; // use the latest photo as the card image
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) setState(() => _time = picked);
  }

  String get _dateLabel {
    final d = _date;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  String get _timeLabel {
    final h = _time.hour.toString().padLeft(2, '0');
    final m = _time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.only(top: topInset + 64, bottom: 128),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Section(
                    title: l.t('drinkName'),
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.searchBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.searchBorder),
                      ),
                      child: TextField(
                        controller: _name,
                        onChanged: (_) => setState(() {}),
                        style: _text(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          height: 20 / 14,
                          color: AppTheme.dark,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: l.t('drinkNameHint'),
                          hintStyle: TextStyle(
                            fontFamily: AppTheme.font,
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            height: 20 / 14,
                            color: AppTheme.emptySub,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _Section(
                    title: l.t('rating'),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < Ratings.count; i++) ...[
                            _RatingChip(
                              label: Ratings.label(i, l),
                              emoji: Ratings.emojis[i],
                              active: _rating == i,
                              onTap: () => setState(() => _rating = i),
                            ),
                            if (i < Ratings.count - 1)
                              const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ),
                  _Section(
                    title: l.t('brewTime'),
                    child: Row(
                      children: [
                        Expanded(
                          child: _DateTimePicker(
                            icon: Icons.calendar_today_outlined,
                            value: _dateLabel,
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _DateTimePicker(
                            icon: Icons.access_time,
                            value: _timeLabel,
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Section(
                    title: l.t('noteTitle'),
                    subtitle: l.t('optional'),
                    child: Stack(
                      children: [
                        Material(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            height: 128,
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.searchBorder),
                            ),
                            child: TextField(
                              controller: _note,
                              maxLines: null,
                              maxLength: _maxNoteLength,
                              buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: l.t('noteHint'),
                                hintStyle: TextStyle(
                                  fontFamily: AppTheme.font,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14,
                                  height: 20 / 14,
                                  color: AppTheme.emptySub,
                                ),
                              ),
                              style: _text(
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                height: 20 / 14,
                                color: AppTheme.dark,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Text(
                            l.tp('noteCounter', {
                              'count': '${_note.text.length}',
                              'max': '$_maxNoteLength',
                            }),
                            style: _text(
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              height: 16 / 12,
                              color: AppTheme.chipText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Section(
                    title: l.t('addPhoto'),
                    subtitle: l.t('optional'),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _AddPhotoButton(onTap: _pickPhoto),
                          for (final p in _photos) ...[
                            const SizedBox(width: 16),
                            _PhotoThumb(
                              asset: p,
                              onRemove: () => setState(() {
                                _photos.remove(p);
                                // fall back to the previous photo (or the
                                // recipe/default image) when the cover is gone
                                _image = _photos.isNotEmpty
                                    ? _photos.last
                                    : (widget.initialImage ??
                                        'assets/images/journal/cafe-sua-da.png');
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _TopBar(),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomSaveBar(
              onTap: _save,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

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
              padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back, color: AppTheme.primary, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            l.t('logDrinkTitle'),
            style: _text(
              fontWeight: FontWeight.w700,
              fontSize: 26,
              height: 32 / 26,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RichText(
            text: TextSpan(
              style: _text(
                fontWeight: FontWeight.w600,
                fontSize: 20,
                height: 28 / 20,
                color: AppTheme.dark,
              ),
              children: [
                TextSpan(text: '$title '),
                if (subtitle != null)
                  TextSpan(
                    text: subtitle,
                    style: _text(
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      height: 28 / 13,
                      color: AppTheme.emptySub,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({
    required this.label,
    required this.emoji,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = active ? AppTheme.primary : AppTheme.chipText;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.pillPeach : AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppTheme.primary : AppTheme.searchBorder,
            width: active ? 1.5 : 1,
          ),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x1AFF5722),
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    offset: Offset(0, 1),
                    blurRadius: 1,
                  ),
                ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28, height: 1)),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _text(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                height: 16 / 12,
                color: activeColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTimePicker extends StatelessWidget {
  const _DateTimePicker({
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppTheme.searchBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.searchBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _text(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppTheme.dark,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: AppTheme.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.asset, required this.onRemove});

  final String asset;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(48),
            child: AnyImage(asset, width: 96, height: 96, fit: BoxFit.cover),
          ),
          Positioned(
            top: -8,
            right: -8,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppTheme.dark,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1A000000),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.close, size: 10, color: AppTheme.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  const _AddPhotoButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DashedContainer(
        radius: 48,
        dashWidth: 6,
        dashGap: 4,
        strokeWidth: 2,
        color: AppTheme.searchBorder,
        child: const SizedBox(
          width: 96,
          height: 96,
          child: Center(
            child: SmartAsset(
              'assets/images/action-banner-icon.svg',
              width: 18,
              height: 18,
              color: AppTheme.chipText,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomSaveBar extends StatelessWidget {
  const _BottomSaveBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Color(0xFFFEF7FF),
            Color(0xF2FEF7FF),
            Color(0x00FEF7FF),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33FF5722),
                  offset: Offset(0, 10),
                  blurRadius: 15,
                  spreadRadius: -3,
                ),
                BoxShadow(
                  color: Color(0x33FF5722),
                  offset: Offset(0, 4),
                  blurRadius: 6,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline,
                    color: AppTheme.white, size: 20),
                const SizedBox(width: 12),
                Text(
                  l.t('saveJournal'),
                  style: _text(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    height: 28 / 20,
                    color: AppTheme.white,
                  ),
                ),
              ],
            ),
          ),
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
