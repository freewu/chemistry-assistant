import '../../data/element_descriptions_en.dart';
import '../../data/elements.dart';
import '../../l10n/app_i18n.dart';

/// 物态对应的名称。
String stateLabel(ElementState state) => switch (state) {
  ElementState.solid => t.stateSolid,
  ElementState.liquid => t.stateLiquid,
  ElementState.gas => t.stateGas,
  ElementState.unknown => t.stateUnknown,
};

/// 元素分类对应的名称。
String categoryLabel(ElementCategory category) =>
    appLanguage == AppLanguage.en ? category.labelEn : category.labelZh;

/// 元素在当前界面语言下的名称。
String elementName(Element element) =>
    appLanguage == AppLanguage.en ? element.nameEn : element.name;

/// 元素在当前界面语言下的第二名称（名称下方的副标题）。
String elementSecondaryName(Element element) =>
    appLanguage == AppLanguage.en ? element.name : element.nameEn;

/// 周期的完整写法：第 1 周期 / Period 1。
String periodLabel(int period) =>
    appLanguage == AppLanguage.en ? 'Period $period' : '第 $period 周期';

/// 族的完整写法：第 1 族 / Group 1。
String groupLabel(int group) =>
    appLanguage == AppLanguage.en ? 'Group $group' : '第 $group 族';

/// 元素简介的当前语言版本。
String elementDescription(Element element) {
  if (appLanguage == AppLanguage.en) {
    return kElementDescriptionsEn[element.number] ?? '';
  }
  return element.description;
}

const Map<String, String> _crystalStructureEn = <String, String>{
  '未知': 'Unknown',
  'bcc体心立方': 'BCC (body-centered cubic)',
  'bcc体心立方(α-Fe)': 'BCC (α-Fe)',
  'fcc面心立方': 'FCC (face-centered cubic)',
  'hcp密排六方': 'HCP (hexagonal close-packed)',
  '三方': 'Trigonal',
  '六方': 'Hexagonal',
  '六方(石墨)/fcc(金刚石)': 'Hexagonal (graphite) / FCC (diamond)',
  '单斜': 'Monoclinic',
  '四方': 'Tetragonal',
  '复杂立方(α-Mn)': 'Complex cubic (α-Mn)',
  '正交': 'Orthorhombic',
  '金刚石立方': 'Diamond cubic',
  '金刚石立方(β-Sn)/体心四方(α-Sn)': 'Diamond cubic (β-Sn) / BCC tetragonal (α-Sn)',
};

final RegExp _yearSuffix = RegExp(r'^(\d+)年$');

/// 把元素属性里的中文数据值（未知、晶体结构、发现年份）切换成英文。
String localizedPropertyValue(String value) {
  if (appLanguage != AppLanguage.en) return value;
  if (value == '未知' || value == '无') {
    return value == '无' ? 'None' : 'Unknown';
  }
  final crystal = _crystalStructureEn[value];
  if (crystal != null) return crystal;
  final yearMatch = _yearSuffix.firstMatch(value);
  if (yearMatch != null) return yearMatch.group(1)!;
  if (value == '古代') return 'Ancient';
  if (value == '古代(815年确认)') return 'Ancient (identified 815)';
  return value;
}
