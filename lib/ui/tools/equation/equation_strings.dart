import '../../../l10n/app_i18n.dart';

/// 化学方程式配平页的界面文案。
class EquationStrings {
  EquationStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  String get title => _l('化学方程式配平', 'Equation Balancer');
  String get sectionInput => _l('输入化学方程式', 'Enter equation');
  String get equationLabel => _l('化学方程式', 'Chemical equation');
  String get equationHint => _l('例如 H2 + O2 -> H2O', 'e.g. H2 + O2 -> H2O');
  String get examplesLabel => _l('示例', 'Examples');
  String get sectionResult => _l('配平结果', 'Result');
  String get emptyHint => _l('输入化学方程式后自动配平', 'Enter an equation to balance it');
  String get balancedEquationLabel => _l('配平后的方程式', 'Balanced equation');
  String get copyEquation => _l('复制方程式', 'Copy equation');
  String get coefficientTitle => _l('各物质系数', 'Coefficients');
  String get conservationTitle => _l('原子守恒校验', 'Atom balance check');
  String get reactantLabel => _l('反应物', 'Reactants');
  String get productLabel => _l('生成物', 'Products');
  String coefficient(int value) => _l('系数 $value', 'Coefficient $value');
  String get note => _l(
    '系数为 1 时省略不写；输入时可以带系数，配平时会忽略后重新计算。支持用 ->、→ 或 = 连接两侧。',
    'A coefficient of 1 is left out. You may include coefficients in the input; they are ignored and recalculated. Separate the two sides with ->, → or =.',
  );
  String get missingArrow => _l(
    '缺少反应箭头：请用 →、-> 或 = 连接反应物与生成物',
    'Missing arrow: connect reactants and products with →, -> or =',
  );
  String get emptySide =>
      _l('箭头两侧都需要写物质', 'Both sides of the arrow need at least one species');
  String emptySpecies(String detail) {
    if (_en) {
      if (detail == '反应物') {
        return 'The reactant side has an extra plus sign or a missing formula';
      }
      if (detail == '生成物') {
        return 'The product side has an extra plus sign or a missing formula';
      }
    }
    return _l(
      '「$detail」附近有多余的加号或缺少化学式',
      'Extra plus sign or missing formula near "$detail"',
    );
  }

  String duplicateSpecies(String detail) => _l(
    '「$detail」在方程式中重复出现，请检查是否写重了',
    '"$detail" appears more than once; please check for duplicates',
  );
  String get noSolution => _l(
    '这些物质无法配平，请检查反应物和生成物是否写对（原子不守恒）',
    'These species cannot be balanced; check the reactants and products (atoms do not conserve)',
  );
  String get multipleSolutions => _l(
    '该方程式有多种配平方式（例如同时生成 CO 和 CO2），请补充条件或分开书写',
    'This equation has multiple balanced solutions (e.g. forming both CO and CO2); add more conditions or split it into separate equations',
  );
}

EquationStrings get equationStrings => EquationStrings(appLanguage);
