import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'concentration_lang.dart';
import 'concentration_page.dart';

Widget _builder(BuildContext context) => const ConcentrationPage();

/// 「溶液浓度计算」的工具卡片元数据。
ToolInfo get concentrationTool => ToolInfo(
  id: 'concentration',
  text: kConcentrationText,
  icon: Icons.water_drop_rounded,
  color: AppColors.primary,
  builder: _builder,
);
