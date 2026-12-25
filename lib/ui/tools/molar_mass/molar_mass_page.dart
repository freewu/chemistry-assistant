import 'package:flutter/material.dart';

import '../../../core/formula.dart';
import '../../../core/numbers.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/formula_error.dart';
import '../widgets/tool_bars.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result.dart';
import 'molar_mass_strings.dart';

/// 摩尔质量计算页：输入化学式，实时给出摩尔质量、元素组成与质量分数。
class MolarMassPage extends StatefulWidget {
  const MolarMassPage({super.key});

  @override
  State<MolarMassPage> createState() => _MolarMassPageState();
}

class _MolarMassPageState extends State<MolarMassPage> with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('molar_mass');
  late final TextEditingController _formula = _draft.controller(
    'formula',
    'H2O',
  );

  static const List<({String formula, String zh, String en})> _examples = [
    (formula: 'H2O', zh: '水', en: 'Water'),
    (formula: 'H2SO4', zh: '硫酸', en: 'Sulfuric acid'),
    (formula: 'C6H12O6', zh: '葡萄糖', en: 'Glucose'),
    (formula: 'CuSO4·5H2O', zh: '胆矾', en: 'Copper sulfate pentahydrate'),
    (formula: 'NaOH', zh: '烧碱', en: 'Caustic soda'),
    (formula: 'CaCO3', zh: '碳酸钙', en: 'Calcium carbonate'),
  ];

  @override
  void dispose() {
    _formula.dispose();
    super.dispose();
  }

  void _setExample(String formula) {
    _formula.value = TextEditingValue(
      text: formula,
      selection: TextSelection.collapsed(offset: formula.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final input = _formula.text.trim();
    MolarMassResult? result;
    String? error;
    if (input.isNotEmpty) {
      try {
        result = computeMolarMass(input);
      } on FormulaException catch (e) {
        error = formulaErrorText(e);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(molarMassStrings.title),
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
                  title: molarMassStrings.sectionInput,
                  icon: Icons.edit_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ToolTextField(
                        label: molarMassStrings.formulaLabel,
                        controller: _formula,
                        hint: molarMassStrings.formulaHint,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        molarMassStrings.examplesLabel,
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
                          for (final example in _examples)
                            ActionChip(
                              label: Text(
                                '${example.formula} · ${appLanguage == AppLanguage.en ? example.en : example.zh}',
                                style: const TextStyle(fontSize: 11.5),
                              ),
                              visualDensity: VisualDensity.compact,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              onPressed: () => _setExample(example.formula),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolSection(
                  title: molarMassStrings.sectionResult,
                  icon: Icons.calculate_outlined,
                  child: input.isEmpty
                      ? ToolEmptyHint(
                          icon: Icons.science_outlined,
                          text: molarMassStrings.emptyHint,
                        )
                      : error != null
                      ? ToolErrorBox(message: error)
                      : _ResultBody(result: result!),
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

  final MolarMassResult result;

  @override
  Widget build(BuildContext context) {
    final components = result.components;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: molarMassStrings.molarMassLabel,
          value: formatNumber(result.molarMass, significant: 5),
          unit: 'g/mol',
          accent: AppColors.secondary,
          caption:
              '${molarMassStrings.relativeMassCaption} · '
              '${molarMassStrings.totalAtoms(result.totalAtoms)}',
        ),
        const SizedBox(height: 16),
        Text(
          molarMassStrings.compositionTitle,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        SegmentedBar(
          height: 8,
          radius: 4,
          segments: [
            for (final component in components)
              RatioSegment(
                value: component.massPercent,
                color: component.element.category.color,
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final component in components)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: component.element.category.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  '${component.element.symbol} ${component.element.name}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '×${component.count}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${formatNumber(component.massPercent, significant: 4)}%',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      '${formatNumber(component.mass, significant: 4)} g/mol',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        ToolNoteBox(text: molarMassStrings.note),
      ],
    );
  }
}
