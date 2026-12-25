/// 化学式解析与摩尔质量计算，纯逻辑，不依赖 Flutter。
library;

import '../data/elements.dart';

/// 化学式解析错误类型。
enum FormulaError {
  /// 没有输入化学式。
  empty,

  /// 出现无法识别的字符（如 `@`）。
  invalidCharacter,

  /// 元素符号不存在（如 `Xx`）。
  unknownElement,

  /// 括号不匹配或括号内为空。
  unbalancedParenthesis,

  /// 元素符号后跟了非法的数字（如 `H0`）。
  invalidCount,

  /// 数字出现在不该出现的位置（如 `H2O2` 之外的开头系数）。
  leadingCoefficient,

  /// 结晶水点号两侧为空，或末尾多了一个点。
  emptySegment,

  /// 数字后面没有元素（如 `H2O2.` 或 `(H2O)3` 之外单独的数字）。
  trailingNumber,
}

/// 化学式解析异常，界面根据 [error] 给出中文提示。
class FormulaException implements Exception {
  const FormulaException(this.error, {this.position = 0, this.detail});

  final FormulaError error;

  /// 出错位置（在原字符串中的下标，从 0 开始），用于提示。
  final int position;

  /// 附加信息（如未知元素符号）。
  final String? detail;

  @override
  String toString() => 'FormulaException($error at $position: $detail)';
}

/// 解析后的化学式：元素符号 → 原子个数（保持首次出现顺序）。
class ParsedFormula {
  const ParsedFormula(this.atoms);

  final Map<String, int> atoms;

  int get totalAtoms => atoms.values.fold(0, (sum, count) => sum + count);

  /// 按元素符号查原子个数，不存在返回 0。
  int operator [](String symbol) => atoms[symbol] ?? 0;
}

/// 化学式中某一种元素的贡献。
class FormulaComponent {
  const FormulaComponent({
    required this.element,
    required this.count,
    required this.mass,
    required this.massPercent,
  });

  final Element element;
  final int count;

  /// 该元素在 1 mol 该物质中的质量（g/mol）。
  final double mass;

  /// 质量分数（0 ~ 100）。
  final double massPercent;
}

/// 摩尔质量计算结果。
class MolarMassResult {
  const MolarMassResult({
    required this.formula,
    required this.molarMass,
    required this.components,
  });

  final ParsedFormula formula;

  /// 摩尔质量（g/mol），数值上等于相对分子质量。
  final double molarMass;

  /// 各元素贡献，按质量分数从大到小排序。
  final List<FormulaComponent> components;

  int get totalAtoms => formula.totalAtoms;
}

/// 把全角字符、结晶水符号统一成解析器认识的形式。
String normalizeFormula(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    switch (rune) {
      case 0x3000: // 全角空格
      case 0x20:
      case 0x09:
      case 0x0A:
      case 0x0D:
        continue;
      case 0x00B7: // ·
      case 0x2022: // •
      case 0x22C5: // ⋅
      case 0x2219: // ∙
      case 0x002A: // *
      case 0xFF0E: // ．
      case 0x002E: // .
        buffer.write('.');
      case 0xFF08:
        buffer.write('(');
      case 0xFF09:
        buffer.write(')');
      case 0xFF3B:
        buffer.write('[');
      case 0xFF3D:
        buffer.write(']');
      default:
        if (rune >= 0xFF10 && rune <= 0xFF19) {
          // 全角数字 ０-９
          buffer.writeCharCode(rune - 0xFF10 + 0x30);
        } else {
          buffer.writeCharCode(rune);
        }
    }
  }
  return buffer.toString();
}

/// 解析化学式；语法错误时抛出 [FormulaException]。
///
/// 支持：
/// * 元素符号与下标：`H2O`、`C6H12O6`、`Fe2O3`；
/// * 括号与括号下标：`Ca(OH)2`、`Fe3[Fe(CN)6]2`；
/// * 结晶水与点号：`CuSO4·5H2O`、`Na2CO3·10H2O`；
/// * 全角括号 / 全角数字与空格会自动归一化。
ParsedFormula parseFormula(String input) {
  final source = normalizeFormula(input);
  if (source.isEmpty) {
    throw const FormulaException(FormulaError.empty);
  }

  final tokens = _FormulaParser(source);
  final atoms = <String, int>{};

  final segments = source.split('.');
  for (var i = 0; i < segments.length; i++) {
    final segment = segments[i];
    if (segment.isEmpty) {
      throw FormulaException(
        FormulaError.emptySegment,
        position: _segmentOffset(source, i),
      );
    }
    tokens.position = _segmentOffset(source, i);
    tokens.end = tokens.position + segment.length;
    var multiplier = 1;
    if (_isDigit(tokens.peek())) {
      if (i == 0) {
        throw FormulaException(
          FormulaError.leadingCoefficient,
          position: tokens.position,
        );
      }
      multiplier = tokens.readInt();
      if (multiplier <= 0) {
        throw FormulaException(
          FormulaError.invalidCount,
          position: tokens.position,
        );
      }
    }
    final segmentAtoms = tokens.parseSegment();
    for (final entry in segmentAtoms.entries) {
      atoms[entry.key] = (atoms[entry.key] ?? 0) + entry.value * multiplier;
    }
  }
  return ParsedFormula(atoms);
}

