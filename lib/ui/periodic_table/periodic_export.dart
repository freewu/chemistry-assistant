import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../data/elements.dart';
import '../../l10n/app_strings.dart';
import '../../services/image_saver.dart';
import '../../theme/app_theme.dart';
import 'periodic_logic.dart';
import 'periodic_strings.dart';
import 'periodic_tile.dart';

/// 导出图片的固定画布宽度。
const double kExportCanvasWidth = 1120;

/// 导出预览与最终 PNG 共用的完整周期表画布。
class PeriodicExportCanvas extends StatelessWidget {
  const PeriodicExportCanvas({
    super.key,
    required this.mode,
    required this.temperature,
    this.quizHide,
  });

  final PeriodicViewMode mode;
  final double temperature;

  /// 默写练习导出时传入隐藏方式；普通导出为 null。
  final QuizHideMode? quizHide;

  @override
  Widget build(BuildContext context) {
    final isQuiz = quizHide != null;
    final isDark = AppColors.active.isDark;
    final counts = stateCountsAt(temperature);
    return ColoredBox(
      color: AppColors.background,
      child: SizedBox(
        width: kExportCanvasWidth,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                    child: Icon(
                      Icons.science_rounded,
                      color: AppColors.onPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.periodicTitle,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isQuiz
                              ? t.exportQuizSubtitle
                              : t.exportNormalSubtitle,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Center(
                  child: PeriodicGrid(
                    mode: mode,
                    temperature: temperature,
                    quizMode: isQuiz,
                    quizHide: quizHide ?? QuizHideMode.both,
                    quizRevealed: const <int>{},
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!isQuiz || quizHide != QuizHideMode.both) ...[
                _buildLegend(mode, temperature, counts, isDark),
                const SizedBox(height: 14),
              ],
              Container(
                height: 1,
                color: AppColors.outline.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 10),
              Text(
                isQuiz ? t.exportQuizNote : t.exportNormalNote,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(
    PeriodicViewMode mode,
    double temperature,
    Map<ElementState, int> counts,
    bool isDark,
  ) {
    final scale = periodicScaleOf(mode);
    if (scale != null) {
      return Row(
        children: [
          Text(
            t.periodicModeLabel(mode),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 9,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: LinearGradient(colors: [scale.low, scale.high]),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${scale.lowLabel} ~ ${scale.highLabel}',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
          ),
        ],
      );
    }
    if (mode == PeriodicViewMode.temperature) {
      return Wrap(
        spacing: 14,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${t.modeTemperature} · ${t.temperatureValue(temperature.round())}',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final state in ElementState.values)
            _LegendDot(
              color: readableAccent(elementStateColor(state)),
              dotColor: elementStateColor(state),
              label: '${stateLabel(state)} ${counts[state] ?? 0}',
            ),
        ],
      );
    }
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final category in ElementCategory.values)
          _LegendDot(
            color: readableAccent(category.color),
            dotColor: category.color,
            label: categoryLabel(category),
          ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.dotColor,
    required this.label,
  });

  final Color color;
  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: color, fontSize: 10.5)),
      ],
    );
  }
}

/// 打开导出预览弹窗：展示周期表预览，并保存为 PNG 图片。
Future<void> showPeriodicExportDialog(
  BuildContext context, {
  required PeriodicViewMode mode,
  required double temperature,
  QuizHideMode? quizHide,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) =>
        _ExportDialog(mode: mode, temperature: temperature, quizHide: quizHide),
  );
}

class _ExportDialog extends StatefulWidget {
  const _ExportDialog({
    required this.mode,
    required this.temperature,
    required this.quizHide,
  });

  final PeriodicViewMode mode;
  final double temperature;
  final QuizHideMode? quizHide;

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('export boundary missing');
      final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) throw StateError('png encode failed');
      final Uint8List bytes = byteData.buffer.asUint8List();
      final fileName = widget.quizHide == null
          ? 'periodic-table.png'
          : 'periodic-table-quiz.png';
      final saved = await savePngImage(fileName, bytes);
      if (!mounted) return;
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved.inBrowser
                  ? t.exportDownloaded
                  : t.exportSavedAt(saved.displayLocation),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t.exportFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 19,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.exportTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    tooltip: t.close,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                t.exportPreviewHint,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.outline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(10),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return FittedBox(
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topLeft,
                          child: RepaintBoundary(
                            key: _boundaryKey,
                            child: PeriodicExportCanvas(
                              mode: widget.mode,
                              temperature: widget.temperature,
                              quizHide: widget.quizHide,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 15,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _error!,
                      style: TextStyle(color: AppColors.error, fontSize: 11.5),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(t.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const Key('export-save-button'),
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_rounded, size: 17),
                    label: Text(_saving ? t.exportRendering : t.exportSave),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
