import '../data/elements.dart';
import 'app_language.dart';

/// 应用级固定文案：导航、设置、工具页与本页公共提示。
///
/// 界面文案集中在这里，方便多语言切换；工具自己的文案放在
/// `lib/ui/tools/<tool>/<tool>_strings.dart`。
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  static const AppStrings _zhHans = AppStrings(AppLanguage.zhHans);
  static const AppStrings _enStrings = AppStrings(AppLanguage.en);

  /// 按语言取文案表。
  static AppStrings of(AppLanguage language) =>
      language == AppLanguage.en ? _enStrings : _zhHans;

  // ---------------------------------------------------------------- 应用 / 导航
  String get appTitle => _l('化学助手', 'Chemistry Assistant');
  String get appTagline =>
      _l('元素周期表 · 化学计算工具', 'Periodic Table · Chemistry Calculators');
  String get navElements => _l('元素表', 'Elements');
  String get navTools => _l('工具', 'Tools');
  String get navSettings => _l('设置', 'Settings');

  // ---------------------------------------------------------------- 公用
  String get copy => _l('复制', 'Copy');
  String get copied => _l('已复制', 'Copied');
  String get close => _l('关闭', 'Close');
  String get clear => _l('清除', 'Clear');
  String get reset => _l('重置', 'Reset');
  String get cancel => _l('取消', 'Cancel');
  String get save => _l('保存', 'Save');
  String get unknown => _l('未知', 'Unknown');
  String get input => _l('输入', 'Input');
  String get result => _l('结果', 'Result');
  String get formulaHint => _l('计算公式', 'Formula');

  // ---------------------------------------------------------------- 元素表
  String get periodicTitle => _l('元素周期表', 'Periodic Table');
  String get periodicSubtitle => _l('118 种化学元素', '118 chemical elements');
  String get searchHint =>
      _l('搜索元素（符号 / 名称 / 序号）', 'Search elements (symbol, name, number)');
  String searchCount(int count) => _l('找到 $count 个元素', 'Found $count elements');
  String get searchEmpty => _l('没有找到匹配的元素', 'No matching elements');
  String get modeCategory => _l('分类', 'Categories');
  String get modeTemperature => _l('温度物态', 'State at temperature');
  String get modeAtomicRadius => _l('原子半径', 'Atomic radius');
  String get modeElectronegativity => _l('电负性', 'Electronegativity');
  String get modeIonizationEnergy => _l('电离能', 'Ionization energy');
  String periodicModeLabel(PeriodicViewMode mode) => switch (mode) {
    PeriodicViewMode.category => modeCategory,
    PeriodicViewMode.temperature => modeTemperature,
    PeriodicViewMode.atomicRadius => modeAtomicRadius,
    PeriodicViewMode.electronegativity => modeElectronegativity,
    PeriodicViewMode.ionizationEnergy => modeIonizationEnergy,
  };

  String get filterAll => _l('全部', 'All');
  String get filterClear => _l('清除筛选', 'Clear filters');
  String get temperatureLabel => _l('温度', 'Temperature');
  String temperatureValue(int celsius) => '$celsius °C';
  String get stateSolid => _l('固态', 'Solid');
  String get stateLiquid => _l('液态', 'Liquid');
  String get stateGas => _l('气态', 'Gas');
  String get stateUnknown => _l('未知', 'Unknown');
  String get scaleLow => _l('低', 'Low');
  String get scaleHigh => _l('高', 'High');
  String get viewTable => _l('周期表', 'Table');
  String get viewList => _l('列表', 'List');
  String get quizToggle => _l('默写模式', 'Quiz mode');
  String get quizHideBoth => _l('隐藏符号和名称', 'Hide symbol and name');
  String get quizHideSymbol => _l('只隐藏符号', 'Hide symbol only');
  String get quizHideName => _l('只隐藏名称', 'Hide name only');
  String get quizRevealHint =>
      _l('点击元素格子揭开答案', 'Tap a tile to reveal the answer');
  String quizProgress(int revealed, int total) =>
      _l('已揭开 $revealed / $total', 'Revealed $revealed / $total');
  String get quizReset => _l('全部重新隐藏', 'Hide all again');
  String get exportImage => _l('导出图片', 'Export image');
  String get exportTitle => _l('导出元素周期表', 'Export periodic table');
  String get exportPreviewHint => _l(
    '将按当前着色模式导出完整周期表，可直接打印或插入课件。',
    'Exports the complete periodic table in the current color mode, ready to print or use in slides.',
  );
  String get exportSave => _l('保存为图片', 'Save as image');
  String get exportSaved => _l('图片已保存', 'Image saved');
  String exportSavedAt(String path) => _l('已保存到：$path', 'Saved to: $path');
  String get exportDownloaded => _l('已开始下载图片', 'Download started');
  String get exportFailed => _l('导出失败，请重试', 'Export failed, please try again');
  String get exportRendering => _l('正在生成图片…', 'Rendering image…');
  String get exportNormalSubtitle =>
      _l('118 种化学元素完整版', 'Complete 118-element periodic table');
  String get exportQuizSubtitle =>
      _l('请在空白处填写对应的元素信息', 'Fill in the missing element information');
  String get exportNormalNote => _l(
    '说明：此周期表包含 118 种化学元素，按原子序数排列，镧系和锕系元素单独列出。',
    'Note: This periodic table includes all 118 elements in atomic-number order, with lanthanides and actinides shown separately.',
  );
  String get exportQuizNote => _l(
    '填写说明：请在每个格子中填写元素符号和中文名称，填写完毕后可对照完整版核对。',
    "Instructions: fill in each element's symbol and name, then check against the complete table.",
  );
  String get lanthanideName => _l('镧系', 'Lanthanides');
  String get actinideName => _l('锕系', 'Actinides');
  String get lanthanideRange => '57-71';
  String get actinideRange => '89-103';
  String get labelCategory => _l('分类', 'Category');
  String get labelPeriod => _l('周期', 'Period');
  String get labelGroup => _l('族', 'Group');
  String get labelElectronConfig => _l('电子构型', 'Electron configuration');
  String get labelElectronegativity => _l('电负性', 'Electronegativity');
  String get labelMeltingPoint => _l('熔点', 'Melting point');
  String get labelBoilingPoint => _l('沸点', 'Boiling point');
  String get labelAtomicRadius => _l('原子半径', 'Atomic radius');
  String get labelIonizationEnergy => _l('电离能', 'Ionization energy');
  String get labelElectronAffinity => _l('电子亲和能', 'Electron affinity');
  String get labelDensity => _l('密度', 'Density');
  String get labelCrystalStructure => _l('晶体结构', 'Crystal structure');
  String get labelOxidationStates => _l('氧化态', 'Oxidation states');
  String get labelDiscoveryYear => _l('发现年份', 'Discovered');
  String get labelIsotopes => _l('同位素', 'Isotopes');
  String get labelCAS => _l('CAS 号', 'CAS number');
  String get labelStateAtTemp => _l('当前物态', 'State at current temperature');
  String get labelAtomicMass => _l('相对原子质量', 'Relative atomic mass');
  String get elementDetailTitle => _l('元素详情', 'Element details');
  String get elementPropertiesTitle => _l('元素属性', 'Properties');
  String get elementDescriptionTitle => _l('元素简介', 'Overview');
  String get periodName => _l('周期', 'period');
  String get groupName => _l('族', 'group');
  String get temperatureStateTitle =>
      _l('当前温度下的物态', 'State at this temperature');
  String temperatureStateNote(int celsius) =>
      _l('在 $celsius °C 时，该元素为', 'At $celsius °C, this element is');
  String get tapElementHint =>
      _l('点击元素格子查看详细信息', 'Tap an element tile for details');
  String get gridScrollHint =>
      _l('左右滑动查看完整周期表', 'Swipe sideways to see the full table');

  // ---------------------------------------------------------------- 工具页
  String get toolsTitle => _l('工具', 'Tools');
  String get toolsOffline =>
      _l('全部工具本地计算，离线可用', 'All tools run locally and work offline');
  String toolsCount(int count) => _l('$count 个工具', '$count tools');
  String get toolsPinned => _l('置顶工具', 'Pinned tools');
  String get toolsOthers => _l('全部工具', 'All tools');
  String pinnedCount(int count, int limit) => '$count / $limit';
  String toolPinLimit(int limit) => _l(
    '最多置顶 $limit 个工具，可在设置页调整',
    'Up to $limit pinned tools, adjustable in Settings',
  );
  String get pinTool => _l('置顶', 'Pin');
  String get unpinTool => _l('取消置顶', 'Unpin');
  String get toolPin => _l('置顶此工具', 'Pin this tool');
  String get toolUnpin => _l('取消置顶', 'Unpin this tool');

  // ---------------------------------------------------------------- 设置页
  String get settingsTitle => _l('设置', 'Settings');
  String get settingsAppearance => _l('外观', 'Appearance');
  String get settingsAppearanceHint => _l(
    '跟随系统时，会随系统的浅色 / 深色模式自动切换。',
    'In Follow system mode, switches automatically with the system light / dark appearance.',
  );
  String get themeSystem => _l('跟随系统', 'Follow system');
  String get themeLight => _l('浅色', 'Light');
  String get themeDark => _l('深色', 'Dark');
  String get settingsPeriodicSection => _l('元素表', 'Periodic table');
  String get settingsPeriodicMode => _l('默认着色模式', 'Default color mode');
  String get settingsPeriodicModeHint => _l(
    '元素表页面的默认着色方式；在元素表页面切换后也会记住。',
    'The initial coloring mode for the periodic table; switching it on the page is also remembered.',
  );
  String get settingsToolsSection => _l('工具', 'Tools');
  String get settingsPinnedLimit => _l('最多置顶数量', 'Pin limit');
  String get settingsPinnedLimitHint => _l(
    '工具卡片右上角的图钉可以把常用工具置顶，置顶数量可调（2 ~ 5 个）。',
    'Use the pin on a tool card to keep frequently used tools on top. The limit is adjustable (2–5).',
  );
  String settingsPinnedLimitOption(int value) => _l('$value 个', '$value');
  String get settingsLanguage => _l('语言', 'Language');
  String get settingsLanguageHint => _l(
    '界面语言会同时切换工具文案与元素名称。',
    'Changing the language also updates tool text and element names.',
  );
  String get languageSystem => _l('跟随系统', 'Follow system');
  String get languageChinese => '简体中文';
  String get languageEnglish => 'English';
  String get settingsAbout => _l('关于', 'About');
  String get settingsAboutDesc => _l(
    '化学助手是一款面向化学教学的离线工具应用：内置 118 种元素的交互式周期表（支持搜索、分类筛选、温度物态模拟、物理化学属性着色、默写练习与图片导出），并提供摩尔质量、方程式配平、溶液浓度、物质的量、理想气体、pH 等常用化学计算工具。',
    'Chemistry Assistant is an offline toolkit for chemistry teaching: it includes an interactive periodic table of all 118 elements (search, category filters, temperature-based states, property coloring, quiz mode and image export) plus calculators for molar mass, equation balancing, solution concentration, amount of substance, ideal gas law and pH.',
  );
  String get settingsAboutVersion => _l('版本', 'Version');
  String get settingsAboutData => _l('元素数据', 'Element data');
  String get settingsAboutDataValue => _l(
    '参考 GeekIt 在线元素周期表整理，共 118 种元素',
    'Adapted from the GeekIt online periodic table, 118 elements',
  );
  String get settingsAboutOffline => _l('离线可用', 'Offline');
  String get settingsAboutOfflineValue => _l(
    '所有计算与数据均在本地完成，不上传任何内容',
    'All calculations and data stay on this device; nothing is uploaded',
  );
  String get settingsFootnote => _l(
    '化学助手 · 仅供教学与学习参考',
    'Chemistry Assistant · For teaching and study reference',
  );
  String get settingsResetDrafts => _l('清除工具输入记录', 'Clear tool input history');
  String get settingsResetDraftsHint => _l(
    '工具页会自动记住上次填写的输入，清除后全部恢复默认值。',
    'Tools remember your last input; clearing this restores all defaults.',
  );
  String get settingsResetDraftsDone =>
      _l('已清除工具输入记录', 'Tool input history cleared');

  // ---------------------------------------------------------------- 系统托盘
  String get trayShow => _l('显示主窗口', 'Show window');
  String get trayAppearance => _l('系统外观', 'Appearance');
  String get trayLanguage => _l('系统语言', 'Language');
  String get trayExit => _l('退出', 'Quit');
}
