import 'package:flutter/material.dart';

import '../../../core/numbers.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_result.dart';
import 'gas_law.dart';
import 'gas_law_strings.dart';

/// 理想气体状态方程页：PV = nRT，已知任意三项求另一项。
class GasLawPage extends StatefulWidget {
  const GasLawPage({super.key});

  @override
  State<GasLawPage> createState() => _GasLawPageState();
}

class _GasLawPageState extends State<GasLawPage> with AppAppearanceAware {
  final ToolDraft _draft = ToolDraft('gas_law');

  late GasUnknown _unknown =
      _draft.enumOf('unknown', GasUnknown.values) ?? GasUnknown.volume;

  late final TextEditingController _pressure = _draft.controller(
    'pressure',
    '101.325',
  );
  late final TextEditingController _volume = _draft.controller(
    'volume',
    '22.4',
  );
  late final TextEditingController _amount = _draft.controller('amount', '1');
  late final TextEditingController _temperature = _draft.controller(
    'temperature',
    '0',
  );

  @override
  void dispose() {
    _pressure.dispose();
    _volume.dispose();
    _amount.dispose();
    _temperature.dispose();
    super.dispose();
  }

  void _selectUnknown(GasUnknown unknown) {
    if (unknown == _unknown) return;
    _draft.setEnum('unknown', unknown);
    setState(() => _unknown = unknown);
  }

  Widget _knownField(
    GasUnknown quantity,
    String label,
    TextEditingController controller,
    String suffix, {
    bool allowNegative = false,
  }) {
    if (quantity == _unknown) {
      return _UnknownField(label: label);
    }
    return ToolNumberField(
      label: label,
      controller: controller,
      suffix: suffix,
      allowNegative: allowNegative,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildResult() {
    double? read(GasUnknown quantity, TextEditingController controller) {
      if (quantity == _unknown) return 0;
      return parseNumber(controller.text);
    }

    final knownControllers = <(GasUnknown, TextEditingController)>[
      (GasUnknown.pressure, _pressure),
      (GasUnknown.volume, _volume),
      (GasUnknown.amount, _amount),
      (GasUnknown.temperature, _temperature),
    ].where((entry) => entry.$1 != _unknown).toList();

    if (knownControllers.any((entry) => entry.$2.text.trim().isEmpty)) {
      return ToolEmptyHint(
        icon: Icons.air_outlined,
        text: gasLawStrings.emptyHint,
      );
    }

    final pressure = read(GasUnknown.pressure, _pressure);
    final volume = read(GasUnknown.volume, _volume);
    final amount = read(GasUnknown.amount, _amount);
    final temperature = read(GasUnknown.temperature, _temperature);

    if (_unknown != GasUnknown.temperature &&
        temperature != null &&
        temperature <= -273.15) {
      return ToolErrorBox(message: gasLawStrings.errorTemperature);
    }
    if (!_validKnown(GasUnknown.pressure, pressure) ||
        !_validKnown(GasUnknown.volume, volume) ||
        !_validKnown(GasUnknown.amount, amount) ||
        !_validKnown(GasUnknown.temperature, temperature)) {
      return ToolErrorBox(message: gasLawStrings.errorInvalid);
    }

    final result = solveGasLaw(
      unknown: _unknown,
      pressureKpa: pressure ?? 0,
      volumeLiters: volume ?? 0,
      amountMol: amount ?? 0,
      temperatureCelsius: temperature ?? 0,
    );
    if (result == null) {
      return ToolErrorBox(message: gasLawStrings.errorInvalid);
    }
    return _ResultBody(result: result, unknown: _unknown);
  }

  bool _validKnown(GasUnknown quantity, double? value) {
    if (quantity == _unknown) return true;
    if (value == null || !value.isFinite) return false;
    if (quantity == GasUnknown.temperature) return value > -273.15;
    return value > 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(gasLawStrings.title),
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
                  title: gasLawStrings.sectionInput,
                  icon: Icons.tune_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ToolModeChips<GasUnknown>(
                        values: GasUnknown.values,
                        selected: _unknown,
                        labelOf: gasLawStrings.unknownLabel,
                        onChanged: _selectUnknown,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _knownField(
                              GasUnknown.pressure,
                              gasLawStrings.pressureLabel,
                              _pressure,
                              'kPa',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _knownField(
                              GasUnknown.volume,
                              gasLawStrings.volumeLabel,
                              _volume,
                              'L',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _knownField(
                              GasUnknown.amount,
                              gasLawStrings.amountLabel,
                              _amount,
                              'mol',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _knownField(
                              GasUnknown.temperature,
                              gasLawStrings.temperatureLabel,
                              _temperature,
                              '°C',
                              allowNegative: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ToolSection(
                  title: gasLawStrings.sectionResult,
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

/// 待求量在输入区占位，保持两列布局稳定。
class _UnknownField extends StatelessWidget {
  const _UnknownField({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
        ),
        const SizedBox(height: 5),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigher,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome_outlined,
                size: 15,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 7),
              Text(
                gasLawStrings.unknownBadge,
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.result, required this.unknown});

  final GasResult result;
  final GasUnknown unknown;

  @override
  Widget build(BuildContext context) {
    final (label, value, unit) = switch (unknown) {
      GasUnknown.volume => (
        gasLawStrings.resultVolume,
        formatNumber(result.volumeLiters, significant: 4),
        'L',
      ),
      GasUnknown.amount => (
        gasLawStrings.resultAmount,
        formatNumber(result.amountMol, significant: 4),
        'mol',
      ),
      GasUnknown.pressure => (
        gasLawStrings.resultPressure,
        formatNumber(result.pressureKpa, significant: 4),
        'kPa',
      ),
      GasUnknown.temperature => (
        gasLawStrings.resultTemperature,
        formatNumber(result.temperatureCelsius, significant: 4),
        '°C',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolResultHeadline(
          label: label,
          value: value,
          unit: unit,
          accent: AppColors.warning,
        ),
        const SizedBox(height: 12),
        ToolResultRow(
          label: gasLawStrings.pressureLabel,
          value: '${formatNumber(result.pressureKpa, significant: 4)} kPa',
          icon: Icons.speed_rounded,
        ),
        ToolResultRow(
          label: gasLawStrings.volumeLabel,
          value: '${formatNumber(result.volumeLiters, significant: 4)} L',
          icon: Icons.crop_square_rounded,
        ),
        ToolResultRow(
          label: gasLawStrings.amountLabel,
          value: '${formatNumber(result.amountMol, significant: 4)} mol',
          icon: Icons.blur_on_rounded,
        ),
        ToolResultRow(
          label: gasLawStrings.temperatureLabel,
          value:
              '${formatNumber(result.temperatureCelsius, significant: 4)} °C',
          icon: Icons.thermostat_rounded,
        ),
        ToolResultRow(
          label: gasLawStrings.temperatureKelvinLabel,
          value: '${formatNumber(result.temperatureKelvin, significant: 4)} K',
          icon: Icons.device_thermostat_rounded,
        ),
        const SizedBox(height: 10),
        ToolFormulaBox(formula: gasLawStrings.formula),
        const SizedBox(height: 10),
        ToolNoteBox(text: gasLawStrings.note),
        const SizedBox(height: 8),
        ToolNoteBox(text: gasLawStrings.noteIdeal),
      ],
    );
  }
}
