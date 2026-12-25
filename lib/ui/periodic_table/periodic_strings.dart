import '../../data/elements.dart';
import '../../l10n/app_strings.dart';

/// 物态对应的中文名称。
String stateLabel(ElementState state) => switch (state) {
  ElementState.solid => t.stateSolid,
  ElementState.liquid => t.stateLiquid,
  ElementState.gas => t.stateGas,
  ElementState.unknown => t.stateUnknown,
};

/// 元素分类对应的中文名称。
String categoryLabel(ElementCategory category) => category.labelZh;
