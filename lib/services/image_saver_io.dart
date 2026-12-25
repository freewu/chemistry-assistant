import 'dart:io';

import 'package:flutter/services.dart';

import 'saved_image.dart';

export 'saved_image.dart';

/// 相册 / 下载目录的平台通道（实现在 `android/.../MainActivity.kt`）。
const MethodChannel _mediaStoreChannel = MethodChannel(
  'chemistry_assistant/media_store',
);

/// 桌面 / 移动端：把 PNG 写入系统目录。
///
/// - Android 优先交给 MediaStore，保存到相册 `Pictures/chemistry-assistant`；
/// - 桌面端优先保存到「图片」目录，其次「下载」目录，再退回用户主目录；
/// - 平台通道不可用时退回系统临时目录。
Future<SavedImage> savePngImage(String fileName, Uint8List bytes) async {
  if (Platform.isAndroid) {
    final saved = await _saveToMediaStore(fileName, bytes);
    if (saved != null) return saved;
  }
  final dir = Directory(defaultImageDirectory());
  await dir.create(recursive: true);
  final target = _uniqueFile(dir, fileName);
  await target.writeAsBytes(bytes, flush: true);
  return SavedImage(
    fileName: target.uri.pathSegments.last,
    location: target.path,
    canReveal: !Platform.isAndroid && !Platform.isIOS,
  );
}

/// 默认保存目录。
String defaultImageDirectory() {
  if (Platform.isAndroid || Platform.isIOS) {
    return Directory.systemTemp.path;
  }
  final env = Platform.environment;
  final home = env['USERPROFILE'] ?? env['HOME'] ?? '';
  if (home.isEmpty) return Directory.systemTemp.path;
  final candidates = <String>[
    _join(home, 'Pictures'),
    // 中文 Windows 是「下载」，英文系统是 Downloads，两个都试
    _join(home, '下载'),
    _join(home, 'Downloads'),
    home,
  ];
  for (final candidate in candidates) {
    if (Directory(candidate).existsSync()) return candidate;
  }
  return Directory.systemTemp.path;
}

Future<SavedImage?> _saveToMediaStore(String fileName, Uint8List bytes) async {
  final Map<String, String>? result;
  try {
    result = await _mediaStoreChannel.invokeMapMethod<String, String>(
      'saveImage',
      <String, Object>{
        'bytes': bytes,
        'fileName': fileName,
        'mimeType': 'image/png',
      },
    );
  } on MissingPluginException {
    return null;
  } on PlatformException {
    // 没有权限或被系统拒绝：退回应用目录，至少文件还在。
    return null;
  }
  final location = result?['location'];
  if (location == null || location.isEmpty) return null;
  return SavedImage(
    fileName: fileName,
    location: location,
    displayPath: result!['displayPath'],
  );
}

String _join(String dir, String name) {
  final separator = Platform.pathSeparator;
  final trimmed = dir.endsWith(separator)
      ? dir.substring(0, dir.length - separator.length)
      : dir;
  return '$trimmed$separator$name';
}

/// 重名时追加序号：`table.png` → `table (1).png`。
File _uniqueFile(Directory dir, String fileName) {
  final dot = fileName.lastIndexOf('.');
  final base = dot <= 0 ? fileName : fileName.substring(0, dot);
  final extension = dot <= 0 ? '' : fileName.substring(dot);
  var candidate = File(_join(dir.path, fileName));
  var index = 1;
  while (candidate.existsSync()) {
    candidate = File(_join(dir.path, '$base ($index)$extension'));
    index++;
  }
  return candidate;
}
