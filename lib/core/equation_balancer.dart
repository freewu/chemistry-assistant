/// 化学方程式配平，纯逻辑，不依赖 Flutter。
///
/// 采用有理数高斯消元求零空间：把每个物质的原子计数按「反应物为正、
/// 生成物为负」排成矩阵，零空间维数为 1 且各项同号时即得到唯一整数比。
library;

import 'formula.dart';

/// 方程式解析 / 配平错误类型。
enum EquationError {
  empty,

  /// 缺少反应箭头（支持 `->`、`=`、`→`）。
  missingArrow,

  /// 箭头某一侧没有物质。
  emptySide,

  /// 某个物质为空或只有系数。
  emptySpecies,

  /// 同一种物质在方程式里重复出现。
  duplicateSpecies,

  /// 方程式无法配平（原子不守恒）。
  noSolution,

  /// 有多种独立配平方式（例如同时生成 CO 和 CO2），需要补充条件。
  multipleSolutions,
}

/// 方程式配平异常。
class EquationException implements Exception {
  const EquationException(this.error, {this.detail});

  final EquationError error;
  final String? detail;

  @override
  String toString() => 'EquationException($error: $detail)';
}

/// 配平结果。
class EquationBalanceResult {
  const EquationBalanceResult({
    required this.reactants,
    required this.products,
    required this.reactantCoefficients,
    required this.productCoefficients,
  });

  /// 反应物原始化学式（不含输入时写的系数）。
  final List<String> reactants;
  final List<String> products;
  final List<int> reactantCoefficients;
  final List<int> productCoefficients;

  /// 配平后的方程式文本，例如 `2H2 + O2 → 2H2O`。
  String get equation {
    String side(List<String> species, List<int> coefficients) {
      final parts = <String>[];
      for (var i = 0; i < species.length; i++) {
        final c = coefficients[i];
        parts.add(c == 1 ? species[i] : '$c${species[i]}');
      }
      return parts.join(' + ');
    }

    return '${side(reactants, reactantCoefficients)} → '
        '${side(products, productCoefficients)}';
  }
}

/// 配平输入的化学方程式；语法错误或无法配平时抛出对应异常。
///
/// 输入示例：`H2 + O2 -> H2O`、`Fe2O3 + CO = Fe + CO2`、
/// `C3H8 + O2 → CO2 + H2O`。输入里可以带系数（会被忽略后重新配平）。
EquationBalanceResult balanceEquation(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const EquationException(EquationError.empty);
  }

  // 统一全角与常见箭头写法
  var normalized = trimmed
      .replaceAll('＋', '+')
      .replaceAll('＝', '=')
      .replaceAll('⟶', '→')
      .replaceAll('➔', '→')
      .replaceAll('->', '→')
      .replaceAll('=>', '→');
  // 连续的等号也视作箭头
  normalized = normalized.replaceAll(RegExp(r'={2,}'), '→');

  final arrowIndex = normalized.indexOf('→');
  final eqIndex = normalized.indexOf('=');
  String? left;
  String? right;
  if (arrowIndex >= 0) {
    left = normalized.substring(0, arrowIndex);
    right = normalized.substring(arrowIndex + 1);
  } else if (eqIndex >= 0) {
    left = normalized.substring(0, eqIndex);
    right = normalized.substring(eqIndex + 1);
  } else {
    throw const EquationException(EquationError.missingArrow);
  }
  if (left.trim().isEmpty || right.trim().isEmpty) {
    throw const EquationException(EquationError.emptySide);
  }

  final reactants = _parseSide(left, '反应物');
  final products = _parseSide(right, '生成物');

  // 检查同一种物质是否重复出现（比较原子组成，而不是原始写法）
  final seen = <String, String>{};
  void register(List<_Species> species) {
    for (final item in species) {
      final key = _compositionKey(item.atoms);
      final previous = seen[key];
      if (previous != null) {
        throw EquationException(
          EquationError.duplicateSpecies,
          detail: previous,
        );
      }
      seen[key] = item.text;
    }
  }

  register(reactants);
  register(products);

  final all = <_Species>[...reactants, ...products];
  final symbols = <String>{for (final item in all) ...item.atoms.keys}.toList()
    ..sort();

  final rows = <List<_Fraction>>[];
  for (final symbol in symbols) {
    final row = <_Fraction>[];
    for (final item in all) {
      final count = item.atoms[symbol] ?? 0;
      final sign = row.length < reactants.length ? 1 : -1;
      row.add(_Fraction.fromInt(count * sign));
    }
    rows.add(row);
  }

  final solution = _nullVector(rows, all.length);

  // 统一成正数并化为最简整数比
  var allPositive = true;
  var allNegative = true;
  for (final value in solution) {
    if (value.sign > 0) {
      allNegative = false;
    } else if (value.sign < 0) {
      allPositive = false;
    } else {
      allPositive = false;
      allNegative = false;
    }
  }
  if (!allPositive && !allNegative) {
    throw const EquationException(EquationError.noSolution);
  }
  final sign = allPositive ? 1 : -1;

  var lcm = BigInt.one;
  for (final value in solution) {
    lcm = _lcm(lcm, value.denominator.abs());
  }
  final ints = <BigInt>[
    for (final value in solution)
      value.numerator * (lcm ~/ value.denominator) * BigInt.from(sign),
  ];
  var gcd = BigInt.zero;
  for (final value in ints) {
    gcd = gcd.gcd(value.abs());
  }
  if (gcd == BigInt.zero) {
    throw const EquationException(EquationError.noSolution);
  }
  final coefficients = <int>[for (final value in ints) (value ~/ gcd).toInt()];
  if (coefficients.any((value) => value <= 0)) {
    throw const EquationException(EquationError.noSolution);
  }

  return EquationBalanceResult(
    reactants: <String>[for (final item in reactants) item.text],
    products: <String>[for (final item in products) item.text],
    reactantCoefficients: coefficients.sublist(0, reactants.length),
    productCoefficients: coefficients.sublist(reactants.length),
  );
}

