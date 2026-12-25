import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../data/elements.dart';
import '../l10n/app_language.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';

/// 当前生效的设置控制器。
///
/// 和 `AppColors` 一样是全局入口：元素表页面与工具页拿不到设置页的构造参数，
/// 靠它读默认着色模式、置顶工具等偏好。
SettingsController? currentSettings;

/// 主题模式：跟随系统、浅色、深色。
enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.code);

  /// 持久化用的稳定标识。
  final String code;

  static AppThemeMode? fromCode(String? code) {
    if (code == null) return null;
    for (final mode in AppThemeMode.values) {
      if (mode.code == code) return mode;
    }
    return null;
  }
}

/// 应用设置：主题模式、元素表默认着色模式、置顶工具与工具输入草稿。
class SettingsController extends ChangeNotifier {
  SettingsController({
    SettingsStore? store,
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.zhHans,
    this.periodicViewMode = PeriodicViewMode.category,
  }) : _store = store ?? defaultStore ?? const SettingsStore();

  /// 测试用：不显式传 `store` 时改用这个存储，免得读写开发机上的真实配置。
  @visibleForTesting
  static SettingsStore? defaultStore;

  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';
  static const String _periodicModeKey = 'periodic_view_mode';
  static const String _pinnedToolsKey = 'pinned_tools';
  static const String _pinnedLimitKey = 'pinned_limit';

  /// 置顶工具数量下限。
  static const int minPinnedTools = 2;

  /// 置顶工具数量上限。
  static const int maxPinnedTools = 5;

  /// 默认最多置顶几个工具。
  static const int defaultPinnedTools = 3;

  /// 置顶数量可选的值（设置页下拉框用）。
  static const List<int> pinnedLimitOptions = <int>[2, 3, 4, 5];

  /// 工具页输入草稿的键前缀，完整键如 `tool.molar_mass`（值是一段 JSON）。
  static const String _draftPrefix = 'tool.';

  /// 语言设为「跟随系统」时落盘的标识。
  static const String languageSystemCode = 'system';

  /// 输入停止后隔多久写盘：打字时每个字符都读改写配置文件太浪费。
  static const Duration _draftDelay = Duration(milliseconds: 400);

  final SettingsStore _store;

  AppThemeMode themeMode;

  /// 界面语言；为 null 时表示跟随系统语言。
  AppLanguage? language;

  /// 当前实际生效的语言：显式选择的语言，或按系统 Locale 解析。
  AppLanguage effectiveLanguage(Locale? platformLocale) =>
      language ?? AppLanguage.fromLocale(platformLocale);

  /// 元素表页面的默认着色模式。
  PeriodicViewMode periodicViewMode;

  /// 置顶的工具 id，显示在工具页最前面。
  final List<String> pinnedTools = <String>[];

  /// 最多能置顶几个工具，取值 2 ~ 5，默认 3，可在设置页调整。
  int pinnedLimit = defaultPinnedTools;

  /// 各工具页上次填的输入（工具 id → 字段 → 值），重新进入时填回。
  final Map<String, Map<String, String>> toolDrafts =
      <String, Map<String, String>>{};

  /// 待写盘的草稿（工具 id → 定时器）。
  final Map<String, Timer> _draftTimers = <String, Timer>{};

  /// 当前主题模式与系统明暗对应的配色。
  AppPalette paletteFor(Brightness platformBrightness) => switch (themeMode) {
    AppThemeMode.light => kLightPalette,
    AppThemeMode.dark => kDarkPalette,
    AppThemeMode.system =>
      platformBrightness == Brightness.dark ? kDarkPalette : kLightPalette,
  };

  /// 读取本地设置；没有存过或读取失败时保持构造时的默认值。
  Future<void> load() async {
    final values = await _store.readAll();
    var changed = false;

    final storedMode = AppThemeMode.fromCode(values[_themeKey]);
    if (storedMode != null && storedMode != themeMode) {
      themeMode = storedMode;
      changed = true;
    }

    final storedLanguage = values[_languageKey];
    if (storedLanguage != null) {
      final next = storedLanguage == languageSystemCode
          ? null
          : AppLanguage.fromCode(storedLanguage);
      if (next != language) {
        language = next;
        changed = true;
      }
    }

    final storedPeriodicMode = _periodicModeFromCode(values[_periodicModeKey]);
    if (storedPeriodicMode != null && storedPeriodicMode != periodicViewMode) {
      periodicViewMode = storedPeriodicMode;
      changed = true;
    }

    final storedPinned = values[_pinnedToolsKey];
    if (storedPinned != null) {
      final ids = <String>[
        for (final id in storedPinned.split(','))
          if (id.trim().isNotEmpty) id.trim(),
      ];
      if (!listEquals(ids, pinnedTools)) {
        pinnedTools
          ..clear()
          ..addAll(ids);
        changed = true;
      }
    }

    final storedLimit = int.tryParse(values[_pinnedLimitKey] ?? '');
    if (storedLimit != null && storedLimit != pinnedLimit) {
      final limit = storedLimit.clamp(minPinnedTools, maxPinnedTools);
      if (limit != pinnedLimit) {
        pinnedLimit = limit;
        changed = true;
      }
    }
    // 数量上限调小后，多出来的置顶项直接丢掉，避免界面上看不到也取消不掉。
    if (pinnedTools.length > pinnedLimit) {
      pinnedTools.removeRange(pinnedLimit, pinnedTools.length);
    }

    for (final entry in values.entries) {
      if (!entry.key.startsWith(_draftPrefix)) continue;
      final id = entry.key.substring(_draftPrefix.length);
      final parsed = _decodeDraft(entry.value);
      if (parsed == null || parsed.isEmpty) continue;
      toolDrafts[id] = parsed;
    }
    if (changed) notifyListeners();
  }

