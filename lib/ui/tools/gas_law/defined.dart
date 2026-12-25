import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'gas_law_lang.dart';
import 'gas_law_page.dart';

Widget _builder(BuildContext context) => const GasLawPage();

/// 「理想气体状态方程」的工具卡片元数据。
ToolInfo get gasLawTool => ToolInfo(
  id: 'gas_law',
  text: kGasLawText,
  icon: Icons.air_rounded,
  color: AppColors.warning,
  builder: _builder,
);
