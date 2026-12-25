import 'package:flutter/foundation.dart';

/// 一次 PNG 导出的保存结果。
@immutable
class SavedImage {
  const SavedImage({
    required this.fileName,
    required this.location,
    this.displayPath,
    this.inBrowser = false,
    this.canReveal = false,
  });

  /// 实际落盘的文件名（重名时会追加序号）。
  final String fileName;

  /// 落盘位置：桌面端为绝对路径，Android 为 MediaStore URI；浏览器下载时为空。
  final String location;

  /// 更友好的位置描述（如 `Pictures/chemistry-assistant/xxx.png`）。
  final String? displayPath;

  /// 是否由浏览器下载管理器接管。
  final bool inBrowser;

  /// 能否在文件管理器中定位。
  final bool canReveal;

  /// 展示给用户的保存位置。
  String get displayLocation =>
      inBrowser ? fileName : (displayPath ?? location);
}
