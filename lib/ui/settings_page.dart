import 'package:flutter/material.dart';

import '../data/elements.dart';
import '../l10n/app_i18n.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'tools/widgets/tool_select.dart';
import 'widgets/settings_card.dart';

/// 应用版本号，与 pubspec.yaml 的 version 保持一致。
const String kAppVersion = '1.0.0';

/// 「设置」页：主题模式、元素表默认着色模式、置顶工具数量与关于。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(),
                  const SizedBox(height: 14),
                  SettingsCard(
                    icon: Icons.palette_outlined,
                    title: t.settingsAppearance,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            for (final mode in AppThemeMode.values) ...[
                              if (mode != AppThemeMode.values.first)
                                const SizedBox(width: 8),
                              Expanded(
                                child: _ModeTile(
                                  mode: mode,
                                  selected: controller.themeMode == mode,
                                  onTap: () => controller.setThemeMode(mode),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.settingsAppearanceHint,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SettingsCard(
                    icon: Icons.translate_rounded,
                    title: t.settingsLanguage,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _LanguageTile(
                                key: const Key('settings-language-system'),
                                icon: Icons.settings_suggest_rounded,
                                label: t.languageSystem,
                                selected: controller.language == null,
                                onTap: () => controller.setLanguage(null),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _LanguageTile(
                                key: const Key('settings-language-zhHans'),
                                icon: Icons.translate_rounded,
                                label: t.languageChinese,
                                selected:
                                    controller.language == AppLanguage.zhHans,
                                onTap: () =>
                                    controller.setLanguage(AppLanguage.zhHans),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _LanguageTile(
                                key: const Key('settings-language-en'),
                                icon: Icons.language_rounded,
                                label: t.languageEnglish,
                                selected: controller.language == AppLanguage.en,
                                onTap: () =>
                                    controller.setLanguage(AppLanguage.en),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.settingsLanguageHint,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SettingsCard(
                    icon: Icons.grid_on_rounded,
                    title: t.settingsPeriodicSection,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ToolSelect<PeriodicViewMode>(
                          key: const Key('settings-periodic-mode'),
                          label: t.settingsPeriodicMode,
                          value: controller.periodicViewMode,
                          items: PeriodicViewMode.values,
                          labelOf: t.periodicModeLabel,
                          onChanged: controller.setPeriodicViewMode,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.settingsPeriodicModeHint,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SettingsCard(
                    icon: Icons.push_pin_outlined,
                    title: t.settingsToolsSection,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ToolSelect<int>(
                          key: const Key('settings-pinned-limit'),
                          label: t.settingsPinnedLimit,
                          value: controller.pinnedLimit,
                          items: SettingsController.pinnedLimitOptions,
                          labelOf: t.settingsPinnedLimitOption,
                          onChanged: controller.setPinnedLimit,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.push_pin_rounded,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                t.pinnedCount(
                                  controller.pinnedTools.length,
                                  controller.pinnedLimit,
                                ),
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.settingsPinnedLimitHint,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            key: const Key('settings-reset-drafts'),
                            onPressed: () async {
                              await controller.clearAllToolDrafts();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(t.settingsResetDraftsDone),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                            },
                            icon: const Icon(
                              Icons.restart_alt_rounded,
                              size: 16,
                            ),
                            label: Text(
                              t.settingsResetDrafts,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.settingsResetDraftsHint,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SettingsCard(
                    icon: Icons.info_outline_rounded,
                    title: t.settingsAbout,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t.settingsAboutDesc,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: t.settingsAboutVersion,
                          value: kAppVersion,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: t.settingsAboutData,
                          value: t.settingsAboutDataValue,
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(
                          label: t.settingsAboutOffline,
                          value: t.settingsAboutOfflineValue,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.settingsFootnote,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.settings_rounded, size: 19, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          t.settingsTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            t.appTagline,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (mode) {
      AppThemeMode.system => (Icons.brightness_auto_rounded, t.themeSystem),
      AppThemeMode.light => (Icons.light_mode_rounded, t.themeLight),
      AppThemeMode.dark => (Icons.dark_mode_rounded, t.themeDark),
    };
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: Key('settings-theme-${mode.code}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.55)
                  : AppColors.outline,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 68,
          child: Text(
            label,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.55)
                  : AppColors.outline,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
