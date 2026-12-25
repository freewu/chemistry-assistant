import 'package:chemistry_assistant/core/equation_balancer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('balanceEquation', () {
    test('水的生成', () {
      final result = balanceEquation('H2 + O2 -> H2O');
      expect(result.reactantCoefficients, [2, 1]);
      expect(result.productCoefficients, [2]);
      expect(result.equation, '2H2 + O2 → 2H2O');
    });

    test('氧化铁生成', () {
      final result = balanceEquation('Fe + O2 -> Fe2O3');
      expect(result.equation, '4Fe + 3O2 → 2Fe2O3');
    });

    test('丙烷燃烧', () {
      final result = balanceEquation('C3H8 + O2 → CO2 + H2O');
      expect(result.equation, 'C3H8 + 5O2 → 3CO2 + 4H2O');
    });

    test('括号与等号箭头', () {
      final result = balanceEquation('Ca(OH)2 + H3PO4 = Ca3(PO4)2 + H2O');
      expect(result.equation, '3Ca(OH)2 + 2H3PO4 → Ca3(PO4)2 + 6H2O');
    });

    test('带分数系数或已有系数也能重新配平', () {
      final result = balanceEquation('1H2 + 1O2 -> 2H2O');
      expect(result.equation, '2H2 + O2 → 2H2O');
    });
  });

  group('错误处理', () {
    void expectError(String input, EquationError error) {
      try {
        balanceEquation(input);
        fail('应抛出 EquationException: $input');
      } on EquationException catch (e) {
        expect(e.error, error);
      }
    }

    test('空输入', () => expectError('  ', EquationError.empty));
    test('缺少箭头', () => expectError('H2 + O2', EquationError.missingArrow));
    test('一侧为空', () => expectError('H2 + O2 ->', EquationError.emptySide));
    test(
      '空物质',
      () => expectError('H2 + + O2 -> H2O', EquationError.emptySpecies),
    );
    test(
      '同一物质重复出现',
      () => expectError('H2 + H2 -> H2O', EquationError.duplicateSpecies),
    );
    test('无法配平', () => expectError('H2 -> O2', EquationError.noSolution));
    test(
      '多个独立解',
      () => expectError('C + O2 -> CO + CO2', EquationError.multipleSolutions),
    );
  });
}
