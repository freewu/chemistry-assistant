import 'package:flutter/material.dart';

import '../../../core/numbers.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result.dart';
import 'ph.dart';
import 'ph_strings.dart';

/// 溶液 pH 计算页：一元强酸 / 强碱溶液的 pH、pOH 与离子浓度。
class PhPage extends StatefulWidget {
  const PhPage({super.key});

  @override
  State<PhPage> createState() => _PhPageState();
}

class _PhPageState extends State<PhPage> with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('ph');

  late SolutionType _type =
      _draft.enumOf('type', SolutionType.values) ?? SolutionType.strongAcid;

  late final TextEditingController _concentration = _draft.controller(
    'concentration',
    '0.01',
  );

  static const List<String> _quickValues = ['0.1', '0.01', '0.001'];

  @override
  void dispose() {
    _concentration.dispose();
    super.dispose();
  }

  void _selectType(SolutionType type) {
    if (type == _type) return;
    _draft.setEnum('type', type);
    setState(() => _type = type);
  }

  void _setConcentration(String value) {
    _concentration.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() {});
  }

  Widget _buildResult() {
    if (_concentration.text.trim().isEmpty) {
      return ToolEmptyHint(
        icon: Icons.opacity_outlined,
        text: phStrings.emptyHint,
      );
    }
    final concentration = parseNumber(_concentration.text);
    if (!isPositiveFinite(concentration)) {
      return ToolErrorBox(message: phStrings.errorInvalid);
    }
    final result = calculatePh(type: _type, concentration: concentration!);
    if (result == null) {
      return ToolErrorBox(message: phStrings.errorInvalid);
    }
    return _ResultBody(result: result, type: _type);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(phStrings.title),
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
                  title: phStrings.sectionInput,
                  icon: Icons.tune_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ToolModeChips<SolutionType>(
                        values: SolutionType.values,
                        selected: _type,
                        labelOf: phStrings.typeLabel,
                        onChanged: _selectType,
                      ),
                      const SizedBox(height: 14),
                      ToolNumberField(
                        label: phStrings.concentrationLabel,
                        controller: _concentration,
                        suffix: 'mol/L',
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        phStrings.quickLabel,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final value in _quickValues)
                            ActionChip(
                              label: Text(
                                '$value mol/L',
                                style: const TextStyle(fontSize: 11.5),
                              ),
                              visualDensity: VisualDensity.compact,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              onPressed: () => _setConcentration(value),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolSection(
                  title: phStrings.sectionResult,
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
  const _ResultBody({required this.result, required this.type});

  final PhResult result;
  final SolutionType type;

  Color get _accent => switch (result.nature) {
    SolutionNature.acidic => AppColors.error,
    SolutionNature.neutral => AppColors.tertiary,
    SolutionNature.basic => AppColors.primary,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: phStrings.phLabel,
          value: result.ph.toStringAsFixed(2),
          accent: _accent,
          caption: '25 °C · ${phStrings.natureLabel(result.nature)}',
        ),
        const SizedBox(height: 12),
        ToolResultRow(
          label: phStrings.hLabel,
          value: '${formatNumber(result.hydrogenIon, significant: 4)} mol/L',
          icon: Icons.add_circle_outline_rounded,
          valueColor: AppColors.error,
        ),
        ToolResultRow(
          label: phStrings.ohLabel,
          value: '${formatNumber(result.hydroxideIon, significant: 4)} mol/L',
          icon: Icons.remove_circle_outline_rounded,
          valueColor: AppColors.primary,
        ),
        ToolResultRow(
          label: phStrings.pohLabel,
          value: result.poh.toStringAsFixed(2),
          icon: Icons.straighten_rounded,
        ),
        ToolResultRow(
          label: phStrings.solutionTypeLabel,
          value: phStrings.typeLabel(type),
          icon: Icons.science_outlined,
        ),
        const SizedBox(height: 10),
        ToolFormulaBox(
          formula: type == SolutionType.strongAcid
              ? phStrings.formulaAcid
              : phStrings.formulaBase,
        ),
        const SizedBox(height: 10),
        ToolNoteBox(text: phStrings.note),
      ],
    );
  }
}
