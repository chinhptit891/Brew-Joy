import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../models/recipe.dart';
import '../l10n/app_localizations.dart';

/// Recipe detail (Figma 8:999 ingredients / 11:1390 steps).
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.detailFile});

  final String detailFile;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  // Index of the active tab within [_tabs]. Starts on ingredients if present.
  int _tab = 0;
  late Future<RecipeDetail> _future;

  /// Available tabs for the loaded recipe, built from what data exists.
  /// Each entry is either 'ingredients' or 'steps'.
  List<String> get _tabs => _detail == null
      ? const []
      : [
          if (_detail!.hasIngredients) 'ingredients',
          if (_detail!.hasSteps) 'steps',
        ];

  RecipeDetail? _detail;
  String? _loadedLocale;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // initState() runs before the context can read Localizations; create the
    // load future here and re-run it whenever the locale actually changes.
    final code = Localizations.localeOf(context).languageCode;
    if (_loadedLocale != code) {
      _loadedLocale = code;
      _future = RecipeDetail.load(widget.detailFile, code);
    }
  }

  void _syncTab() {
    // Clamp the selected tab to the available tabs; default to the first.
    if (_detail == null || _tabs.isEmpty) return;
    if (_tab >= _tabs.length) setState(() => _tab = 0);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<RecipeDetail>(
      future: _future,
      builder: (ctx, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            backgroundColor: AppTheme.white,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            ),
          );
        }
        final d = snap.data!;
        // Capture detail so the tab bar can rebuild from available sections.
        if (_detail != d) {
          _detail = d;
          _syncTab();
        }
        final showTabs = _tabs.length > 1;
        return Scaffold(
          backgroundColor: AppTheme.white,
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.only(top: 64, bottom: 112),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeroImage(url: d.imageUrl),
                    Transform.translate(
                      offset: const Offset(0, -32),
                      child: _ContentCard(
                        detail: d,
                        tabs: _tabs,
                        tab: _tab,
                        showTabs: showTabs,
                        onTabChanged: (i) => setState(() => _tab = i),
                      ),
                    ),
                    if (_tabs.isNotEmpty &&
                        _tabs[_tab] == 'steps')
                      _StepsSection(steps: d.steps),
                  ],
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
                child: _FixedActionButton(
                  onTap: () => Navigator.of(context).pushNamed(
                    '/log',
                    arguments: {
                      'name': d.title,
                      'image': d.imageUrl,
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
              padding: EdgeInsets.all(8),
              child: Icon(Icons.arrow_back, color: AppTheme.primary, size: 16),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l.t('detailTitle'),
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

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 292.5,
      width: double.infinity,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (c, child, p) => p == null
            ? child
            : Container(
                color: AppTheme.blurTint.withValues(alpha: 0.4),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
        errorBuilder: (c, e, s) => Container(
          color: AppTheme.blurTint.withValues(alpha: 0.5),
          child: const Icon(
            Icons.broken_image_outlined,
            color: AppTheme.searchHint,
          ),
        ),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({
    required this.detail,
    required this.tabs,
    required this.tab,
    required this.showTabs,
    required this.onTabChanged,
  });

  final RecipeDetail detail;
  final List<String> tabs;
  final int tab;
  final bool showTabs;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final active = tabs.isNotEmpty ? tabs[tab] : null;
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 1,
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            detail.title,
            style: _text(
              fontWeight: FontWeight.w700,
              fontSize: 26,
              height: 32 / 26,
              color: AppTheme.dark,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  Recipe.catLabel(detail.categoryLabel, l),
                  style: _text(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    height: 16 / 12,
                    color: const Color(0xFF211A18),
                  ),
                ),
              ),
              Row(
                children: [
                  const SmartAsset(
                    'assets/images/action-banner-icon.svg',
                    width: 20,
                    height: 19,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    detail.rating,
                    style: _text(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      height: 18 / 14,
                      color: AppTheme.dark,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l.tp('ratingCount', {'count': '${detail.ratingCount}'}),
                    style: _text(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      height: 16 / 12,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SummaryStats(
            detail: detail,
            difficulty: detail.difficulty,
            servings: detail.servings,
          ),
          const SizedBox(height: 24),
          Text(
            detail.description,
            style: _text(
              fontWeight: FontWeight.w400,
              fontSize: 14,
              height: 22.75 / 14,
              color: AppTheme.chipText,
            ),
          ),
          if (showTabs) ...[
            const SizedBox(height: 24),
            _TabBar(
              tabs: tabs,
              tab: tab,
              onTabChanged: onTabChanged,
            ),
          ],
          if (active == 'ingredients') ...[
            const SizedBox(height: 16),
            ...[
              for (var i = 0; i < detail.ingredients.length; i++)
                _IngredientRow(
                  ingredient: detail.ingredients[i],
                  isLast: i == detail.ingredients.length - 1,
                ),
            ],
            if (detail.note.isNotEmpty) ...[
              const SizedBox(height: 24),
              _NoteCard(text: detail.note),
            ],
          ] else if (active == 'steps') ...[
            const SizedBox(height: 16),
            Text(
              l.t('noIngredients'),
              style: _text(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                height: 22.75 / 14,
                color: AppTheme.chipText,
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            Text(
              l.t('noDetail'),
              style: _text(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                height: 22.75 / 14,
                color: AppTheme.chipText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryStats extends StatelessWidget {
  const _SummaryStats({
    required this.detail,
    required this.difficulty,
    required this.servings,
  });

  final RecipeDetail detail;
  final String difficulty;
  final String servings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final difficultyLabel =
        difficulty == 'easy' ? l.t('difficultyEasy') : difficulty;
    final servingsLabel = servings == 'one' ? l.t('servingOne') : servings;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        children: [
          _StatColumn(
            icon: Icons.access_time,
            label: l.t('time'),
            value: detail.prepTime(l),
            showDivider: true,
          ),
          _StatColumn(
            icon: Icons.eco_outlined,
            label: l.t('difficulty'),
            value: difficultyLabel,
            showDivider: true,
          ),
          _StatColumn(
            icon: Icons.local_cafe_outlined,
            label: l.t('servings'),
            value: servingsLabel,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.icon,
    required this.label,
    required this.value,
    required this.showDivider,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: showDivider
            ? BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: AppTheme.searchBorder.withValues(alpha: 1),
                  ),
                ),
              )
            : null,
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppTheme.searchHint),
            const SizedBox(height: 4),
            Text(
              label,
              style: _text(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                height: 16 / 12,
                color: AppTheme.searchHint,
              ),
            ),
            Text(
              value,
              style: _text(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                height: 18 / 14,
                color: AppTheme.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tabs,
    required this.tab,
    required this.onTabChanged,
  });

  final List<String> tabs;
  final int tab;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labelKeys = {'ingredients': 'tabIngredients', 'steps': 'tabSteps'};
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < tabs.length; i++) ...[
          _TabItem(
            label: l.t(labelKeys[tabs[i]]!),
            active: tab == i,
            onTap: () => onTabChanged(i),
          ),
          if (i < tabs.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppTheme.primary : Colors.transparent,
              width: 1,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: _text(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            height: 18 / 14,
            color: active ? AppTheme.primary : AppTheme.chipText,
          ),
        ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.ingredient,
    required this.isLast,
  });

  final RecipeIngredient ingredient;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: AppTheme.journalBorder),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              ingredient.name,
              style: _text(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 24 / 16,
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
          if (ingredient.amount.isNotEmpty) ...[
            const SizedBox(width: 12),
            Text(
              ingredient.amount,
              style: _text(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                height: 20 / 14,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1ED),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 18,
                color: AppTheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                l.t('note'),
                style: _text(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: _text(
              fontWeight: FontWeight.w400,
              fontSize: 14,
              height: 22.75 / 14,
              color: const Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepsSection extends StatelessWidget {
  const _StepsSection({required this.steps});

  final List<RecipeStep> steps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _StepRow(
              index: i + 1,
              body: steps[i].body,
              showConnector: i < steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.index,
    required this.body,
    required this.showConnector,
  });

  final int index;
  final String body;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: showConnector ? 24 : 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          offset: Offset(0, 1),
                          blurRadius: 1,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$index',
                      style: _text(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        height: 18 / 14,
                        color: AppTheme.white,
                      ),
                    ),
                  ),
                  if (showConnector)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: CustomPaint(
                          painter: _DashedLinePainter(
                            color: AppTheme.searchBorder,
                          ),
                          size: const Size(1, double.infinity),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 17, vertical: 21),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: const Color(0xFFE6E1E8).withValues(alpha: 0.2),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      offset: Offset(0, 1),
                      blurRadius: 1,
                    ),
                  ],
                ),
                child: Text(
                  body,
                  style: _text(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    height: 20 / 14,
                    color: AppTheme.dark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 4.0;
    var y = 0.0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, y + dash), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) => old.color != color;
}

class _FixedActionButton extends StatelessWidget {
  const _FixedActionButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      color: AppTheme.white,
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(9999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 10),
                  blurRadius: 15,
                  spreadRadius: -3,
                ),
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 4),
                  blurRadius: 6,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SmartAsset(
                  'assets/images/tab-recipes-icon.svg',
                  width: 16,
                  height: 20,
                  color: AppTheme.white,
                ),
                const SizedBox(width: 8),
                Text(
                  l.t('logThisDrink'),
                  style: _text(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    height: 18 / 14,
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
