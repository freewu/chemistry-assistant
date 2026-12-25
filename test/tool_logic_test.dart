import 'package:chemistry_assistant/ui/tools/concentration/concentration.dart';
import 'package:chemistry_assistant/ui/tools/gas_law/gas_law.dart';
import 'package:chemistry_assistant/ui/tools/mole/mole.dart';
import 'package:chemistry_assistant/ui/tools/ph/ph.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('浓度计算', () {
    test('物质的量浓度', () {
      final result = calculateMolarity(
        soluteMassGrams: 5.844,
        molarMass: 58.44,
        volumeMl: 200,
      )!;
      expect(result.moles, closeTo(0.1, 1e-9));
      expect(result.molarity, closeTo(0.5, 1e-9));
      expect(result.volumeLiters, closeTo(0.2, 1e-9));
    });

    test('质量分数', () {
      final result = calculateMassFraction(
        soluteMassGrams: 10,
        solutionMassGrams: 200,
      )!;
      expect(result.percent, closeTo(5, 1e-9));
      expect(result.solventMass, closeTo(190, 1e-9));
    });

    test('稀释计算', () {
      final result = calculateDilution(
        initialMolarity: 2,
        initialVolumeMl: 50,
        finalMolarity: 0.5,
      )!;
      expect(result.finalVolumeMl, closeTo(200, 1e-9));
      expect(result.addedVolumeMl, closeTo(150, 1e-9));
    });

    test('非法输入返回 null', () {
      expect(
        calculateMolarity(soluteMassGrams: 0, molarMass: 58, volumeMl: 100),
        isNull,
      );
      expect(
        calculateMassFraction(soluteMassGrams: 200, solutionMassGrams: 200),
        isNull,
      );
      expect(
        calculateDilution(
          initialMolarity: -1,
          initialVolumeMl: 50,
          finalMolarity: 0.5,
        ),
        isNull,
      );
    });
  });

  group('物质的量换算', () {
    test('由质量求其他量', () {
      final result = convertMole(
        known: MoleKnown.mass,
        value: 36,
        molarMass: 18,
      )!;
      expect(result.moles, closeTo(2, 1e-9));
      expect(result.massGrams, closeTo(36, 1e-9));
      expect(result.particles, closeTo(2 * kAvogadro, 1e9));
      expect(result.gasVolumeLiters, closeTo(44.8, 1e-9));
    });

    test('由气体体积求物质的量', () {
      final result = convertMole(
        known: MoleKnown.gasVolume,
        value: 22.4,
        molarMass: 32,
      )!;
      expect(result.moles, closeTo(1, 1e-9));
      expect(result.massGrams, closeTo(32, 1e-9));
    });

    test('非法输入返回 null', () {
      expect(
        convertMole(known: MoleKnown.amount, value: 0, molarMass: 18),
        isNull,
      );
      expect(
        convertMole(known: MoleKnown.mass, value: 18, molarMass: 0),
        isNull,
      );
    });
  });

  group('理想气体状态方程', () {
    test('标准状况下 1 mol 气体体积约 22.4 L', () {
      final result = solveGasLaw(
        unknown: GasUnknown.volume,
        pressureKpa: 101.325,
        volumeLiters: 0,
        amountMol: 1,
        temperatureCelsius: 0,
      )!;
      expect(result.volumeLiters, closeTo(22.414, 0.01));
      expect(result.temperatureKelvin, closeTo(273.15, 1e-9));
      expect(standardMolarVolume(), closeTo(22.414, 0.01));
    });

    test('求压强与温度', () {
      final pressure = solveGasLaw(
        unknown: GasUnknown.pressure,
        pressureKpa: 0,
        volumeLiters: 10,
        amountMol: 1,
        temperatureCelsius: 25,
      )!;
      expect(pressure.pressureKpa, closeTo(8.314462618 * 298.15 / 10, 1e-6));

      final temperature = solveGasLaw(
        unknown: GasUnknown.temperature,
        pressureKpa: 101.325,
        volumeLiters: standardMolarVolume(),
        amountMol: 1,
        temperatureCelsius: 0,
      )!;
      expect(temperature.temperatureCelsius, closeTo(0, 0.01));
    });

    test('无效输入返回 null', () {
      expect(
        solveGasLaw(
          unknown: GasUnknown.volume,
          pressureKpa: 100,
          volumeLiters: 1,
          amountMol: 1,
          temperatureCelsius: -300,
        ),
        isNull,
      );
      expect(
        solveGasLaw(
          unknown: GasUnknown.volume,
          pressureKpa: 0,
          volumeLiters: 1,
          amountMol: 1,
          temperatureCelsius: 25,
        ),
        isNull,
      );
    });
  });

  group('pH 计算', () {
    test('强酸与强碱', () {
      final acid = calculatePh(
        type: SolutionType.strongAcid,
        concentration: 0.1,
      )!;
      expect(acid.ph, closeTo(1, 1e-4));
      expect(acid.poh, closeTo(13, 1e-4));
      expect(acid.nature, SolutionNature.acidic);

      final base = calculatePh(
        type: SolutionType.strongBase,
        concentration: 0.1,
      )!;
      expect(base.ph, closeTo(13, 1e-4));
      expect(base.poh, closeTo(1, 1e-4));
      expect(base.nature, SolutionNature.basic);
    });

    test('极稀溶液考虑水的电离', () {
      final result = calculatePh(
        type: SolutionType.strongAcid,
        concentration: 1e-8,
      )!;
      expect(result.ph, closeTo(6.978, 0.01));
      expect(result.ph, lessThan(7));
      expect(result.nature, SolutionNature.acidic);
    });

    test('非法输入返回 null', () {
      expect(
        calculatePh(type: SolutionType.strongAcid, concentration: 0),
        isNull,
      );
      expect(
        calculatePh(type: SolutionType.strongBase, concentration: -0.1),
        isNull,
      );
    });
  });
}
