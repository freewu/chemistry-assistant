import 'package:chemistry_assistant/core/numbers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseNumber', () {
    test('解析普通与带千分位数字', () {
      expect(parseNumber(' 12.5 '), 12.5);
      expect(parseNumber('1,234.5'), 1234.5);
      expect(parseNumber('1，234.5'), 1234.5);
      expect(parseNumber('-3.2e-4'), -3.2e-4);
    });

    test('空串与非法输入返回 null', () {
      expect(parseNumber(''), isNull);
      expect(parseNumber('   '), isNull);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('NaN'), isNull);
      expect(parseNumber('Infinity'), isNull);
    });
  });

  group('formatNumber', () {
    test('保留有效数字并去掉末尾 0', () {
      expect(formatNumber(18.016, significant: 4), '18.02');
      expect(formatNumber(2.5), '2.5');
      expect(formatNumber(42, significant: 4), '42');
      expect(formatNumber(-0.012345, significant: 4), '-0.01235');
    });

    test('极大极小值用科学计数法', () {
      expect(formatNumber(6.02214076e23), '6.022 × 10²³');
      expect(formatNumber(1.5e-5), '1.5 × 10⁻⁵');
      expect(formatNumber(1e6), '1 × 10⁶');
    });

    test('特殊值', () {
      expect(formatNumber(0), '0');
      expect(formatNumber(double.nan), '—');
      expect(formatNumber(double.infinity), '—');
    });
  });
}
