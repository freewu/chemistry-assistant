import '../../../core/formula.dart';

/// 把化学式解析异常转成面向用户的中文提示。
String formulaErrorText(FormulaException error) {
  switch (error.error) {
    case FormulaError.empty:
      return '请输入化学式，例如 H2O 或 CuSO4·5H2O';
    case FormulaError.invalidCharacter:
      final position = error.position + 1;
      return '第 $position 个字符「${error.detail ?? ''}」无法识别，请输入元素符号、括号、数字或结晶水点号 ·';
    case FormulaError.unknownElement:
      return '未找到元素符号「${error.detail ?? ''}」，请检查大小写是否正确';
    case FormulaError.unbalancedParenthesis:
      return error.detail == '空括号' ? '括号内不能为空' : '括号不匹配，请检查左右括号是否成对';
    case FormulaError.invalidCount:
      return '原子个数必须是大于 0 的整数';
    case FormulaError.leadingCoefficient:
      return '化学式最前面不需要写系数，请去掉开头的数字';
    case FormulaError.emptySegment:
      return '结晶水点号的两侧都需要有化学式，例如 CuSO4·5H2O';
    case FormulaError.trailingNumber:
      return '数字前面缺少元素符号或右括号';
  }
}
