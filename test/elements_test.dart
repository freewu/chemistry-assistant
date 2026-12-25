import 'package:chemistry_assistant/data/elements.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('118 个元素数据完整且可按序数 / 符号查询', () {
    expect(kElements.length, 118);
    expect(kElements.first.number, 1);
    expect(kElements.first.symbol, 'H');
    expect(kElements.last.number, 118);
    expect(kElements.last.symbol, 'Og');
    for (var i = 0; i < kElements.length; i++) {
      expect(kElements[i].number, i + 1);
      expect(elementByNumber(i + 1), same(kElements[i]));
      expect(kElementsBySymbol[kElements[i].symbol], same(kElements[i]));
    }
    expect(elementByNumber(0), isNull);
    expect(elementByNumber(119), isNull);
  });

  test('分类数量与周期表布局', () {
    expect(
      kElements.where((e) => e.category == ElementCategory.nonmetal).length,
      7,
    );
    expect(
      kElements.where((e) => e.category == ElementCategory.nobleGas).length,
      7,
    );
    expect(
      kElements.where((e) => e.category == ElementCategory.lanthanide).length,
      15,
    );
    expect(
      kElements.where((e) => e.category == ElementCategory.actinide).length,
      15,
    );
    expect(kPeriodicRows.length, 7);
    expect(kPeriodicRows.first[0], 1);
    expect(kPeriodicRows.first[17], 2);
    expect(kLanthanideRow.first, 57);
    expect(kLanthanideRow.last, 71);
    expect(kActinideRow.first, 89);
    expect(kActinideRow.last, 103);
  });

  test('数值字段可从文本中解析', () {
    final oxygen = elementBySymbol('O')!;
    expect(oxygen.atomicMassValue, closeTo(16, 1e-9));
    expect(oxygen.atomicRadiusPm, closeTo(73, 1e-9));
    expect(oxygen.electronegativityValue, closeTo(3.44, 1e-9));
    expect(oxygen.ionizationEnergyValue, closeTo(1313.9, 1e-9));

    final helium = elementBySymbol('He')!;
    expect(helium.electronegativityValue, isNull);
    expect(helium.mass, '4.003');
    expect(elementBySymbol('Og')!.atomicMassValue, closeTo(294, 1e-9));
  });

  test('物态随温度变化', () {
    final oxygen = elementBySymbol('O')!;
    expect(oxygen.stateAt(-180), ElementState.gas);
    expect(oxygen.stateAt(-200), ElementState.liquid);
    expect(oxygen.stateAt(-300), ElementState.solid);

    final iron = elementBySymbol('Fe')!;
    expect(iron.stateAt(25), ElementState.solid);
    expect(iron.stateAt(2000), ElementState.liquid);
    expect(iron.stateAt(4000), ElementState.gas);
  });

  test('熔点或沸点未知时不误判物态', () {
    final copernicium = elementBySymbol('Cn')!;
    expect(copernicium.meltingPointCelsius, 0);
    expect(copernicium.stateAt(25), ElementState.unknown);
    expect(copernicium.stateAt(400), ElementState.gas);

    final fermium = elementBySymbol('Fm')!;
    expect(fermium.boilingPointCelsius, 0);
    expect(fermium.stateAt(25), ElementState.solid);
  });

  test('显示名称按语言切换', () {
    final oxygen = elementBySymbol('O')!;
    expect(oxygen.displayName(true), '氧');
    expect(oxygen.displayName(false), 'Oxygen');
  });
}
