import 'package:chemistry_assistant/data/elements.dart';
import 'package:chemistry_assistant/ui/periodic_table/periodic_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('元素搜索与筛选', () {
    expect(filterElements(query: '氧').map((e) => e.symbol), ['O']);
    expect(filterElements(query: 'oxygen').map((e) => e.symbol), ['O']);
    expect(filterElements(query: '8').map((e) => e.symbol), contains('O'));
    expect(
      filterElements(category: ElementCategory.nobleGas)
          .every((e) => e.category == ElementCategory.nobleGas),
      isTrue,
    );
    expect(
      filterElements(
        query: 'a',
        category: ElementCategory.actinide,
      ).every((e) => e.category == ElementCategory.actinide),
      isTrue,
    );
    expect(elementMatchesFilters(elementBySymbol('O')!, 'zzz', null), isFalse);
  });

  test('物态计数总计为元素总数', () {
    final counts = stateCountsAt(25);
    expect(
      counts.values.fold<int>(0, (sum, count) => sum + count),
      kElements.length,
    );
    expect(counts[ElementState.solid], greaterThan(0));
    expect(counts[ElementState.gas], greaterThan(0));
  });

  test('着色模式的比例尺与颜色', () {
    expect(periodicScaleOf(PeriodicViewMode.category), isNull);
    expect(periodicScaleOf(PeriodicViewMode.temperature), isNull);

    final radius = periodicScaleOf(PeriodicViewMode.atomicRadius)!;
    expect(radius.min, lessThan(radius.max));
    expect(radius.normalize(radius.min), 0);
    expect(radius.normalize(radius.max), 1);
    expect(radius.normalize(radius.min - 100), 0);
    expect(radius.normalize(radius.max + 100), 1);

    final oxygen = elementBySymbol('O')!;
    final radiusColor = periodicColorOf(
      oxygen,
      PeriodicViewMode.atomicRadius,
      25,
    );
    expect(radiusColor, isNotNull);

    final categoryColor = periodicColorOf(
      oxygen,
      PeriodicViewMode.category,
      25,
    );
    expect(categoryColor, oxygen.category.color);

    final temperatureColor = periodicColorOf(
      oxygen,
      PeriodicViewMode.temperature,
      25,
    );
    expect(temperatureColor, elementStateColor(oxygen.stateAt(25)));
  });

  test('默写模式隐藏规则', () {
    expect(quizHidesSymbol(QuizHideMode.both), isTrue);
    expect(quizHidesName(QuizHideMode.both), isTrue);
    expect(quizHidesSymbol(QuizHideMode.symbol), isTrue);
    expect(quizHidesName(QuizHideMode.symbol), isFalse);
    expect(quizHidesSymbol(QuizHideMode.name), isFalse);
    expect(quizHidesName(QuizHideMode.name), isTrue);
  });
}
