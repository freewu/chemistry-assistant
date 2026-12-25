import '../data/elements.dart';

/// 应用级固定文案：导航、设置、工具页与本页公共提示。
///
/// 界面文案集中在这里，方便后续接入多语言；工具自己的文案放在
/// `lib/ui/tools/<tool>/<tool>_strings.dart`。
class AppStrings {
  const AppStrings();

  // ---------------------------------------------------------------- 应用 / 导航
  String get appTitle => '化学助手';
  String get appTagline => '元素周期表 · 化学计算工具';
  String get navElements => '元素表';
  String get navTools => '工具';
  String get navSettings => '设置';

  // ---------------------------------------------------------------- 公用
  String get copy => '复制';
  String get copied => '已复制';
  String get close => '关闭';
  String get clear => '清除';
  String get reset => '重置';
  String get cancel => '取消';
  String get save => '保存';
  String get unknown => '未知';
  String get input => '输入';
  String get result => '结果';
  String get formulaHint => '计算公式';

  // ---------------------------------------------------------------- 元素表
  String get periodicTitle => '元素周期表';
  String get periodicSubtitle => '118 种化学元素';
  String get searchHint => '搜索元素（符号 / 名称 / 序号）';
  String searchCount(int count) => '找到 $count 个元素';
  String get searchEmpty => '没有找到匹配的元素';
  String get modeCategory => '分类';
  String get modeTemperature => '温度物态';
  String get modeAtomicRadius => '原子半径';
  String get modeElectronegativity => '电负性';
  String get modeIonizationEnergy => '电离能';
  String periodicModeLabel(PeriodicViewMode mode) => switch (mode) {
    PeriodicViewMode.category => modeCategory,
    PeriodicViewMode.temperature => modeTemperature,
    PeriodicViewMode.atomicRadius => modeAtomicRadius,
    PeriodicViewMode.electronegativity => modeElectronegativity,
    PeriodicViewMode.ionizationEnergy => modeIonizationEnergy,
  };

  String get filterAll => '全部';
  String get filterClear => '清除筛选';
  String get temperatureLabel => '温度';
  String temperatureValue(int celsius) => '$celsius °C';
  String get stateSolid => '固态';
  String get stateLiquid => '液态';
  String get stateGas => '气态';
  String get stateUnknown => '未知';
  String get scaleLow => '低';
  String get scaleHigh => '高';
  String get viewTable => '周期表';
  String get viewList => '列表';
  String get quizToggle => '默写模式';
  String get quizHideBoth => '隐藏符号和名称';
  String get quizHideSymbol => '只隐藏符号';
  String get quizHideName => '只隐藏名称';
  String get quizRevealHint => '点击元素格子揭开答案';
  String quizProgress(int revealed, int total) => '已揭开 $revealed / $total';
  String get quizReset => '全部重新隐藏';
  String get exportImage => '导出图片';
  String get exportTitle => '导出元素周期表';
  String get exportPreviewHint => '将按当前着色模式导出完整周期表，可直接打印或插入课件。';
  String get exportSave => '保存为图片';
  String get exportSaved => '图片已保存';
  String exportSavedAt(String path) => '已保存到：$path';
  String get exportDownloaded => '已开始下载图片';
  String get exportFailed => '导出失败，请重试';
  String get exportRendering => '正在生成图片…';
  String get exportNormalSubtitle => '118 种化学元素完整版';
  String get exportQuizSubtitle => '请在空白处填写对应的元素信息';
  String get exportNormalNote => '说明：此周期表包含 118 种化学元素，按原子序数排列，镧系和锕系元素单独列出。';
  String get exportQuizNote => '填写说明：请在每个格子中填写元素符号和中文名称，填写完毕后可对照完整版核对。';
  String get lanthanideName => '镧系';
  String get actinideName => '锕系';
  String get lanthanideRange => '57-71';
  String get actinideRange => '89-103';
  String get labelCategory => '分类';
  String get labelPeriod => '周期';
  String get labelGroup => '族';
  String get labelElectronConfig => '电子构型';
  String get labelElectronegativity => '电负性';
  String get labelMeltingPoint => '熔点';
  String get labelBoilingPoint => '沸点';
  String get labelAtomicRadius => '原子半径';
  String get labelIonizationEnergy => '电离能';
  String get labelElectronAffinity => '电子亲和能';
  String get labelDensity => '密度';
  String get labelCrystalStructure => '晶体结构';
  String get labelOxidationStates => '氧化态';
  String get labelDiscoveryYear => '发现年份';
  String get labelIsotopes => '同位素';
  String get labelCAS => 'CAS 号';
  String get labelStateAtTemp => '当前物态';
  String get labelAtomicMass => '相对原子质量';
  String get elementDetailTitle => '元素详情';
  String get elementPropertiesTitle => '元素属性';
  String get elementDescriptionTitle => '元素简介';
  String get periodName => '周期';
  String get groupName => '族';
  String get temperatureStateTitle => '当前温度下的物态';
  String temperatureStateNote(int celsius) => '在 $celsius °C 时，该元素为';
  String get tapElementHint => '点击元素格子查看详细信息';
  String get gridScrollHint => '左右滑动查看完整周期表';

