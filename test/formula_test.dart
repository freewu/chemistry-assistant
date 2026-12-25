import 'package:chemistry_assistant/core/formula.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeFormula', () {
    test('全角括号、数字与结晶水点号归一化', () {
      expect(normalizeFormula(' Ca（OH）２ '), 'Ca(OH)2');
      expect(normalizeFormula('CuSO4•5H2O'), 'CuSO4.5H2O');
      expect(normalizeFormula('CuSO4⋅5H2O'), 'CuSO4.5H2O');
      expect(normalizeFormula('CuSO4∙5H2O'), 'CuSO4.5H2O');
      expect(normalizeFormula('CuSO4*5H2O'), 'CuSO4.5H2O');
    });
  });

  group('parseFormula', () {
    test('解析元素、下标与括号嵌套', () {
      expect(parseFormula('H2O').atoms, {'H': 2, 'O': 1});
      expect(parseFormula('Ca(OH)2').atoms, {'Ca': 1, 'O': 2, 'H': 2});
      expect(parseFormula('Fe3[Fe(CN)6]2').atoms, {'Fe': 5, 'C': 12, 'N': 12});
    });

    test('解析结晶水', () {
      expect(parseFormula('CuSO4·5H2O').atoms, {
        'Cu': 1,
        'S': 1,
        'O': 9,
        'H': 10,
      });
      expect(parseFormula('Na2CO3.10H2O').atoms, {
        'Na': 2,
        'C': 1,
        'O': 13,
        'H': 20,
      });
    });

    test('同一组成的不同写法相等', () {
      expect(
        sameFormulaComposition(
          parseFormula('CuSO4·5H2O').atoms,
          parseFormula('CuSO4.5H2O').atoms,
        ),
        isTrue,
      );
      expect(
        sameFormulaComposition(
          parseFormula('H2O').atoms,
          parseFormula('H2O2').atoms,
        ),
        isFalse,
      );
    });
  });

  group('错误处理', () {
    void expectError(String input, FormulaError error) {
      try {
        parseFormula(input);
        fail('应抛出 FormulaException: $input');
      } on FormulaException catch (e) {
        expect(e.error, error);
      }
    }

    test('空输入', () => expectError('   ', FormulaError.empty));
    test('未知元素', () => expectError('Xx', FormulaError.unknownElement));
    test(
      '括号不匹配',
      () => expectError('Ca(OH2', FormulaError.unbalancedParenthesis),
    );
    test('开头系数', () => expectError('2H2O', FormulaError.leadingCoefficient));
    test('空片段', () => expectError('H2O..H2O', FormulaError.emptySegment));
    test('非法字符', () => expectError('H2@', FormulaError.invalidCharacter));
    test('非法下标', () => expectError('H0', FormulaError.invalidCount));
    test('化学式末尾数字', () => expectError('H2O(3)', FormulaError.trailingNumber));
  });

  group('computeMolarMass', () {
    test('H2O', () {
      final result = computeMolarMass('H2O');
      expect(result.molarMass, closeTo(18.016, 0.001));
      expect(result.components.length, 2);
      final oxygen = result.components.first;
      expect(oxygen.element.symbol, 'O');
      expect(oxygen.massPercent, closeTo(88.81, 0.05));
    });

    test('Ca(OH)2 与结晶水', () {
      expect(computeMolarMass('Ca(OH)2').molarMass, closeTo(74.096, 0.001));
      expect(computeMolarMass('CuSO4·5H2O').molarMass, closeTo(249.69, 0.02));
    });

    test('未知元素抛异常', () {
      expect(
        () => computeMolarMass('H2Xx'),
        throwsA(
          isA<FormulaException>().having(
            (e) => e.error,
            'error',
            FormulaError.unknownElement,
          ),
        ),
      );
    });
  });
}
