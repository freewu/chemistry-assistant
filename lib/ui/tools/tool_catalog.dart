import 'concentration/defined.dart';
import 'equation/defined.dart';
import 'gas_law/defined.dart';
import 'molar_mass/defined.dart';
import 'mole/defined.dart';
import 'ph/defined.dart';
import 'tool_info.dart';

export 'tool_info.dart';

/// 全部内置工具，顺序即工具页展示顺序。
///
/// 每项元数据都在各自目录的 `defined.dart` 里声明，这里只负责汇总。
/// 用 getter 而不是 `final` 变量：卡片配色取自 [AppColors]，而顶层 `final`
/// 只在首次访问时求值，切到浅色主题后颜色就会停在旧配色上。
List<ToolInfo> get kTools => List.unmodifiable(<ToolInfo>[
  molarMassTool,
  equationTool,
  concentrationTool,
  moleTool,
  gasLawTool,
  phTool,
]);

/// 按 id 查找工具，找不到返回 null。
ToolInfo? toolById(String id) {
  for (final tool in kTools) {
    if (tool.id == id) return tool;
  }
  return null;
}