class _Species {
  _Species(this.text, this.atoms);

  final String text;
  final Map<String, int> atoms;
}

List<_Species> _parseSide(String side, String sideName) {
  final parts = side.split('+');
  final result = <_Species>[];
  for (final raw in parts) {
    final text = raw.trim();
    if (text.isEmpty) {
      throw EquationException(EquationError.emptySpecies, detail: sideName);
    }
    // 去掉输入时写的前导系数（如 `2H2O` 里的 2）
    final match = RegExp(r'^(\d+)\s*').firstMatch(text);
    final formulaText = match == null ? text : text.substring(match.end);
    if (formulaText.isEmpty) {
      throw EquationException(EquationError.emptySpecies, detail: text);
    }
    final atoms = parseFormula(formulaText).atoms;
    if (atoms.isEmpty) {
      throw EquationException(EquationError.emptySpecies, detail: text);
    }
    result.add(_Species(formulaText, atoms));
  }
  return result;
}

String _compositionKey(Map<String, int> atoms) {
  final keys = atoms.keys.toList()..sort();
  return keys.map((key) => '$key${atoms[key]}').join();
}

/// 返回零空间里唯一的基向量；矩阵为空、只有零解或多个自由变量时抛异常。
List<_Fraction> _nullVector(List<List<_Fraction>> matrix, int columns) {
  if (matrix.isEmpty || columns == 0) {
    throw const EquationException(EquationError.noSolution);
  }
  final rows = <List<_Fraction>>[
    for (final row in matrix) List<_Fraction>.of(row),
  ];
  final rowCount = rows.length;
  var pivotRow = 0;
  final pivotColumns = <int>[];
  for (var col = 0; col < columns && pivotRow < rowCount; col++) {
    var found = -1;
    for (var r = pivotRow; r < rowCount; r++) {
      if (!rows[r][col].isZero) {
        found = r;
        break;
      }
    }
    if (found < 0) continue;
    final temp = rows[pivotRow];
    rows[pivotRow] = rows[found];
    rows[found] = temp;
    final pivot = rows[pivotRow][col];
    for (var c = 0; c < columns; c++) {
      rows[pivotRow][c] = rows[pivotRow][c] / pivot;
    }
    for (var r = 0; r < rowCount; r++) {
      if (r == pivotRow) continue;
      final factor = rows[r][col];
      if (factor.isZero) continue;
      for (var c = 0; c < columns; c++) {
        rows[r][c] = rows[r][c] - factor * rows[pivotRow][c];
      }
    }
    pivotColumns.add(col);
    pivotRow++;
  }

  final freeColumns = <int>[
    for (var c = 0; c < columns; c++)
      if (!pivotColumns.contains(c)) c,
  ];
  if (freeColumns.isEmpty) {
    // 只有零解：原子不守恒，无法配平
    throw const EquationException(EquationError.noSolution);
  }
  if (freeColumns.length > 1) {
    // 多个自由变量：有多种独立配平方式，需要补充条件
    throw const EquationException(EquationError.multipleSolutions);
  }
  final free = freeColumns.first;
  final vector = List<_Fraction>.filled(columns, _Fraction.zero);
  vector[free] = _Fraction.one;
  for (var i = 0; i < pivotColumns.length; i++) {
    final col = pivotColumns[i];
    vector[col] = -rows[i][free];
  }
  // 检查方程确实成立（防御性校验）
  for (final row in matrix) {
    var sum = _Fraction.zero;
    for (var c = 0; c < columns; c++) {
      sum = sum + row[c] * vector[c];
    }
    if (!sum.isZero) {
      throw const EquationException(EquationError.noSolution);
    }
  }
  return vector;
}

BigInt _lcm(BigInt a, BigInt b) {
  if (a == BigInt.zero || b == BigInt.zero) return BigInt.zero;
  return (a ~/ a.gcd(b)) * b;
}

/// 轻量有理数（BigInt 分子 / 分母，始终约分，分母为正）。
class _Fraction {
  _Fraction(this.numerator, this.denominator) {
    if (denominator == BigInt.zero) {
      throw ArgumentError('denominator cannot be zero');
    }
    if (denominator.isNegative) {
      numerator = -numerator;
      denominator = -denominator;
    }
    final g = numerator.abs().gcd(denominator);
    if (g > BigInt.one) {
      numerator = numerator ~/ g;
      denominator = denominator ~/ g;
    }
  }

  factory _Fraction.fromInt(int value) =>
      _Fraction(BigInt.from(value), BigInt.one);

  static final _Fraction zero = _Fraction(BigInt.zero, BigInt.one);
  static final _Fraction one = _Fraction(BigInt.one, BigInt.one);

  BigInt numerator;
  BigInt denominator;

  bool get isZero => numerator == BigInt.zero;
  int get sign => numerator.sign;

  _Fraction operator +(_Fraction other) => _Fraction(
    numerator * other.denominator + other.numerator * denominator,
    denominator * other.denominator,
  );

  _Fraction operator -(_Fraction other) => _Fraction(
    numerator * other.denominator - other.numerator * denominator,
    denominator * other.denominator,
  );

  _Fraction operator *(_Fraction other) =>
      _Fraction(numerator * other.numerator, denominator * other.denominator);

  _Fraction operator /(_Fraction other) =>
      _Fraction(numerator * other.denominator, denominator * other.numerator);

  _Fraction operator -() => _Fraction(-numerator, denominator);
}
