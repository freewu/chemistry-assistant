import 'package:flutter/material.dart' hide Element;

import '../../data/elements.dart';
import '../../l10n/app_strings.dart';
import '../../state/app_appearance.dart';
import '../../state/settings_controller.dart';
import '../../theme/app_theme.dart';
import 'element_detail.dart';
import 'periodic_export.dart';
import 'periodic_logic.dart';
import 'periodic_strings.dart';
import 'periodic_tile.dart';

/// 元素表页：周期表 / 列表两种视图，支持搜索、分类筛选、温度物态模拟、
/// 物理化学属性着色、默写模式与图片导出。
class PeriodicPage extends StatefulWidget {
  const PeriodicPage({super.key});

  @override
  State<PeriodicPage> createState() => _PeriodicPageState();
}

class _PeriodicPageState extends State<PeriodicPage> with AppAppearanceAware {
  /// 宽屏（左侧详情面板 + 右侧周期表）的最小页面宽度。
  static const double _wideLayoutMinWidth = 1040;

  final TextEditingController _searchController = TextEditingController();

  PeriodicViewMode _mode = PeriodicViewMode.category;
  int _selectedNumber = 1;
  ElementCategory? _categoryFilter;
  double _temperature = 25;
  bool _quizMode = false;
  QuizHideMode _quizHide = QuizHideMode.both;
  final Set<int> _revealed = <int>{};
  bool _listView = false;

