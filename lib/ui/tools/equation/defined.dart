import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'equation_lang.dart';
import 'equation_page.dart';

Widget _builder(BuildContext context) => const EquationPage();

/// 「化学方程式配平」的工具卡片元数据。
ToolInfo get equationTool => ToolInfo(
  id: 'equation',
  text: kEquationText,
  icon: Icons.balance_rounded,
  color: AppColors.orange,
  builder: _builder,
);
