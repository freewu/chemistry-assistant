import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/equation_balancer.dart';
import '../../../core/formula.dart';
import '../../../data/elements.dart';
import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/formula_error.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result.dart';
import 'equation_strings.dart';

/// 化学方程式配平页：输入方程式，自动配平并校验原子守恒。
class EquationPage extends StatefulWidget {
  const EquationPage({super.key});

  @override
  State<EquationPage> createState() => _EquationPageState();
}

class _EquationPageState extends State<EquationPage> with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('equation');
  late final TextEditingController _equation = _draft.controller(
    'equation',
    'H2 + O2 -> H2O',
  );

  static const List<({String zh, String en, String equation})> _examples = [
    (zh: '氢气燃烧', en: 'Hydrogen combustion', equation: 'H2 + O2 -> H2O'),
    (
      zh: '还原氧化铁',
      en: 'Iron oxide reduction',
      equation: 'Fe2O3 + CO -> Fe + CO2',
    ),
    (zh: '丙烷燃烧', en: 'Propane combustion', equation: 'C3H8 + O2 -> CO2 + H2O'),
    (
      zh: '酸碱中和',
      en: 'Acid-base neutralization',
      equation: 'NaOH + H2SO4 -> Na2SO4 + H2O',
    ),
    (
      zh: '氯酸钾分解',
      en: 'Potassium chlorate decomposition',
      equation: 'KClO3 -> KCl + O2',
    ),
  ];

  @override
  void dispose() {
    _equation.dispose();
    super.dispose();
  }

  void _setExample(String equation) {
    _equation.value = TextEditingValue(
      text: equation,
      selection: TextSelection.collapsed(offset: equation.length),
    );
    setState(() {});
  }

  EquationBalanceResult? _balance() {
    try {
      return balanceEquation(_equation.text);
    } on EquationException catch (e) {
      throw _balanceMessage(e);
    } on FormulaException catch (e) {
      throw formulaErrorText(e);
    }
  }

  String _balanceMessage(EquationException e) {
    return switch (e.error) {
      EquationError.empty => equationStrings.emptyHint,
      EquationError.missingArrow => equationStrings.missingArrow,
      EquationError.emptySide => equationStrings.emptySide,
      EquationError.emptySpecies => equationStrings.emptySpecies(
        e.detail ?? '',
      ),
      EquationError.duplicateSpecies => equationStrings.duplicateSpecies(
        e.detail ?? '',
      ),
      EquationError.noSolution => equationStrings.noSolution,
      EquationError.multipleSolutions => equationStrings.multipleSolutions,
    };
  }

  @override
  Widget build(BuildContext context) {
    final input = _equation.text.trim();
    EquationBalanceResult? result;
    String? error;
    if (input.isNotEmpty) {
      try {
        result = _balance();
      } on String catch (message) {
        error = message;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(equationStrings.title),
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
                  title: equationStrings.sectionInput,
                  icon: Icons.edit_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ToolTextField(
                        label: equationStrings.equationLabel,
                        controller: _equation,
                        hint: equationStrings.equationHint,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        equationStrings.examplesLabel,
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
                                appLanguage == AppLanguage.en
                                    ? example.en
                                    : example.zh,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                              visualDensity: VisualDensity.compact,
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              onPressed: () => _setExample(example.equation),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolSection(
                  title: equationStrings.sectionResult,
                  icon: Icons.calculate_outlined,
                  child: input.isEmpty
                      ? ToolEmptyHint(
                          icon: Icons.balance_outlined,
                          text: equationStrings.emptyHint,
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

  final EquationBalanceResult result;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: result.equation));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(t.copied), duration: const Duration(seconds: 2)),
      );
  }

  Map<String, int> _sideCounts(List<String> species, List<int> coefficients) {
    final counts = <String, int>{};
    for (var i = 0; i < species.length; i++) {
      final atoms = parseFormula(species[i]).atoms;
      for (final entry in atoms.entries) {
        counts[entry.key] =
            (counts[entry.key] ?? 0) + entry.value * coefficients[i];
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final left = _sideCounts(result.reactants, result.reactantCoefficients);
    final right = _sideCounts(result.products, result.productCoefficients);
    final symbols = left.keys.toSet().union(right.keys.toSet()).toList()
      ..sort((a, b) {
        final na = elementBySymbol(a)?.number ?? 999;
        final nb = elementBySymbol(b)?.number ?? 999;
        return na.compareTo(nb);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                equationStrings.balancedEquationLabel,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _copy(context),
              icon: const Icon(Icons.copy_rounded, size: 14),
              label: Text(
                equationStrings.copyEquation,
                style: const TextStyle(fontSize: 11.5),
              ),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigher,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          child: SelectableText(
            result.equation,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              height: 1.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          equationStrings.coefficientTitle,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < result.reactants.length; i++)
          ToolResultRow(
            label: '${equationStrings.reactantLabel} · ${result.reactants[i]}',
            value: equationStrings.coefficient(result.reactantCoefficients[i]),
            valueColor: AppColors.primary,
          ),
        for (var i = 0; i < result.products.length; i++)
          ToolResultRow(
            label: '${equationStrings.productLabel} · ${result.products[i]}',
            value: equationStrings.coefficient(result.productCoefficients[i]),
            valueColor: AppColors.tertiary,
          ),
        const SizedBox(height: 14),
        Text(
          equationStrings.conservationTitle,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final symbol in symbols)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.tertiary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: AppColors.tertiary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      symbol,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${left[symbol] ?? 0} = ${right[symbol] ?? 0}',
                      style: TextStyle(
                        color: AppColors.tertiary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 13,
                      color: AppColors.tertiary,
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        ToolNoteBox(text: equationStrings.note),
      ],
    );
  }
}