  @override
  void initState() {
    super.initState();
    _mode = currentSettings?.periodicViewMode ?? PeriodicViewMode.category;
    _searchController.addListener(_onSearchChanged);
    currentSettings?.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    currentSettings?.removeListener(_onSettingsChanged);
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  void _onSettingsChanged() {
    final mode = currentSettings?.periodicViewMode;
    if (mode != null && mode != _mode && mounted) {
      setState(() => _mode = mode);
    }
  }

  void _setMode(PeriodicViewMode mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      // 分类筛选只在分类着色下提供，离开分类模式时清掉，避免在其他模式下隐形过滤
      if (mode != PeriodicViewMode.category) _categoryFilter = null;
    });
    currentSettings?.setPeriodicViewMode(mode);
  }

  void _selectCategory(ElementCategory? category) {
    setState(
      () => _categoryFilter = _categoryFilter == category ? null : category,
    );
  }

  void _toggleQuiz() {
    setState(() {
      _quizMode = !_quizMode;
      _revealed.clear();
      if (_quizMode) _listView = false;
    });
  }

  void _setQuizHide(QuizHideMode hide) {
    if (hide == _quizHide) return;
    setState(() {
      _quizHide = hide;
      _revealed.clear();
    });
  }

  void _resetQuiz() {
    setState(_revealed.clear);
  }

  void _onElementTap(Element element, {required bool wide}) {
    if (_quizMode && !_revealed.contains(element.number)) {
      setState(() {
        _revealed.add(element.number);
        _selectedNumber = element.number;
      });
      return;
    }
    setState(() => _selectedNumber = element.number);
    if (!wide) _showDetailSheet(element);
  }

  Future<void> _showDetailSheet(Element element) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.68,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(color: AppColors.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 6, 2),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        t.elementDetailTitle,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      tooltip: t.close,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              Container(
                height: 1,
                color: AppColors.outline.withValues(alpha: 0.6),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  child: ElementDetailContent(
                    element: element,
                    mode: _mode,
                    temperature: _temperature,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();
    final matched = filterElements(query: query, category: _categoryFilter);
    final selected = elementByNumber(_selectedNumber) ?? kElements.first;
    final hasFilter = query.isNotEmpty || _categoryFilter != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideLayoutMinWidth;
        return Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 272,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 8, 24),
                            child:
                                _quizMode &&
                                    !_revealed.contains(selected.number)
                                ? _QuizHiddenPanel(number: selected.number)
                                : ElementDetailContent(
                                    element: selected,
                                    mode: _mode,
                                    temperature: _temperature,
                                  ),
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: AppColors.outline.withValues(alpha: 0.6),
                        ),
                        Expanded(
                          child: _buildMainScroll(
                            context,
                            wide: true,
                            matched: matched,
                            query: query,
                            hasFilter: hasFilter,
                          ),
                        ),
                      ],
                    )
                  : _buildMainScroll(
                      context,
                      wide: false,
                      matched: matched,
                      query: query,
                      hasFilter: hasFilter,
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 4),
      child: Row(
        children: [
          Icon(Icons.science_rounded, size: 19, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            t.periodicTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              t.periodicSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
            ),
          ),
          if (!_quizMode) ...[
            _HeaderAction(
              key: const Key('periodic-toggle-view'),
              icon: _listView
                  ? Icons.grid_view_rounded
                  : Icons.view_list_rounded,
              tooltip: _listView ? t.viewTable : t.viewList,
              onPressed: () => setState(() => _listView = !_listView),
            ),
            const SizedBox(width: 4),
          ],
          _HeaderAction(
            key: const Key('periodic-toggle-quiz'),
            icon: Icons.school_rounded,
            tooltip: t.quizToggle,
            active: _quizMode,
            onPressed: _toggleQuiz,
          ),
          const SizedBox(width: 4),
          _HeaderAction(
            key: const Key('periodic-export'),
            icon: Icons.image_outlined,
            tooltip: t.exportImage,
            onPressed: () => showPeriodicExportDialog(
              context,
              mode: _mode,
              temperature: _temperature,
              quizHide: _quizMode ? _quizHide : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainScroll(
    BuildContext context, {
    required bool wide,
    required List<Element> matched,
    required String query,
    required bool hasFilter,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, wide ? 24 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchField(query, matched),
          const SizedBox(height: 10),
          _buildModeChips(),
          const SizedBox(height: 10),
          ..._buildModeControls(),
          if (_quizMode) ...[const SizedBox(height: 10), _buildQuizBar()],
          const SizedBox(height: 12),
          if (_listView && !_quizMode)
            _buildListView(context, matched, wide: wide)
          else
            _buildGridView(context, matched, query: query, wide: wide),
        ],
      ),
    );
  }

  Widget _buildSearchField(String query, List<Element> matched) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('periodic-search'),
          controller: _searchController,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            isDense: true,
            hintText: t.searchHint,
            hintStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 36,
              minHeight: 36,
            ),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    onPressed: _searchController.clear,
                    icon: const Icon(Icons.close_rounded, size: 16),
                    tooltip: t.clear,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
        if (query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              matched.isEmpty ? t.searchEmpty : t.searchCount(matched.length),
              style: TextStyle(
                color: matched.isEmpty
                    ? AppColors.error
                    : AppColors.textSecondary,
                fontSize: 10.5,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildModeChips() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final mode in PeriodicViewMode.values)
          _PillChip(
            key: Key('periodic-mode-${mode.name}'),
            label: t.periodicModeLabel(mode),
            selected: _mode == mode,
            onTap: () => _setMode(mode),
          ),
      ],
    );
  }

  List<Widget> _buildModeControls() {
    switch (_mode) {
      case PeriodicViewMode.category:
        return [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _PillChip(
                key: const Key('periodic-filter-all'),
                label: t.filterAll,
                selected: _categoryFilter == null,
                onTap: () => _selectCategory(null),
              ),
              for (final category in ElementCategory.values)
                _PillChip(
                  key: Key('periodic-filter-${category.key}'),
                  label: category.labelZh,
                  dotColor: category.color,
                  selected: _categoryFilter == category,
                  onTap: () => _selectCategory(category),
                ),
            ],
          ),
        ];
      case PeriodicViewMode.temperature:
        final counts = stateCountsAt(_temperature);
        return [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.thermostat_rounded,
                      size: 15,
                      color: readableAccent(
                        elementStateColor(
                          elementByNumber(_selectedNumber)
                                  ?.stateAt(_temperature) ??
                              ElementState.unknown,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      t.temperatureLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14,
                          ),
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 7,
                          ),
                        ),
                        child: Slider(
                          key: const Key('periodic-temperature'),
                          value: _temperature.clamp(-273, 6000),
                          min: -273,
                          max: 6000,
                          onChanged: (value) =>
                              setState(() => _temperature = value),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 58,
                      child: Text(
                        t.temperatureValue(_temperature.round()),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    for (final state in ElementState.values)
                      _LegendItem(
                        color: elementStateColor(state),
                        label: '${stateLabel(state)} ${counts[state] ?? 0}',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ];
      case PeriodicViewMode.atomicRadius:
      case PeriodicViewMode.electronegativity:
      case PeriodicViewMode.ionizationEnergy:
        return [_GradientLegend(mode: _mode)];
    }
  }

  Widget _buildQuizBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.school_rounded, size: 15, color: AppColors.tertiary),
              const SizedBox(width: 6),
              Text(
                t.quizProgress(_revealed.length, kElements.length),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton(
                key: const Key('quiz-reset'),
                onPressed: _resetQuiz,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(fontSize: 10.5),
                ),
                child: Text(t.quizReset),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _PillChip(
                key: const Key('quiz-hide-both'),
                label: t.quizHideBoth,
                selected: _quizHide == QuizHideMode.both,
                onTap: () => _setQuizHide(QuizHideMode.both),
              ),
              _PillChip(
                key: const Key('quiz-hide-symbol'),
                label: t.quizHideSymbol,
                selected: _quizHide == QuizHideMode.symbol,
                onTap: () => _setQuizHide(QuizHideMode.symbol),
              ),
              _PillChip(
                key: const Key('quiz-hide-name'),
                label: t.quizHideName,
                selected: _quizHide == QuizHideMode.name,
                onTap: () => _setQuizHide(QuizHideMode.name),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            t.quizRevealHint,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(
    BuildContext context,
    List<Element> matched, {
    required String query,
    required bool wide,
  }) {
    if (query.isNotEmpty && matched.isEmpty) {
      return _EmptyResultBox();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outline),
            ),
            child: PeriodicGrid(
              mode: _mode,
              temperature: _temperature,
              selectedNumber: _selectedNumber,
              searchQuery: query,
              categoryFilter: _categoryFilter,
              onElementTap: (element) => _onElementTap(element, wide: wide),
              quizMode: _quizMode,
              quizHide: _quizHide,
              quizRevealed: _revealed,
            ),
          ),
        ),
        if (!wide)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.swipe_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  t.gridScrollHint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildListView(
    BuildContext context,
    List<Element> matched, {
    required bool wide,
  }) {
    if (matched.isEmpty) return _EmptyResultBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final element in matched)
          _ElementListRow(
            key: Key('element-list-${element.number}'),
            element: element,
            mode: _mode,
            temperature: _temperature,
            onTap: () => _onElementTap(element, wide: wide),
          ),
      ],
    );
  }
}

