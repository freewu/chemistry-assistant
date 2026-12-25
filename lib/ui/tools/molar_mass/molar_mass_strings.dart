import '../../../l10n/app_i18n.dart';

/// 摩尔质量计算页的界面文案。
class MolarMassStrings {
  MolarMassStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  String get title => _l('摩尔质量计算', 'Molar Mass Calculator');
  String get sectionInput => _l('输入化学式', 'Enter formula');
  String get formulaLabel => _l('化学式', 'Chemical formula');
  String get formulaHint =>
      _l('例如 H2O、Ca(OH)2、CuSO4·5H2O', 'e.g. H2O, Ca(OH)2, CuSO4·5H2O');
  String get examplesLabel => _l('常见化学式', 'Common formulas');
  String get sectionResult => _l('计算结果', 'Result');
  String get emptyHint =>
      _l('输入化学式后自动计算摩尔质量', 'Enter a formula to calculate molar mass');
  String get molarMassLabel => _l('摩尔质量', 'Molar mass');
  String get relativeMassCaption => _l(
    '数值上等于相对分子质量（式量）',
    'Numerically equal to relative molecular mass (formula mass)',
  );
  String totalAtoms(int count) => _l('共 $count 个原子', '$count atoms in total');
  String get compositionTitle => _l('元素组成', 'Element composition');
  String get massLabel => _l('质量', 'Mass');
  String get note => _l(
    '支持括号嵌套（如 Ca(OH)2、Fe3[Fe(CN)6]2）与结晶水（如 CuSO4·5H2O）；相对原子质量取常见值，放射性元素取最稳定同位素的质量数。',
    'Supports nested brackets (e.g. Ca(OH)2, Fe3[Fe(CN)6]2) and hydrates (e.g. CuSO4·5H2O). Common atomic masses are used; for radioactive elements the mass number of the most stable isotope is used.',
  );
}

MolarMassStrings get molarMassStrings => MolarMassStrings(appLanguage);
