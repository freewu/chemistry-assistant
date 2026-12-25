import 'package:flutter/material.dart' hide Element;

import '../../data/elements.dart';
import '../../l10n/app_i18n.dart';
import '../../theme/app_theme.dart';
import 'periodic_logic.dart';
import 'periodic_strings.dart';

/// 周期表格子的固定尺寸与间距。
const double kElementTileWidth = 52;
const double kElementTileHeight = 56;
const double kElementTileGap = 4;
const double kPeriodLabelWidth = 22;

/// 完整周期表网格的宽度。
double periodicGridWidth({double tileWidth = kElementTileWidth}) =>
    kPeriodLabelWidth + kElementTileGap + 18 * tileWidth + 17 * kElementTileGap;

/// 单个元素格子：周期表网格、列表与导出图片共用。
class ElementTile extends StatelessWidget {
  const ElementTile({
    super.key,
    required this.element,
    required this.color,
    this.width = kElementTileWidth,
    this.height = kElementTileHeight,
    this.selected = false,
    this.highlighted = false,
    this.dimmed = false,
    this.hideSymbol = false,
    this.hideName = false,
    this.onTap,
  });

  final Element element;

  /// 当前着色模式下的主题色。
  final Color color;

  final double width;
  final double height;

  /// 是否为详情面板当前选中的元素。
  final bool selected;

  /// 搜索命中时用琥珀色高亮。
  final bool highlighted;

  /// 被搜索 / 分类筛选排除时降低透明度。
  final bool dimmed;

  /// 默写模式下是否隐藏符号 / 中文名称。
  final bool hideSymbol;
  final bool hideName;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.active.isDark;
    final radius = BorderRadius.circular(7);
    final fullyHidden = hideSymbol && hideName;

    final Color background;
    final Color border;
    final Color symbolColor;
    final Color metaColor;
    if (highlighted) {
      background = const Color(0xFFFBBF24);
      border = const Color(0xFFF59E0B);
      symbolColor = const Color(0xFF1F2937);
      metaColor = const Color(0xFF374151);
    } else if (fullyHidden) {
      background = AppColors.surfaceHigh;
      border = AppColors.outline;
      symbolColor = AppColors.textSecondary;
      metaColor = AppColors.textSecondary;
    } else {
      background = Color.alphaBlend(
        color.withValues(alpha: isDark ? 0.24 : 0.14),
        AppColors.surface,
      );
      border = color.withValues(alpha: isDark ? 0.55 : 0.5);
      symbolColor = AppColors.textPrimary;
      metaColor = AppColors.textSecondary;
    }

    final symbolText = hideSymbol ? '__' : element.symbol;
    final nameText = hideName ? '' : elementName(element);

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${element.number}',
                style: TextStyle(
                  color: metaColor,
                  fontSize: 7.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  element.mass,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  textAlign: TextAlign.right,
                  style: TextStyle(color: metaColor, fontSize: 7, height: 1),
                ),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  symbolText,
                  maxLines: 1,
                  style: TextStyle(
                    color: symbolColor,
                    fontSize: hideSymbol ? 13 : 17,
                    height: 1.05,
                    fontWeight: FontWeight.w700,
                    letterSpacing: hideSymbol ? 0.5 : 0,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 11,
            child: Center(
              child: Text(
                nameText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: metaColor,
                  fontSize: appLanguage == AppLanguage.en ? 8.5 : 10,
                  height: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final decorated = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
        border: Border.all(
          color: selected ? AppColors.primary : border,
          width: selected ? 2 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.32),
                  blurRadius: 8,
                  spreadRadius: 0.5,
                ),
              ]
            : null,
      ),
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: onTap, child: content),
            ),
    );

    final withInteraction = Semantics(
      button: onTap != null,
      selected: selected,
      label: hideSymbol && hideName
          ? (appLanguage == AppLanguage.en
                ? 'Element ${element.number}'
                : '元素 ${element.number}')
          : '${element.number} ${element.symbol} ${elementName(element)}',
      child: decorated,
    );

    if (dimmed && !selected) {
      return Opacity(opacity: 0.26, child: withInteraction);
    }
    return withInteraction;
  }
}

/// 完整的元素周期表网格：主表 7 行 + 镧系 / 锕系两行。
class PeriodicGrid extends StatelessWidget {
  const PeriodicGrid({
    super.key,
    required this.mode,
    required this.temperature,
    this.tileWidth = kElementTileWidth,
    this.tileHeight = kElementTileHeight,
    this.selectedNumber,
    this.searchQuery = '',
    this.categoryFilter,
    this.onElementTap,
    this.quizMode = false,
    this.quizHide = QuizHideMode.both,
    this.quizRevealed = const <int>{},
  });

