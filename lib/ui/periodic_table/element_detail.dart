import 'package:flutter/material.dart' hide Element;

import '../../data/elements.dart';
import '../../l10n/app_i18n.dart';
import '../../theme/app_theme.dart';
import 'periodic_logic.dart';
import 'periodic_strings.dart';

/// 元素详情内容：元素卡片、当前温度物态与属性列表。
///
/// 宽屏下作为右侧（或左侧）详情面板内容，窄屏下放进底部弹层。
class ElementDetailContent extends StatelessWidget {
  const ElementDetailContent({
    super.key,
    required this.element,
    required this.mode,
    required this.temperature,
  });

  final Element element;
  final PeriodicViewMode mode;
  final double temperature;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.active.isDark;
    final categoryColor = element.category.color;
    final accent = readableAccent(categoryColor);
    final state = element.stateAt(temperature);
    final stateColor = elementStateColor(state);
    final stateAccent = readableAccent(stateColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                categoryColor.withValues(alpha: isDark ? 0.26 : 0.16),
                AppColors.surface,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: categoryColor.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '#${element.number} · ${periodLabel(element.period)}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      '${t.labelAtomicMass} ${element.mass}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    element.symbol,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 42,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          elementName(element),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          elementSecondaryName(element),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  categoryLabel(element.category),
                  style: TextStyle(
                    color: accent,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                elementDescription(element),
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: stateColor.withValues(alpha: isDark ? 0.12 : 0.1),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: stateColor.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.thermostat_rounded, size: 15, color: stateAccent),
              const SizedBox(width: 6),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text: '${t.temperatureStateNote(temperature.round())} ',
                      ),
                      TextSpan(
                        text: stateLabel(state),
                        style: TextStyle(
                          color: stateAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              t.elementPropertiesTitle,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _PropertyRow(
          label: t.labelCategory,
          value: categoryLabel(element.category),
        ),
        _PropertyRow(label: t.labelPeriod, value: periodLabel(element.period)),
        _PropertyRow(
          label: t.labelGroup,
          value: element.isFBlock
              ? (appLanguage == AppLanguage.en
                    ? '${element.group} (${element.category == ElementCategory.lanthanide ? t.lanthanideName : t.actinideName})'
                    : '${element.group}（${element.category == ElementCategory.lanthanide ? t.lanthanideName : t.actinideName}）')
              : groupLabel(element.group),
        ),
        _PropertyRow(
          label: t.labelElectronConfig,
          value: element.electronConfig,
        ),
        _PropertyRow(
          label: t.labelElectronegativity,
          value: localizedPropertyValue(element.electronegativity),
        ),
        _PropertyRow(
          label: t.labelMeltingPoint,
          value: localizedPropertyValue(element.meltingPoint),
        ),
        _PropertyRow(
          label: t.labelBoilingPoint,
          value: localizedPropertyValue(element.boilingPoint),
        ),
        _PropertyRow(
          label: t.labelAtomicRadius,
          value: localizedPropertyValue(element.atomicRadius),
        ),
        _PropertyRow(
          label: t.labelIonizationEnergy,
          value: localizedPropertyValue(element.ionizationEnergy),
        ),
        _PropertyRow(
          label: t.labelElectronAffinity,
          value: localizedPropertyValue(element.electronAffinity),
        ),
        _PropertyRow(
          label: t.labelDensity,
          value: localizedPropertyValue(element.density),
        ),
        _PropertyRow(
          label: t.labelCrystalStructure,
          value: localizedPropertyValue(element.crystalStructure),
        ),
        _PropertyRow(
          label: t.labelOxidationStates,
          value: localizedPropertyValue(element.oxidationStates),
        ),
        _PropertyRow(
          label: t.labelDiscoveryYear,
          value: localizedPropertyValue(element.discoveryYear),
        ),
        _PropertyRow(
          label: t.labelIsotopes,
          value: localizedPropertyValue(element.isotopes),
        ),
        _PropertyRow(
          label: t.labelCAS,
          value: localizedPropertyValue(element.casNumber),
        ),
      ],
    );
  }
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 74,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
