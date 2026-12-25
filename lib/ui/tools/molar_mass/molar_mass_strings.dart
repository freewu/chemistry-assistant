/// 摩尔质量计算页的界面文案。
class MolarMassStrings {
  const MolarMassStrings();

  String get title => '摩尔质量计算';
  String get sectionInput => '输入化学式';
  String get formulaLabel => '化学式';
  String get formulaHint => '例如 H2O、Ca(OH)2、CuSO4·5H2O';
  String get examplesLabel => '常见化学式';
  String get sectionResult => '计算结果';
  String get emptyHint => '输入化学式后自动计算摩尔质量';
  String get molarMassLabel => '摩尔质量';
  String get relativeMassCaption => '数值上等于相对分子质量（式量）';
  String totalAtoms(int count) => '共 $count 个原子';
  String get compositionTitle => '元素组成';
  String get massLabel => '质量';
  String get note =>
      '支持括号嵌套（如 Ca(OH)2、Fe3[Fe(CN)6]2）与结晶水（如 CuSO4·5H2O）；相对原子质量取常见值，放射性元素取最稳定同位素的质量数。';
}

const MolarMassStrings molarMassStrings = MolarMassStrings();
