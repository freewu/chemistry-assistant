import 'package:flutter/material.dart';

import '../../../core/numbers.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result.dart';
import 'concentration.dart';
import 'concentration_strings.dart';

/// 溶液浓度计算页：支持物质的量浓度、质量分数与稀释计算三种模式。
class ConcentrationPage extends StatefulWidget {
  const ConcentrationPage({super.key});

  @override
  State<ConcentrationPage> createState() => _ConcentrationPageState();
}

class _ConcentrationPageState extends State<ConcentrationPage>
    with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('concentration');

  late ConcentrationMode _mode =
      _draft.enumOf('mode', ConcentrationMode.values) ??
      ConcentrationMode.molarity;

  // 物质的量浓度
  late final TextEditingController _mass = _draft.controller('mass', '5.85');
  late final TextEditingController _molarMass = _draft.controller(
    'molarMass',
    '58.5',
  );
  late final TextEditingController _volume = _draft.controller('volume', '100');

  // 质量分数
  late final TextEditingController _solute = _draft.controller('solute', '10');
  late final TextEditingController _solution = _draft.controller(
    'solution',
    '100',
  );

  // 稀释计算
  late final TextEditingController _c1 = _draft.controller('c1', '1');
  late final TextEditingController _v1 = _draft.controller('v1', '100');
  late final TextEditingController _c2 = _draft.controller('c2', '0.1');

  @override
  void dispose() {
    _mass.dispose();
    _molarMass.dispose();
    _volume.dispose();
    _solute.dispose();
    _solution.dispose();
    _c1.dispose();
    _v1.dispose();
    _c2.dispose();
    super.dispose();
  }

  void _selectMode(ConcentrationMode mode) {
    if (mode == _mode) return;
    _draft.setEnum('mode', mode);
    setState(() => _mode = mode);
  }

  Widget _numberField({
    required String label,
    required TextEditingController controller,
    required String suffix,
  }) {
    return ToolNumberField(
      label: label,
      controller: controller,
      suffix: suffix,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildFields() {
    switch (_mode) {
      case ConcentrationMode.molarity:
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _numberField(
                    label: concentrationStrings.soluteMass,
                    controller: _mass,
                    suffix: 'g',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _numberField(
                    label: concentrationStrings.molarMass,
                    controller: _molarMass,
                    suffix: 'g/mol',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _numberField(
              label: concentrationStrings.solutionVolume,
              controller: _volume,
              suffix: 'mL',
            ),
          ],
        );
      case ConcentrationMode.massFraction:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _numberField(
                label: concentrationStrings.soluteMass,
                controller: _solute,
                suffix: 'g',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _numberField(
                label: concentrationStrings.solutionMass,
                controller: _solution,
                suffix: 'g',
              ),
            ),
          ],
        );
      case ConcentrationMode.dilution:
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _numberField(
                    label: concentrationStrings.initialMolarity,
                    controller: _c1,
                    suffix: 'mol/L',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _numberField(
                    label: concentrationStrings.initialVolume,
                    controller: _v1,
                    suffix: 'mL',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _numberField(
              label: concentrationStrings.finalMolarity,
              controller: _c2,
              suffix: 'mol/L',
            ),
          ],
        );
    }
  }

  List<TextEditingController> get _activeControllers => switch (_mode) {
    ConcentrationMode.molarity => [_mass, _molarMass, _volume],
    ConcentrationMode.massFraction => [_solute, _solution],
    ConcentrationMode.dilution => [_c1, _v1, _c2],
  };

  Widget _buildResult() {
    final controllers = _activeControllers;
    if (controllers.any((c) => c.text.trim().isEmpty)) {
      return ToolEmptyHint(
        icon: Icons.science_outlined,
        text: concentrationStrings.emptyHint,
      );
    }
    final values = [
      for (final controller in controllers) parseNumber(controller.text),
    ];
    if (values.any((value) => !isPositiveFinite(value))) {
      return ToolErrorBox(message: concentrationStrings.errorInvalid);
    }

    switch (_mode) {
      case ConcentrationMode.molarity:
        final result = calculateMolarity(
          soluteMassGrams: values[0]!,
          molarMass: values[1]!,
          volumeMl: values[2]!,
        );
        if (result == null) {
          return ToolErrorBox(message: concentrationStrings.errorInvalid);
        }
        return _MolarityBody(result: result, volumeMl: values[2]!);
      case ConcentrationMode.massFraction:
        if (values[0]! >= values[1]!) {
          return ToolErrorBox(message: concentrationStrings.errorSoluteTooMuch);
        }
        final result = calculateMassFraction(
          soluteMassGrams: values[0]!,
          solutionMassGrams: values[1]!,
        );
        if (result == null) {
          return ToolErrorBox(message: concentrationStrings.errorInvalid);
        }
        return _MassFractionBody(result: result);
      case ConcentrationMode.dilution:
        if (values[2]! > values[0]!) {
          return ToolErrorBox(
            message: concentrationStrings.errorDilutionIncrease,
          );
        }
        final result = calculateDilution(
          initialMolarity: values[0]!,
          initialVolumeMl: values[1]!,
          finalMolarity: values[2]!,
        );
        if (result == null) {
          return ToolErrorBox(message: concentrationStrings.errorInvalid);
        }
        return _DilutionBody(result: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(concentrationStrings.title),
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        iconTheme: IconThemeData(color: AppColors.textSecondary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ToolSection(
                  title: concentrationStrings.sectionInput,
                  icon: Icons.tune_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ToolModeChips<ConcentrationMode>(
                        values: ConcentrationMode.values,
                        selected: _mode,
                        labelOf: concentrationStrings.modeLabel,
                        onChanged: _selectMode,
                      ),
                      const SizedBox(height: 14),
                      _buildFields(),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolSection(
                  title: concentrationStrings.sectionResult,
                  icon: Icons.calculate_outlined,
                  child: _buildResult(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MolarityBody extends StatelessWidget {
  const _MolarityBody({required this.result, required this.volumeMl});

  final MolarityResult result;
  final double volumeMl;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: concentrationStrings.molarityLabel,
          value: formatNumber(result.molarity, significant: 4),
          unit: 'mol/L',
          accent: AppColors.primary,
        ),
        const SizedBox(height: 12),
        ToolResultRow(
          label: concentrationStrings.molesLabel,
          value: '${formatNumber(result.moles, significant: 4)} mol',
          icon: Icons.science_outlined,
        ),
        ToolResultRow(
          label: concentrationStrings.litersLabel,
          value: '${formatNumber(volumeMl / 1000, significant: 4)} L',
          icon: Icons.water_drop_outlined,
        ),
        const SizedBox(height: 10),
        const ToolFormulaBox(formula: 'c = n / V = m / (M · V)'),
        const SizedBox(height: 10),
        ToolNoteBox(text: concentrationStrings.noteMolarity),
      ],
    );
  }
}

class _MassFractionBody extends StatelessWidget {
  const _MassFractionBody({required this.result});

  final MassFractionResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: concentrationStrings.fractionLabel,
          value: formatNumber(result.percent, significant: 4),
          unit: '%',
          accent: AppColors.primary,
        ),
        const SizedBox(height: 12),
        ToolResultRow(
          label: concentrationStrings.soluteMass,
          value: '${formatNumber(result.soluteMass, significant: 4)} g',
          icon: Icons.circle_outlined,
        ),
        ToolResultRow(
          label: concentrationStrings.solventMassLabel,
          value: '${formatNumber(result.solventMass, significant: 4)} g',
          icon: Icons.water_drop_outlined,
        ),
        const SizedBox(height: 10),
        ToolFormulaBox(formula: concentrationStrings.formulaMassFraction),
        const SizedBox(height: 10),
        ToolNoteBox(text: concentrationStrings.noteMassFraction),
      ],
    );
  }
}

class _DilutionBody extends StatelessWidget {
  const _DilutionBody({required this.result});

  final DilutionResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: concentrationStrings.finalVolumeLabel,
          value: formatNumber(result.finalVolumeMl, significant: 4),
          unit: 'mL',
          accent: AppColors.primary,
        ),
        const SizedBox(height: 12),
        ToolResultRow(
          label: concentrationStrings.addedWaterLabel,
          value: '${formatNumber(result.addedVolumeMl, significant: 4)} mL',
          icon: Icons.water_drop_outlined,
        ),
        ToolResultRow(
          label: concentrationStrings.molarityLabel,
          value:
              '${formatNumber(result.initialMolarity, significant: 4)} → '
              '${formatNumber(result.finalMolarity, significant: 4)} mol/L',
          icon: Icons.trending_down_rounded,
        ),
        const SizedBox(height: 10),
        ToolFormulaBox(formula: concentrationStrings.formulaDilution),
        const SizedBox(height: 10),
        ToolNoteBox(text: concentrationStrings.noteDilution),
      ],
    );
  }
}
