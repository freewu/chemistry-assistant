import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../tool_info.dart';
import 'molar_mass_lang.dart';
import 'molar_mass_page.dart';

Widget _builder(BuildContext context) => const MolarMassPage();

/// 「摩尔质量计算」的工具卡片元数据。
ToolInfo get molarMassTool => ToolInfo(
  id: 'molar_mass',
  text: kMolarMassText,
  icon: Icons.science_rounded,
  color: AppColors.secondary,
  builder: _builder,
);
