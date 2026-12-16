import 'package:flutter/material.dart' show Color;

import '../domain/result_sort_mode.dart';
import '../domain/result_split_analysis.dart';
import '../domain/split_def.dart';
import 'result_measure.dart';
import 'results_table.dart';

export '../domain/result_split_analysis.dart'
    show ResultSplitAnalysisData, ResultSplitAnalysisPoint;

class ResultDistributionData {
  const ResultDistributionData({
    required this.title,
    required this.values,
    required this.formatValue,
    this.regression,
    this.regressionTargets = const [],
    this.splitAnalysis,
    this.currentAthleteValue,
    this.currentAthleteLabel = 'Din tid',
  });

  final String title;
  final List<int> values;
  final String Function(int value) formatValue;
  final ResultRegressionData? regression;
  final List<ResultRegressionTarget> regressionTargets;
  final ResultSplitAnalysisData? splitAnalysis;
  final int? currentAthleteValue;
  final String currentAthleteLabel;

  bool get hasDistribution => values.length >= 2;
  bool get hasRegression => regression?.hasEnoughData ?? false;
  bool get hasSplitAnalysis => splitAnalysis?.hasEnoughData ?? false;
  bool get hasEnoughData =>
      hasDistribution || hasRegression || hasSplitAnalysis;
}

class ResultRegressionData {
  const ResultRegressionData({
    required this.title,
    required this.subjectLabel,
    required this.xLabel,
    required this.yLabel,
    required this.points,
    required this.formatX,
    required this.formatY,
  });

  final String title;
  final String subjectLabel;
  final String xLabel;
  final String yLabel;
  final List<ResultRegressionPoint> points;
  final String Function(int value) formatX;
  final String Function(int value) formatY;

  bool get hasEnoughData => points.length >= 2;
}

class ResultRegressionTarget {
  const ResultRegressionTarget({
    required this.key,
    required this.label,
    required this.regression,
  });

  final String key;
  final String label;
  final ResultRegressionData regression;
}

class ResultRegressionPoint {
  const ResultRegressionPoint({
    required this.x,
    required this.y,
    required this.label,
    this.color,
    this.isCurrentAthlete = false,
  });

  final int x;
  final int y;
  final String label;
  final Color? color;
  final bool isCurrentAthlete;
}

/// Build the histogram and regression from the same per-row measurements.
/// A list selection keeps the named split, while the default axes describe
/// the kind of time (cumulative, interval or single leg).
({ResultMeasure subject, ResultDistributionData data}) buildResultDistribution({
  required List<ResultTableRow> tableRows,
  required String analysisClassId,
  required List<SplitOption> visibleSplits,
  required bool isBiathlonSplit,
  required String? activeSplitId,
  required SplitRangeSelection? splitRange,
  required ResultSortMode sortMode,
  required String biathlonSortKey,
  ResultMeasure? comparisonTarget,
}) {
  final results = tableRows.map((row) => row.result);
  final (measures: metrics, selected: biathlonMeasure) = biathlonMeasures(
    results,
    biathlonSortKey,
  );
  final mode = splitRange?.isIndependent == true
      ? ResultSortMode.split
      : sortMode;
  final splitId = splitRange?.toSplitId ?? activeSplitId;
  final timeLabel = switch (mode) {
    ResultSortMode.split when splitRange?.isIndependent == true =>
      'Valgte splittider',
    ResultSortMode.split => splitRange == null ? 'Splittid' : 'Intervalltid',
    ResultSortMode.cumulative => splitId == null ? 'Sluttid' : 'Rangert tid',
  };
  final subject = isBiathlonSplit
      ? biathlonMeasure ??
            ResultMeasure('empty', 'Skiskytinganalyse', (_) => null)
      : ResultMeasure(
          'time',
          _splitLabel(visibleSplits, splitId, splitRange, mode, timeLabel),
          (result) => resultTimeMs(result, splitId, splitRange, mode),
        );
  final label = isBiathlonSplit ? subject.label : timeLabel;
  final values = <ResultTableRow, int>{
    for (final row in tableRows) row: ?subject.graphValue(row.result),
  };

  ResultRegressionData? regression(
    ResultMeasure target, {
    bool selected = false,
  }) {
    final finish = target.key == 'finish';
    // The cumulative view plots cumulative time against finish time. An
    // explicitly selected comparison always puts the target on the x axis.
    final swap =
        finish && !isBiathlonSplit && mode == ResultSortMode.cumulative;
    final points = <ResultRegressionPoint>[];
    for (final entry in values.entries) {
      final row = entry.key;
      if (!selected && (row.result.totalMs ?? 0) <= 0) continue;
      final other = target.graphValue(row.result);
      if (other == null) continue;
      points.add(
        ResultRegressionPoint(
          x: swap ? entry.value : other,
          y: swap ? other : entry.value,
          label: row.result.name,
          color: row.color,
          isCurrentAthlete: row.isCurrentAthlete,
        ),
      );
    }
    if (points.length < 2) return null;
    final subjectLabel = selected ? subject.label : label;
    return ResultRegressionData(
      title:
          'Regresjon: $subjectLabel mot ${finish ? 'sluttid' : target.label}',
      subjectLabel: subjectLabel,
      xLabel: swap ? subjectLabel : target.label,
      yLabel: swap ? target.label : subjectLabel,
      points: points,
      formatX: swap ? subject.format : target.format,
      formatY: swap ? target.format : subject.format,
    );
  }

  final finish = ResultMeasure('finish', 'Sluttid', (result) => result.totalMs);
  final baseline = regression(finish);
  final selected = comparisonTarget == null
      ? null
      : regression(comparisonTarget, selected: true);
  final data = ResultDistributionData(
    title: 'Fordeling: $label',
    values: values.values.toList(),
    formatValue: subject.format,
    currentAthleteLabel: subject.isTime ? 'Din tid' : 'Din verdi',
    currentAthleteValue: values.entries
        .where((entry) => entry.key.isCurrentAthlete)
        .firstOrNull
        ?.value,
    regression: selected ?? baseline,
    regressionTargets: [
      if (baseline != null) ...[
        ResultRegressionTarget(
          key: finish.key,
          label: finish.label,
          regression: baseline,
        ),
        for (final metric in metrics)
          if (metric.key != subject.key)
            if (regression(metric) case final fit?)
              ResultRegressionTarget(
                key: metric.key,
                label: metric.label,
                regression: fit,
              ),
      ],
      if (selected != null)
        ResultRegressionTarget(
          key: 'selected',
          label: comparisonTarget!.label,
          regression: selected,
        ),
    ],
    splitAnalysis: buildResultSplitAnalysis(
      tableRows
          .where((row) => row.classId == analysisClassId)
          .map((row) => row.result),
      visibleSplits: visibleSplits,
    ),
  );
  return (subject: subject, data: data);
}

String _splitLabel(
  List<SplitOption> splits,
  String? splitId,
  SplitRangeSelection? range,
  ResultSortMode mode,
  String fallback,
) {
  final selected = splits.where((s) => s.id == splitId).firstOrNull;
  if (range != null) {
    if (range.isIndependent) return 'Valgte splittider';
    final from = splits.where((s) => s.id == range.fromSplitId).firstOrNull;
    return '${from?.label ?? 'Start'}–${selected?.label ?? range.toSplitId}';
  }
  if (selected?.kind.toLowerCase() == 'finish' &&
      mode == ResultSortMode.cumulative) {
    return 'Sluttid';
  }
  if (selected == null) return fallback;
  return mode == ResultSortMode.split
      ? '${selected.label} (splittid)'
      : selected.label;
}