int _segmentOffset(String source, int index) {
  var offset = 0;
  var found = 0;
  while (offset < source.length) {
    if (found == index) return offset;
    if (source.codeUnitAt(offset) == 0x2E) {
      found++;
      offset++;
    } else {
      offset++;
    }
  }
  return offset;
}

bool _isDigit(String? ch) {
  if (ch == null || ch.isEmpty) return false;
  final code = ch.codeUnitAt(0);
  return code >= 0x30 && code <= 0x39;
}

bool _isUpperLetter(String ch) {
  final code = ch.codeUnitAt(0);
  return code >= 0x41 && code <= 0x5A;
}

bool _isLowerLetter(String ch) {
  final code = ch.codeUnitAt(0);
  return code >= 0x61 && code <= 0x7A;
}

class _FormulaParser {
  _FormulaParser(this.source);

  final String source;
  int position = 0;
  int end = 0;

  String? peek() => position < end ? source[position] : null;

  void advance() => position++;

  int readInt() {
    final start = position;
    while (position < end && _isDigit(source[position])) {
      position++;
    }
    return int.parse(source.substring(start, position));
  }

  /// 解析一段不含点号的化学式（可嵌套括号）。
  Map<String, int> parseSegment() {
    final atoms = parseGroup();
    if (position < end) {
      // 顶层出现多余的右括号
      throw FormulaException(
        FormulaError.unbalancedParenthesis,
        position: position,
      );
    }
    return atoms;
  }

  Map<String, int> parseGroup() {
    final atoms = <String, int>{};
    var hasContent = false;
    while (position < end) {
      final ch = source[position];
      if (ch == ')' || ch == ']') {
        break;
      }
      if (ch == '(' || ch == '[') {
        final open = ch;
        final openPosition = position;
        advance();
        final inner = parseGroup();
        final close = peek();
        if (close == null || close != (open == '(' ? ')' : ']')) {
          throw FormulaException(
            FormulaError.unbalancedParenthesis,
            position: openPosition,
          );
        }
        advance();
        if (inner.isEmpty) {
          throw FormulaException(
            FormulaError.unbalancedParenthesis,
            position: openPosition,
            detail: '空括号',
          );
        }
        var count = 1;
        if (_isDigit(peek())) {
          count = readInt();
          if (count <= 0) {
            throw FormulaException(
              FormulaError.invalidCount,
              position: position - 1,
            );
          }
        }
        for (final entry in inner.entries) {
          atoms[entry.key] = (atoms[entry.key] ?? 0) + entry.value * count;
        }
        hasContent = true;
        continue;
      }
      if (_isUpperLetter(ch)) {
        final start = position;
        advance();
        if (position < end && _isLowerLetter(source[position])) {
          advance();
        }
        final symbol = source.substring(start, position);
        final element = elementBySymbol(symbol);
        if (element == null) {
          throw FormulaException(
            FormulaError.unknownElement,
            position: start,
            detail: symbol,
          );
        }
        var count = 1;
        if (_isDigit(peek())) {
          count = readInt();
          if (count <= 0) {
            throw FormulaException(
              FormulaError.invalidCount,
              position: position - 1,
            );
          }
        }
        atoms[symbol] = (atoms[symbol] ?? 0) + count;
        hasContent = true;
        continue;
      }
      if (_isDigit(ch)) {
        throw FormulaException(FormulaError.trailingNumber, position: position);
      }
      if (_isLowerLetter(ch)) {
        // 小写开头的字母不是合法元素符号
        throw FormulaException(
          FormulaError.unknownElement,
          position: position,
          detail: ch,
        );
      }
      throw FormulaException(
        FormulaError.invalidCharacter,
        position: position,
        detail: ch,
      );
    }
    if (!hasContent && position < end) {
      throw FormulaException(
        FormulaError.unbalancedParenthesis,
        position: position,
      );
    }
    return atoms;
  }
}

/// 计算化学式的摩尔质量与元素质量分数。
MolarMassResult molarMassOf(ParsedFormula parsed) {
  var total = 0.0;
  final raw = <FormulaComponent>[];
  for (final entry in parsed.atoms.entries) {
    final element = elementBySymbol(entry.key);
    if (element == null) {
      throw FormulaException(FormulaError.unknownElement, detail: entry.key);
    }
    final mass = element.atomicMassValue * entry.value;
    total += mass;
    raw.add(
      FormulaComponent(
        element: element,
        count: entry.value,
        mass: mass,
        massPercent: 0,
      ),
    );
  }
  final components =
      <FormulaComponent>[
        for (final component in raw)
          FormulaComponent(
            element: component.element,
            count: component.count,
            mass: component.mass,
            massPercent: total == 0 ? 0 : component.mass / total * 100,
          ),
      ]..sort((a, b) {
        final byPercent = b.massPercent.compareTo(a.massPercent);
        if (byPercent != 0) return byPercent;
        return a.element.number.compareTo(b.element.number);
      });
  return MolarMassResult(
    formula: parsed,
    molarMass: total,
    components: components,
  );
}

/// 解析并计算摩尔质量，语法错误时抛出 [FormulaException]。
MolarMassResult computeMolarMass(String input) =>
    molarMassOf(parseFormula(input));

/// 两个原子计数表是否表示同一种物质。
bool sameFormulaComposition(Map<String, int> a, Map<String, int> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}