  // ---------------------------------------------------------------- 工具页
  String get toolsTitle => '工具';
  String get toolsOffline => '全部工具本地计算，离线可用';
  String toolsCount(int count) => '$count 个工具';
  String get toolsPinned => '置顶工具';
  String get toolsOthers => '全部工具';
  String pinnedCount(int count, int limit) => '$count / $limit';
  String toolPinLimit(int limit) => '最多置顶 $limit 个工具，可在设置页调整';
  String get pinTool => '置顶';
  String get unpinTool => '取消置顶';
  String get toolPin => '置顶此工具';
  String get toolUnpin => '取消置顶';

  // ---------------------------------------------------------------- 设置页
  String get settingsTitle => '设置';
  String get settingsAppearance => '外观';
  String get settingsAppearanceHint => '跟随系统时，会随系统的浅色 / 深色模式自动切换。';
  String get themeSystem => '跟随系统';
  String get themeLight => '浅色';
  String get themeDark => '深色';
  String get settingsPeriodicSection => '元素表';
  String get settingsPeriodicMode => '默认着色模式';
  String get settingsPeriodicModeHint => '元素表页面的默认着色方式；在元素表页面切换后也会记住。';
  String get settingsToolsSection => '工具';
  String get settingsPinnedLimit => '最多置顶数量';
  String get settingsPinnedLimitHint => '工具卡片右上角的图钉可以把常用工具置顶，置顶数量可调（2 ~ 5 个）。';
  String settingsPinnedLimitOption(int value) => '$value 个';
  String get settingsAbout => '关于';
  String get settingsAboutDesc =>
      '化学助手是一款面向化学教学的离线工具应用：内置 118 种元素的交互式周期表（支持搜索、分类筛选、温度物态模拟、物理化学属性着色、默写练习与图片导出），并提供摩尔质量、方程式配平、溶液浓度、物质的量、理想气体、pH 等常用化学计算工具。';
  String get settingsAboutVersion => '版本';
  String get settingsAboutData => '元素数据';
  String get settingsAboutDataValue => '参考 GeekIt 在线元素周期表整理，共 118 种元素';
  String get settingsAboutOffline => '离线可用';
  String get settingsAboutOfflineValue => '所有计算与数据均在本地完成，不上传任何内容';
  String get settingsFootnote => '化学助手 · 仅供教学与学习参考';
  String get settingsResetDrafts => '清除工具输入记录';
  String get settingsResetDraftsHint => '工具页会自动记住上次填写的输入，清除后全部恢复默认值。';
  String get settingsResetDraftsDone => '已清除工具输入记录';
}

/// 全局文案入口。
const AppStrings t = AppStrings();
