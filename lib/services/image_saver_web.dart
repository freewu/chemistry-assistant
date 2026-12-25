import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'saved_image.dart';

export 'saved_image.dart';

/// Web：交给浏览器下载（Blob + a[download]），落盘位置由浏览器设置决定。
Future<SavedImage> savePngImage(String fileName, Uint8List bytes) async {
  final blob = web.Blob(
    <web.BlobPart>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/png'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = fileName;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return SavedImage(fileName: fileName, location: '', inBrowser: true);
}
