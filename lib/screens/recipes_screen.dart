import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/smart_asset.dart';
import '../models/recipe.dart';
import '../l10n/app_localizations.dart';

/// Tab 1 — "Công thức" (Figma node 6:603). Stateful: loads the recipe index
/// from bundled JSON, filters by category chip / search, and paginates the
/// results (a page at a time) so we never render all ~250 network images at
/// once — which previously caused jank.
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  int _activeCat = 0; // 0 = Tất cả; 1..n = category order
  List<Recipe> _recipes = const [];
  List<String> _cats = const ['Tất cả'];
  bool _loading = true;

  final _searchCtrl = TextEditingController();
  String _query = '';

  final _scrollCtrl = ScrollController();

  static const int _pageSize = 12;
  List<Recipe> _displayed = const [];
  bool _hasMore = false;
  bool _loadingMore = false;

  String? _loadedLocale;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // initState() runs before the context can read inherited widgets
    // (Localizations), so the first load must happen here. Reload whenever the
    // locale actually changes too (e.g. user switches vi <-> en).
    final code = Localizations.localeOf(context).languageCode;
    if (_loadedLocale != code) {
      _loadedLocale = code;
      _loadRecipes();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRecipes() async {
    final items = await Recipe.loadAll(
      Localizations.localeOf(context).languageCode,
    );
    if (!mounted) return;
    setState(() {
      _recipes = items;
      _cats = Recipe.categoriesOf(items);
      _loading = false;
    });
    _applyFilter();
  }

  /// Recipes after applying the active category and the search query.
  List<Recipe> get _filtered {
    Iterable<Recipe> list = _recipes;
    if (_activeCat != 0) {
      final dataKey = Recipe.keyForLabel(_cats[_activeCat]);
      if (dataKey != null) list = list.where((r) => r.category == dataKey);
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((r) => r.name.toLowerCase().contains(q));
    }
    return list.toList();
  }

  /// Recompute the first page from the current filters. Called on load,
  /// category change and every search keystroke.
  void _applyFilter() {
    final filtered = _filtered;
    final firstPage = filtered.take(_pageSize).toList();
    setState(() {
      _displayed = firstPage;
      _hasMore = filtered.length > firstPage.length;
    });
  }

  void _onScroll() {
    if (_loading || _loadingMore || !_hasMore) return;
    // Trigger "load more" a little before the very end.
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    // Brief delay so the spinner is visible and the UI stays smooth.
    await Future.delayed(const Duration(milliseconds: 300));
    final filtered = _filtered;
    final next =
        filtered.skip(_displayed.length).take(_pageSize).toList();
    if (!mounted) return;
    setState(() {
      _displayed = [..._displayed, ...next];
      _hasMore = _displayed.length < filtered.length;
      _loadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      controller: _scrollCtrl,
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
                  l.t('recipesTitle'),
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
                _RecipeSearch(
                  controller: _searchCtrl,
                  onChanged: (v) {
                    _query = v;
                    _applyFilter();
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _cats.length; i++) ...[
                        _CategoryChip(
                          label: Recipe.catLabel(_cats[i], l),
                          active: i == _activeCat,
                          onTap: () {
                            setState(() => _activeCat = i);
                            _applyFilter();
                          },
                        ),
                        if (i < _cats.length - 1) const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primary,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                else if (_displayed.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 64),
                    child: Center(
                      child: Text(
                        l.t('searchNotFound'),
                        style: TextStyle(
                          fontFamily: AppTheme.font,
                          fontSize: 14,
                          color: AppTheme.searchHint,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: [
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: (360 - 40 - 16) / 2 / 259,
                        children: [
                          for (final r in _displayed)
                            _RecipeCard(
                              recipe: r,
                              onTap: () {
                                if (r.detailFile != null) {
                                  Navigator.of(context)
                                      .pushNamed('/detail', arguments: r.detailFile);
                                }
                              },
                            ),
                        ],
                      ),
                      if (_loadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: AppTheme.primary,
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                        )
                      else if (_hasMore)
                        const SizedBox(height: 24),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeSearch extends StatelessWidget {
  const _RecipeSearch({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.searchBg,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(
          color: AppTheme.searchBorder.withValues(alpha: 0.3),
          width: 1,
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
              style: const TextStyle(
                fontFamily: AppTheme.font,
                fontWeight: FontWeight.w400,
                fontSize: 14,
                height: 20 / 14,
                color: AppTheme.dark,
              ),
              decoration: InputDecoration(
                hintText: l.t('searchHint'),
                hintStyle: TextStyle(
                  fontFamily: AppTheme.font,
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppTheme.searchHint,
                ),
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppTheme.primary : AppTheme.white,
          borderRadius: BorderRadius.circular(9999),
          border: active
              ? null
              : Border.all(
                  color: AppTheme.searchBorder.withValues(alpha: 0.3),
                  width: 1,
                ),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x33B02F00),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: Color(0x33B02F00),
                    offset: Offset(0, 4),
                    blurRadius: 6,
                    spreadRadius: -1,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.font,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            height: 18 / 14,
            color: active ? AppTheme.white : AppTheme.chipText,
          ),
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, this.onTap});

  final Recipe recipe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final child = Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 163,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(32)),
              child: Image.network(
                recipe.imageUrl,
                height: 163,
                fit: BoxFit.cover,
                loadingBuilder: (ctx, child, progress) => progress == null
                    ? child
                    : Container(
                        height: 163,
                        color: AppTheme.blurTint.withValues(alpha: 0.4),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primary,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                errorBuilder: (ctx, error, stack) => Container(
                  height: 163,
                  color: AppTheme.blurTint.withValues(alpha: 0.5),
                  child: const Icon(Icons.broken_image_outlined,
                      color: AppTheme.searchHint),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clamp the title to 2 lines so long Vietnamese titles can
                  // never overflow the fixed-height card.
                  Text(
                    recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.font,
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                      height: 24 / 16,
                      color: AppTheme.dark,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const SmartAsset(
                            'assets/images/action-banner-icon.svg',
                            width: 13.33,
                            height: 12.67,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            recipe.rating,
                            style: const TextStyle(
                              fontFamily: AppTheme.font,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              height: 16 / 12,
                              color: AppTheme.chipText,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const SmartAsset(
                            'assets/images/tab-recipes-icon.svg',
                            width: 13.33,
                            height: 13.33,
                            color: AppTheme.searchHint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l.tp('ratingUnit', {'count': recipe.time}),
                            style: const TextStyle(
                              fontFamily: AppTheme.font,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                              height: 16 / 12,
                              color: AppTheme.chipText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}
