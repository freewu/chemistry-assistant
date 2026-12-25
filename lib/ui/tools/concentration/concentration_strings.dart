import '../../../l10n/app_i18n.dart';
import 'concentration.dart';

/// 溶液浓度计算页的界面文案。
class ConcentrationStrings {
  ConcentrationStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  String get title => _l('溶液浓度计算', 'Solution Concentration');
  String get sectionInput => _l('输入数据', 'Input');
  String get sectionResult => _l('计算结果', 'Result');
  String get emptyHint => _l('请输入大于 0 的数值', 'Enter values greater than 0');

  String modeLabel(ConcentrationMode mode) => switch (mode) {
    ConcentrationMode.molarity => _l('物质的量浓度', 'Molarity'),
    ConcentrationMode.massFraction => _l('质量分数', 'Mass fraction'),
    ConcentrationMode.dilution => _l('稀释计算', 'Dilution'),
  };

  String get soluteMass => _l('溶质质量', 'Solute mass');
  String get molarMass => _l('摩尔质量', 'Molar mass');
  String get solutionVolume => _l('溶液体积', 'Solution volume');
  String get solutionMass => _l('溶液质量', 'Solution mass');
  String get initialMolarity => _l('稀释前浓度', 'Initial concentration');
  String get initialVolume => _l('稀释前体积', 'Initial volume');
  String get finalMolarity => _l('稀释后浓度', 'Final concentration');

  String get molarityLabel => _l('物质的量浓度', 'Molarity');
  String get molesLabel => _l('溶质的物质的量', 'Amount of solute');
  String get litersLabel => _l('溶液体积', 'Solution volume');
  String get fractionLabel => _l('溶质质量分数', 'Solute mass fraction');
  String get solventMassLabel => _l('溶剂质量', 'Solvent mass');
  String get finalVolumeLabel => _l('稀释后体积', 'Final volume');
  String get addedWaterLabel => _l('需要加入水的体积', 'Water to add');

  String get formulaMolarity => 'c = n / V = m / (M · V)';
  String get formulaMassFraction =>
      _l('w = m(溶质) / m(溶液) × 100%', 'w = m(solute) / m(solution) × 100%');
  String get formulaDilution => 'c₁V₁ = c₂V₂';

  String get errorInvalid => _l('请输入大于 0 的数值', 'Enter values greater than 0');
  String get errorSoluteTooMuch =>
      _l('溶质质量必须小于溶液质量', 'Solute mass must be less than solution mass');
  String get errorDilutionIncrease => _l(
    '稀释后浓度不能高于稀释前浓度',
    'Final concentration cannot exceed initial concentration',
  );

  String get noteMolarity => _l(
    '体积单位换算：1 L = 1000 mL；溶质质量 m = n · M。',
    'Volume conversion: 1 L = 1000 mL; solute mass m = n · M.',
  );
  String get noteMassFraction => _l(
    '溶质质量分数表示溶质质量占溶液总质量的百分比。',
    'Mass fraction is the percentage of the solute mass in the total solution mass.',
  );
  String get noteDilution => _l(
    '稀释前后溶质的物质的量不变：c(浓)·V(浓) = c(稀)·V(稀)；加入水的体积等于稀释后体积减去稀释前体积。',
    'The amount of solute is unchanged on dilution: c₁V₁ = c₂V₂. The volume of water added equals final volume minus initial volume.',
  );
}

ConcentrationStrings get concentrationStrings =>
    ConcentrationStrings(appLanguage);
