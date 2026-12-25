import 'package:flutter/material.dart';

import '../../../core/numbers.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result.dart';
import 'mole.dart';
import 'mole_strings.dart';

/// 物质的量换算页：质量、物质的量、微粒数、标况气体体积四项互算。
class MolePage extends StatefulWidget {
  const MolePage({super.key});

  @override
  State<MolePage> createState() => _MolePageState();
}

class _MolePageState extends State<MolePage> with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('mole');

  late MoleKnown _known =
      _draft.enumOf('known', MoleKnown.values) ?? MoleKnown.mass;

  late final TextEditingController _molarMass = _draft.controller(
    'molarMass',
    '18',
  );
  late final TextEditingController _mass = _draft.controller('mass', '36');
  late final TextEditingController _amount = _draft.controller('amount', '2');
  late final TextEditingController _particles = _draft.controller(
    'particles',
    '1.2044e24',
  );
  late final TextEditingController _gasVolume = _draft.controller(
    'gasVolume',
    '44.8',
  );

  TextEditingController get _valueController => switch (_known) {
    MoleKnown.mass => _mass,
    MoleKnown.amount => _amount,
    MoleKnown.particles => _particles,
    MoleKnown.gasVolume => _gasVolume,
  };

  @override
  void dispose() {
    _molarMass.dispose();
    _mass.dispose();
    _amount.dispose();
    _particles.dispose();
    _gasVolume.dispose();
    super.dispose();
  }

  void _selectKnown(MoleKnown known) {
    if (known == _known) return;
    _draft.setEnum('known', known);
    setState(() => _known = known);
  }

  Widget _buildResult() {
    final valueController = _valueController;
    if (valueController.text.trim().isEmpty || _molarMass.text.trim().isEmpty) {
      return ToolEmptyHint(
        icon: Icons.bubble_chart_outlined,
        text: moleStrings.emptyHint,
      );
    }
    final value = parseNumber(valueController.text);
    final molarMass = parseNumber(_molarMass.text);
    if (!isPositiveFinite(value) || !isPositiveFinite(molarMass)) {
      return ToolErrorBox(message: moleStrings.errorInvalid);
    }
    final result = convertMole(
      known: _known,
      value: value!,
      molarMass: molarMass!,
    );
    if (result == null) {
      return ToolErrorBox(message: moleStrings.errorInvalid);
    }
    return _ResultBody(result: result);
  }

  @override
  Widget build(BuildContext context) {
    final valueController = _valueController;
    return Scaffold(
      appBar: AppBar(
        title: Text(moleStrings.title),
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
                  title: moleStrings.sectionInput,
                  icon: Icons.tune_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ToolModeChips<MoleKnown>(
                        values: MoleKnown.values,
                        selected: _known,
                        labelOf: moleStrings.knownLabel,
                        onChanged: _selectKnown,
                      ),
                      const SizedBox(height: 14),
                      ToolNumberField(
                        label: moleStrings.knownFieldLabel(_known),
                        controller: valueController,
                        suffix: moleStrings.knownUnit(_known),
                        allowScientific: _known == MoleKnown.particles,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      ToolNumberField(
                        label: moleStrings.molarMassLabel,
                        controller: _molarMass,
                        suffix: 'g/mol',
                        helper: moleStrings.molarMassHint,
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolSection(
                  title: moleStrings.sectionResult,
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

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.result});

  final MoleResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: moleStrings.resultMoles,
          value: formatNumber(result.moles, significant: 4),
          unit: 'mol',
          accent: AppColors.violet,
        ),
        const SizedBox(height: 12),
        ToolResultRow(
          label: moleStrings.resultMass,
          value: '${formatNumber(result.massGrams, significant: 4)} g',
          icon: Icons.scale_outlined,
        ),
        ToolResultRow(
          label: moleStrings.resultParticles,
          value:
              '${formatNumber(result.particles, significant: 4)} ${moleStrings.knownUnit(MoleKnown.particles)}',
          icon: Icons.blur_on_rounded,
        ),
        ToolResultRow(
          label: moleStrings.resultGasVolume,
          value: '${formatNumber(result.gasVolumeLiters, significant: 4)} L',
          icon: Icons.air_rounded,
        ),
        const SizedBox(height: 10),
        ToolFormulaBox(formula: moleStrings.formula),
        const SizedBox(height: 10),
        ToolNoteBox(text: moleStrings.note),
      ],
    );
  }
}
