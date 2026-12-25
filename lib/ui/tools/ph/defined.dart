import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'ph_lang.dart';
import 'ph_page.dart';

Widget _builder(BuildContext context) => const PhPage();

/// 「溶液 pH 计算」的工具卡片元数据。
ToolInfo get phTool => ToolInfo(
  id: 'ph',
  text: kPhText,
  icon: Icons.opacity_rounded,
  color: AppColors.tertiary,
  builder: _builder,
);
