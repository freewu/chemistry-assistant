import 'package:flutter/material.dart' hide Element;

import '../../data/elements.dart';
import '../../theme/app_theme.dart';

/// 指标缺失时的中性颜色。
const Color kPeriodicUnknownColor = Color(0xFF6B7280);

/// 渐变着色模式的色标定义。
@immutable
class PeriodicScale {
  const PeriodicScale({
    required this.min,
    required this.max,
    required this.low,
    required this.high,
    required this.lowLabel,
    required this.highLabel,
  });

  final double min;
  final double max;
  final Color low;
  final Color high;
  final String lowLabel;
  final String highLabel;

  /// 归一化数值到 0~1。
  double normalize(double value) =>
      ((value - min) / (max - min)).clamp(0.0, 1.0);

  /// 数值对应的渐变颜色。
  Color colorAt(double t) => Color.lerp(low, high, t.clamp(0.0, 1.0))!;
}

/// 各着色模式对应的色标；分类 / 温度模式没有连续色标，返回 null。
PeriodicScale? periodicScaleOf(PeriodicViewMode mode) => switch (mode) {
  PeriodicViewMode.atomicRadius => const PeriodicScale(
    min: 25,
    max: 300,
    low: Color(0xFF3B82F6),
    high: Color(0xFFEF4444),
    lowLabel: '25 pm',
    highLabel: '300 pm',
  ),
  PeriodicViewMode.electronegativity => const PeriodicScale(
    min: 0.7,
    max: 4.0,
    low: Color(0xFF22C55E),
    high: Color(0xFFA855F7),
    lowLabel: '0.7',
    highLabel: '4.0',
  ),
  PeriodicViewMode.ionizationEnergy => const PeriodicScale(
    min: 380,
    max: 2400,
    low: Color(0xFFFBBF24),
    high: Color(0xFF3B82F6),
    lowLabel: '380 kJ/mol',
    highLabel: '2400 kJ/mol',
  ),
  PeriodicViewMode.category || PeriodicViewMode.temperature => null,
};

/// 元素在连续指标模式下的数值；分类 / 温度模式返回 null。
double? periodicMetricValue(Element element, PeriodicViewMode mode) =>
    switch (mode) {
      PeriodicViewMode.atomicRadius => element.atomicRadiusPm,
      PeriodicViewMode.electronegativity => element.electronegativityValue,
      PeriodicViewMode.ionizationEnergy => element.ionizationEnergyValue,
      PeriodicViewMode.category || PeriodicViewMode.temperature => null,
    };

/// 在给定着色模式下，一个元素格子应使用的主题色。
Color periodicColorOf(
  Element element,
  PeriodicViewMode mode,
  double temperatureCelsius,
) {
  switch (mode) {
    case PeriodicViewMode.category:
      return element.category.color;
    case PeriodicViewMode.temperature:
      return elementStateColor(element.stateAt(temperatureCelsius));
    case PeriodicViewMode.atomicRadius:
    case PeriodicViewMode.electronegativity:
    case PeriodicViewMode.ionizationEnergy:
      final scale = periodicScaleOf(mode)!;
      final value = periodicMetricValue(element, mode);
      if (value == null) return kPeriodicUnknownColor;
      return scale.colorAt(scale.normalize(value));
  }
}

/// 让分类 / 物态颜色在浅色模式下也能作为文字颜色阅读。
Color readableAccent(Color color) {
  if (AppColors.active.isDark) return color;
  return Color.lerp(color, Colors.black, 0.32)!;
}

/// 元素是否匹配搜索词：支持符号、中文名、英文名与原子序数。
bool elementMatchesQuery(Element element, String query) {
  final raw = query.trim();
  if (raw.isEmpty) return true;
  final lower = raw.toLowerCase();
  return element.symbol.toLowerCase().contains(lower) ||
      element.name.contains(raw) ||
      element.nameEn.toLowerCase().contains(lower) ||
      element.number.toString() == lower;
}

/// 元素是否同时满足搜索词与分类筛选。
bool elementMatchesFilters(
  Element element,
  String query,
  ElementCategory? category,
) {
  if (category != null && element.category != category) return false;
  return elementMatchesQuery(element, query);
}

/// 按当前搜索词与分类筛选出的元素列表（保持原子序数顺序）。
List<Element> filterElements({String query = '', ElementCategory? category}) {
  return <Element>[
    for (final element in kElements)
      if (elementMatchesFilters(element, query, category)) element,
  ];
}

/// 给定温度下各物态的元素数量。
Map<ElementState, int> stateCountsAt(double temperatureCelsius) {
  final counts = <ElementState, int>{
    for (final state in ElementState.values) state: 0,
  };
  for (final element in kElements) {
    final state = element.stateAt(temperatureCelsius);
    counts[state] = counts[state]! + 1;
  }
  return counts;
}

/// 默写模式隐藏内容的方式。
enum QuizHideMode { both, symbol, name }

/// 是否隐藏元素符号。
bool quizHidesSymbol(QuizHideMode mode) =>
    mode == QuizHideMode.both || mode == QuizHideMode.symbol;

/// 是否隐藏元素中文名称。
bool quizHidesName(QuizHideMode mode) =>
    mode == QuizHideMode.both || mode == QuizHideMode.name;
