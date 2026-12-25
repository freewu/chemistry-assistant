import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'mole_lang.dart';
import 'mole_page.dart';

Widget _builder(BuildContext context) => const MolePage();

/// 「物质的量换算」的工具卡片元数据。
ToolInfo get moleTool => ToolInfo(
  id: 'mole',
  text: kMoleText,
  icon: Icons.bubble_chart_rounded,
  color: AppColors.violet,
  builder: _builder,
);