  final PeriodicViewMode mode;

  /// 温度物态模式下的当前温度（°C）。
  final double temperature;

  final double tileWidth;
  final double tileHeight;

  /// 当前选中的原子序数；导出图片时传 null。
  final int? selectedNumber;

  final String searchQuery;
  final ElementCategory? categoryFilter;
  final ValueChanged<Element>? onElementTap;

  final bool quizMode;
  final QuizHideMode quizHide;
  final Set<int> quizRevealed;

  Widget _tile(int number) {
    final element = elementByNumber(number);
    if (element == null) return const SizedBox.shrink();
    final query = searchQuery.trim();
    final hasQuery = query.isNotEmpty;
    final hasFilter = hasQuery || categoryFilter != null;
    final matches = elementMatchesFilters(element, query, categoryFilter);
    final revealed = !quizMode || quizRevealed.contains(number);
    final hideSymbol = quizMode && !revealed && quizHidesSymbol(quizHide);
    final hideName = quizMode && !revealed && quizHidesName(quizHide);
    return ElementTile(
      key: Key('element-tile-$number'),
      element: element,
      color: periodicColorOf(element, mode, temperature),
      width: tileWidth,
      height: tileHeight,
      selected: selectedNumber == number,
      highlighted: hasQuery && matches,
      dimmed: hasFilter && !matches,
      hideSymbol: hideSymbol,
      hideName: hideName,
      onTap: onElementTap == null ? null : () => onElementTap!(element),
    );
  }

  Widget _emptyCell() => SizedBox(width: tileWidth, height: tileHeight);

  Widget _rangeCell(String label, {ElementCategory? category}) {
    final color = category?.color;
    return Container(
      width: tileWidth,
      height: tileHeight,
      decoration: BoxDecoration(
        color: color == null
            ? AppColors.surfaceHigh
            : Color.alphaBlend(
                color.withValues(alpha: AppColors.active.isDark ? 0.16 : 0.1),
                AppColors.surface,
              ),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: color == null
              ? AppColors.outline
              : color.withValues(alpha: 0.45),
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              color: color ?? AppColors.textSecondary,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _periodLabel(String text) => SizedBox(
    width: kPeriodLabelWidth,
    height: tileHeight,
    child: Center(
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );

  Widget _row({required Widget label, required List<Widget> cells}) {
    final children = <Widget>[
      label,
      const SizedBox(width: kElementTileGap),
      for (var i = 0; i < cells.length; i++) ...[
        if (i > 0) const SizedBox(width: kElementTileGap),
        cells[i],
      ],
    ];
    return Row(mainAxisSize: MainAxisSize.min, children: children);
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      // 族编号表头
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: kPeriodLabelWidth),
          const SizedBox(width: kElementTileGap),
          for (var i = 0; i < 18; i++) ...[
            if (i > 0) const SizedBox(width: kElementTileGap),
            SizedBox(
              width: tileWidth,
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 4),
    ];

    for (var rowIndex = 0; rowIndex < kPeriodicRows.length; rowIndex++) {
      final period = rowIndex + 1;
      final row = kPeriodicRows[rowIndex];
      if (rowIndex > 0) rows.add(const SizedBox(height: kElementTileGap));
      final cells = <Widget>[];
      for (var col = 0; col < 18; col++) {
        final number = row[col];
        if (number > 0) {
          cells.add(_tile(number));
        } else if (col == 2 && period == 6) {
          cells.add(
            _rangeCell(t.lanthanideRange, category: ElementCategory.lanthanide),
          );
        } else if (col == 2 && period == 7) {
          cells.add(
            _rangeCell(t.actinideRange, category: ElementCategory.actinide),
          );
        } else {
          cells.add(_emptyCell());
        }
      }
      rows.add(_row(label: _periodLabel('$period'), cells: cells));
    }

    rows.add(const SizedBox(height: 10));

    void addFBlockRow(
      List<int> numbers,
      String range,
      ElementCategory category,
    ) {
      final cells = <Widget>[
        _emptyCell(),
        _emptyCell(),
        _rangeCell(range, category: category),
        for (final number in numbers) _tile(number),
      ];
      rows.add(_row(label: _periodLabel(''), cells: cells));
    }

    addFBlockRow(kLanthanideRow, t.lanthanideRange, ElementCategory.lanthanide);
    rows.add(const SizedBox(height: kElementTileGap));
    addFBlockRow(kActinideRow, t.actinideRange, ElementCategory.actinide);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }
}
