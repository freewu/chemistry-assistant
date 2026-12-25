import 'concentration.dart';

/// 溶液浓度计算页的界面文案。
class ConcentrationStrings {
  const ConcentrationStrings();

  String get title => '溶液浓度计算';
  String get sectionInput => '输入数据';
  String get sectionResult => '计算结果';
  String get emptyHint => '请输入大于 0 的数值';

  String modeLabel(ConcentrationMode mode) => switch (mode) {
    ConcentrationMode.molarity => '物质的量浓度',
    ConcentrationMode.massFraction => '质量分数',
    ConcentrationMode.dilution => '稀释计算',
  };

  String get soluteMass => '溶质质量';
  String get molarMass => '摩尔质量';
  String get solutionVolume => '溶液体积';
  String get solutionMass => '溶液质量';
  String get initialMolarity => '稀释前浓度';
  String get initialVolume => '稀释前体积';
  String get finalMolarity => '稀释后浓度';

  String get molarityLabel => '物质的量浓度';
  String get molesLabel => '溶质的物质的量';
  String get litersLabel => '溶液体积';
  String get fractionLabel => '溶质质量分数';
  String get solventMassLabel => '溶剂质量';
  String get finalVolumeLabel => '稀释后体积';
  String get addedWaterLabel => '需要加入水的体积';

  String get formulaMolarity => 'c = n / V = m / (M · V)';
  String get formulaMassFraction => 'w = m(溶质) / m(溶液) × 100%';
  String get formulaDilution => 'c₁V₁ = c₂V₂';

  String get errorInvalid => '请输入大于 0 的数值';
  String get errorSoluteTooMuch => '溶质质量必须小于溶液质量';
  String get errorDilutionIncrease => '稀释后浓度不能高于稀释前浓度';

  String get noteMolarity => '体积单位换算：1 L = 1000 mL；溶质质量 m = n · M。';
  String get noteMassFraction => '溶质质量分数表示溶质质量占溶液总质量的百分比。';
  String get noteDilution =>
      '稀释前后溶质的物质的量不变：c(浓)·V(浓) = c(稀)·V(稀)；加入水的体积等于稀释后体积减去稀释前体积。';
}

const ConcentrationStrings concentrationStrings = ConcentrationStrings();
