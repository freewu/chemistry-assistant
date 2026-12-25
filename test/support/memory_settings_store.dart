import 'package:chemistry_assistant/services/settings_store.dart';

/// 测试用内存存储：不读写真实配置文件。
class MemorySettingsStore extends SettingsStore {
  MemorySettingsStore([Map<String, String>? initial])
    : values = <String, String>{...?initial};

  final Map<String, String> values;

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.of(values);

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
