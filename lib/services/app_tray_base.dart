/// 桌面端系统托盘的生命周期接口。
///
/// 非桌面平台（Web、移动端、单元测试）不会创建实例。
abstract class AppTray {
  Future<void> init();
  Future<void> dispose();
}
