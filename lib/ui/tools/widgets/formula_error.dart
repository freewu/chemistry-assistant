import '../../../core/formula.dart';
import '../../../l10n/app_i18n.dart';

/// 把化学式解析异常转成面向用户的提示（随界面语言切换）。
String formulaErrorText(FormulaException error) {
  final en = appLanguage == AppLanguage.en;
  switch (error.error) {
    case FormulaError.empty:
      return en
          ? 'Enter a chemical formula, e.g. H2O or CuSO4·5H2O'
          : '请输入化学式，例如 H2O 或 CuSO4·5H2O';
    case FormulaError.invalidCharacter:
      final position = error.position + 1;
      return en
          ? 'Character $position "${error.detail ?? ''}" is not recognized. Use element symbols, brackets, digits or the hydrate dot ·'
          : '第 $position 个字符「${error.detail ?? ''}」无法识别，请输入元素符号、括号、数字或结晶水点号 ·';
    case FormulaError.unknownElement:
      return en
          ? 'Unknown element symbol "${error.detail ?? ''}"; check the capitalization'
          : '未找到元素符号「${error.detail ?? ''}」，请检查大小写是否正确';
    case FormulaError.unbalancedParenthesis:
      if (en) {
        return error.detail == '空括号'
            ? 'Brackets cannot be empty'
            : 'Unbalanced brackets; check that every bracket has a match';
      }
      return error.detail == '空括号' ? '括号内不能为空' : '括号不匹配，请检查左右括号是否成对';
    case FormulaError.invalidCount:
      return en
          ? 'Atom counts must be integers greater than 0'
          : '原子个数必须是大于 0 的整数';
    case FormulaError.leadingCoefficient:
      return en
          ? 'Do not put a coefficient at the start of a formula; remove the leading number'
          : '化学式最前面不需要写系数，请去掉开头的数字';
    case FormulaError.emptySegment:
      return en
          ? 'Both sides of the hydrate dot · need a formula, e.g. CuSO4·5H2O'
          : '结晶水点号的两侧都需要有化学式，例如 CuSO4·5H2O';
    case FormulaError.trailingNumber:
      return en
          ? 'A number is missing an element symbol or closing bracket before it'
          : '数字前面缺少元素符号或右括号';
  }
}