  /// 切换主题模式。
  Future<void> setThemeMode(AppThemeMode mode) async {
    if (mode == themeMode) return;
    themeMode = mode;
    notifyListeners();
    await _store.write(_themeKey, mode.code);
  }

  /// 切换界面语言；传 null 表示跟随系统语言。
  Future<void> setLanguage(AppLanguage? language) async {
    if (language == this.language) return;
    this.language = language;
    notifyListeners();
    await _store.write(_languageKey, language?.code ?? languageSystemCode);
  }

  /// 切换元素表默认着色模式。
  Future<void> setPeriodicViewMode(PeriodicViewMode mode) async {
    if (mode == periodicViewMode) return;
    periodicViewMode = mode;
    notifyListeners();
    await _store.write(_periodicModeKey, mode.name);
  }

  /// 某个工具是否已置顶。
  bool isPinned(String toolId) => pinnedTools.contains(toolId);

  /// 置顶还能再加几个。
  int get pinnedSlotsLeft => pinnedLimit - pinnedTools.length;

  /// 是否已经顶满（再加就得先取消一个）。
  bool get pinnedFull => pinnedTools.length >= pinnedLimit;

  /// 置顶 / 取消置顶某个工具。
  ///
  /// 置顶数已达上限时不再添加，返回 false 让调用方提示用户；
  /// 取消置顶总是成功。
  Future<bool> togglePinned(String toolId) async {
    if (pinnedTools.remove(toolId)) {
      notifyListeners();
      await _store.write(_pinnedToolsKey, pinnedTools.join(','));
      return true;
    }
    if (pinnedFull) return false;
    pinnedTools.add(toolId);
    notifyListeners();
    await _store.write(_pinnedToolsKey, pinnedTools.join(','));
    return true;
  }

  /// 调整最多能置顶几个工具（超出 2 ~ 5 的值会被夹回范围内）。
  Future<void> setPinnedLimit(int limit) async {
    final next = limit.clamp(minPinnedTools, maxPinnedTools);
    if (next == pinnedLimit) return;
    pinnedLimit = next;
    final trimmed = pinnedTools.length > next;
    if (trimmed) pinnedTools.removeRange(next, pinnedTools.length);
    notifyListeners();
    await _store.write(_pinnedLimitKey, '$next');
    if (trimmed) await _store.write(_pinnedToolsKey, pinnedTools.join(','));
  }

  /// 某个工具上次填的输入（字段 → 值），没存过时为空表。
  Map<String, String> toolDraftOf(String toolId) =>
      toolDrafts[toolId] ?? const <String, String>{};

  /// 记下工具页的一个输入字段；`value` 为 null / 空串表示删掉该字段。
  ///
  /// 草稿不通知监听者：输入框自己会重建，没必要让全应用跟着刷新。写盘有
  /// 400 ms 的合并，打字时最多每 400 ms 落一次盘。
  void setToolDraftValue(String toolId, String field, String? value) {
    final draft = toolDrafts.putIfAbsent(toolId, () => <String, String>{});
    final next = (value == null || value.isEmpty) ? null : value;
    if (draft[field] == next) return;
    if (next == null) {
      draft.remove(field);
    } else {
      draft[field] = next;
    }
    if (draft.isEmpty) toolDrafts.remove(toolId);
    _draftTimers.putIfAbsent(
      toolId,
      () => Timer(_draftDelay, () => unawaited(_flushDraft(toolId))),
    );
  }

  /// 清掉某个工具（或其中某个字段）的草稿。
  Future<void> clearToolDraft(String toolId, {String? field}) async {
    final draft = toolDrafts[toolId];
    if (draft == null) return;
    if (field == null) {
      toolDrafts.remove(toolId);
    } else {
      draft.remove(field);
      if (draft.isEmpty) toolDrafts.remove(toolId);
    }
    _draftTimers.remove(toolId)?.cancel();
    await _writeDraft(toolId);
  }

  /// 清掉全部工具输入草稿。
  Future<void> clearAllToolDrafts() async {
    final ids = toolDrafts.keys.toList();
    if (ids.isEmpty) return;
    toolDrafts.clear();
    for (final id in ids) {
      _draftTimers.remove(id)?.cancel();
      await _writeDraft(id);
    }
  }

  /// 把还没写盘的草稿立即写掉。
  Future<void> flushDrafts() async {
    final pending = _draftTimers.keys.toList();
    for (final id in pending) {
      _draftTimers.remove(id)?.cancel();
    }
    for (final id in pending) {
      await _writeDraft(id);
    }
  }

  Future<void> _flushDraft(String toolId) async {
    _draftTimers.remove(toolId)?.cancel();
    await _writeDraft(toolId);
  }

  Future<void> _writeDraft(String toolId) async {
    final draft = toolDrafts[toolId];
    if (draft == null || draft.isEmpty) {
      await _store.write('$_draftPrefix$toolId', '');
    } else {
      await _store.write('$_draftPrefix$toolId', jsonEncode(draft));
    }
  }

  static Map<String, String>? _decodeDraft(String raw) {
    if (raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return <String, String>{
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
      };
    } on Object {
      return null;
    }
  }

  static PeriodicViewMode? _periodicModeFromCode(String? code) {
    if (code == null) return null;
    for (final mode in PeriodicViewMode.values) {
      if (mode.name == code) return mode;
    }
    return null;
  }

  @override
  void dispose() {
    for (final timer in _draftTimers.values) {
      timer.cancel();
    }
    _draftTimers.clear();
    super.dispose();
  }
}