/// 宽屏详情面板在默写模式下隐藏未揭开元素的详情。
class _QuizHiddenPanel extends StatelessWidget {
  const _QuizHiddenPanel({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Icon(
            Icons.visibility_off_outlined,
            size: 28,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            t.quizRevealHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '#$number',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _EmptyResultBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 30, color: AppColors.outline),
          const SizedBox(height: 10),
          Text(
            t.searchEmpty,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        style: IconButton.styleFrom(
          backgroundColor: active
              ? AppColors.primary.withValues(alpha: 0.18)
              : AppColors.surfaceHigh,
          foregroundColor: active ? AppColors.primary : AppColors.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: const Size(34, 34),
          maximumSize: const Size(34, 34),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final active = AppColors.primary;
    return Material(
      color: selected ? active.withValues(alpha: 0.16) : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? active.withValues(alpha: 0.55) : AppColors.outline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color: selected ? active : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final accent = readableAccent(color);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: accent, fontSize: 10.5)),
      ],
    );
  }
}

class _GradientLegend extends StatelessWidget {
  const _GradientLegend({required this.mode});

  final PeriodicViewMode mode;

  @override
  Widget build(BuildContext context) {
    final scale = periodicScaleOf(mode)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              t.periodicModeLabel(mode),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${scale.lowLabel} ~ ${scale.highLabel}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(colors: [scale.low, scale.high]),
          ),
        ),
      ],
    );
  }
}

class _ElementListRow extends StatelessWidget {
  const _ElementListRow({
    super.key,
    required this.element,
    required this.mode,
    required this.temperature,
    required this.onTap,
  });

  final Element element;
  final PeriodicViewMode mode;
  final double temperature;
  final VoidCallback onTap;

  String _modeValue() {
    switch (mode) {
      case PeriodicViewMode.category:
        return element.category.labelZh;
      case PeriodicViewMode.temperature:
        return stateLabel(element.stateAt(temperature));
      case PeriodicViewMode.atomicRadius:
        return element.atomicRadius;
      case PeriodicViewMode.electronegativity:
        return element.electronegativity;
      case PeriodicViewMode.ionizationEnergy:
        return element.ionizationEnergy;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = periodicColorOf(element, mode, temperature);
    final accent = readableAccent(color);
    final isDark = AppColors.active.isDark;
    final radius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(
                      color.withValues(alpha: isDark ? 0.24 : 0.14),
                      AppColors.surface,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.45)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    element.symbol,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              element.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              element.nameEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '#${element.number} · ${element.category.labelZh}',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _modeValue(),
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      element.mass,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
