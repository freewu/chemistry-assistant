/// 数值校验与展示格式，纯逻辑，不依赖 Flutter。
library;

import 'dart:math' as math;

/// 是否为有限正数。
bool isPositiveFinite(double? value) =>
    value != null && value.isFinite && value > 0;

/// 把文本解析成有限数字；空串或非法输入返回 null。
double? parseNumber(String text) {
  final normalized = text.trim().replaceAll('，', '').replaceAll(',', '');
  if (normalized.isEmpty) return null;
  final value = double.tryParse(normalized);
  if (value == null || !value.isFinite) return null;
  return value;
}

const List<String> _superscripts = <String>[
  '⁰',
  '¹',
  '²',
  '³',
  '⁴',
  '⁵',
  '⁶',
  '⁷',
  '⁸',
  '⁹',
];

String _superscript(int exponent) {
  final negative = exponent < 0;
  final digits = exponent.abs().toString().split('').map((d) {
    return _superscripts[int.parse(d)];
  }).join();
  return negative ? '⁻$digits' : digits;
}

/// 按有效数字格式化数值，默认保留 4 位有效数字。
///
/// * 绝对值在 `[1e-4, 1e6)` 时用普通小数，去掉末尾多余的 0；
/// * 过大或过小时用 `6.022 × 10²³` 这样的科学计数法；
/// * 非有限数显示为 `—`。
String formatNumber(double value, {int significant = 4}) {
  if (!value.isFinite) return '—';
  if (value == 0) return '0';
  final digits = significant < 1 ? 1 : significant;
  final abs = value.abs();
  if (abs >= 1e6 || abs < 1e-4) {
    var exponent = (math.log(abs) / math.ln10).floor();
    var mantissa = value / _pow10(exponent);
    var rounded = double.parse(mantissa.toStringAsPrecision(digits));
    if (rounded.abs() >= 10) {
      exponent += 1;
      mantissa = value / _pow10(exponent);
      rounded = double.parse(mantissa.toStringAsPrecision(digits));
    }
    final mantissaText = _stripZeros(rounded.toStringAsFixed(digits - 1));
    return '$mantissaText × 10${_superscript(exponent)}';
  }
  var magnitude = (math.log(abs) / math.ln10).floor();
  var decimals = digits - 1 - magnitude;
  if (decimals < 0) decimals = 0;
  var text = _stripZeros(value.toStringAsFixed(decimals));
  // 四舍五入进位后可能多出一位（如 9.999 → 10.00），重算一次
  if (double.parse(text).abs() >= _pow10(magnitude + 1)) {
    magnitude += 1;
    decimals = digits - 1 - magnitude;
    text = _stripZeros(value.toStringAsFixed(decimals < 0 ? 0 : decimals));
  }
  return text;
}

double _pow10(int exponent) {
  var result = 1.0;
  if (exponent >= 0) {
    for (var i = 0; i < exponent; i++) {
      result *= 10;
    }
  } else {
    for (var i = 0; i < -exponent; i++) {
      result /= 10;
    }
  }
  return result;
}

String _stripZeros(String text) {
  if (!text.contains('.')) return text;
  var end = text.length;
  while (end > 0 && text.codeUnitAt(end - 1) == 0x30) {
    end--;
  }
  if (end > 0 && text.codeUnitAt(end - 1) == 0x2E) {
    end--;
  }
  final trimmed = text.substring(0, end);
  return trimmed.isEmpty || trimmed == '-' ? '0' : trimmed;
}
