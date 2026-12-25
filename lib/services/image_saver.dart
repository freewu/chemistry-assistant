/// 保存导出的 PNG：Web 走浏览器下载，其它平台写入系统图片目录。
///
/// 通过条件导入隔离 `dart:io` 与 `package:web`，Web 构建不会引入文件系统代码。
library;

export 'image_saver_io.dart'
    if (dart.library.js_interop) 'image_saver_web.dart';
