/// 化学方程式配平页的界面文案。
class EquationStrings {
  const EquationStrings();

  String get title => '化学方程式配平';
  String get sectionInput => '输入化学方程式';
  String get equationLabel => '化学方程式';
  String get equationHint => '例如 H2 + O2 -> H2O';
  String get examplesLabel => '示例';
  String get sectionResult => '配平结果';
  String get emptyHint => '输入化学方程式后自动配平';
  String get balancedEquationLabel => '配平后的方程式';
  String get copyEquation => '复制方程式';
  String get coefficientTitle => '各物质系数';
  String get conservationTitle => '原子守恒校验';
  String get reactantLabel => '反应物';
  String get productLabel => '生成物';
  String coefficient(int value) => '系数 $value';
  String get note => '系数为 1 时省略不写；输入时可以带系数，配平时会忽略后重新计算。支持用 ->、→ 或 = 连接两侧。';
  String get missingArrow => '缺少反应箭头：请用 →、-> 或 = 连接反应物与生成物';
  String get emptySide => '箭头两侧都需要写物质';
  String emptySpecies(String detail) => '「$detail」附近有多余的加号或缺少化学式';
  String duplicateSpecies(String detail) => '「$detail」在方程式中重复出现，请检查是否写重了';
  String get noSolution => '这些物质无法配平，请检查反应物和生成物是否写对（原子不守恒）';
  String get multipleSolutions => '该方程式有多种配平方式（例如同时生成 CO 和 CO2），请补充条件或分开书写';
}

const EquationStrings equationStrings = EquationStrings();
