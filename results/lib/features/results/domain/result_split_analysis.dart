import 'linear_regression.dart';
import 'race_result.dart';
import 'race_result_order.dart';
import 'split_def.dart';

const biathlonSplitId = '__biathlon_analysis__';

class ResultSplitAnalysisData {
  const ResultSplitAnalysisData({required this.points});

  final List<ResultSplitAnalysisPoint> points;

  bool get hasEnoughData => points.length >= 2;
}

class ResultSplitAnalysisPoint {
  const ResultSplitAnalysisPoint({
    required this.splitId,
    required this.label,
    required this.sort,
    required this.timeCorrelation,
    required this.rankCorrelation,
    required this.sampleSize,
  });

  final String splitId;
  final String label;
  final int sort;
  final double timeCorrelation;
  final double rankCorrelation;
  final int sampleSize;
}

/// Builds the split analysis for one class. Compute each leg once and
/// compare with the finish order of the entire class, including runners
/// who have a finish time but are missing that particular split.
ResultSplitAnalysisData? buildResultSplitAnalysis(
  Iterable<RaceResult> results, {
  Iterable<SplitOption>? visibleSplits,
}) {
  final visibleById = visibleSplits == null
      ? null
      : {for (final split in visibleSplits) split.id: split};
  final finishTimes = <String, int>{};
  final splitDefinitions = <String, SplitValue>{};
  final legs = <String, Map<String, int>>{};
  for (final result in results) {
    final totalMs = result.totalMs;
    if (!result.isFinished || totalMs == null || totalMs <= 0) continue;
    finishTimes[result.id] = totalMs;
    for (final split in result.splitValues.values) {
      if (visibleById != null && !visibleById.containsKey(split.id)) continue;
      if (_isExcludedFromSplitAnalysis(split, visibleById?[split.id])) continue;
      final legMs = effectiveSplitLegMs(result, split.id);
      if (legMs == null || legMs <= 0) continue;
      splitDefinitions[split.id] ??= split;
      (legs[split.id] ??= {})[result.id] = legMs;
    }
  }

  if (finishTimes.length < 2) return null;
  final finishRanks = ranksByTime(finishTimes);
  final points = <ResultSplitAnalysisPoint>[];
  for (final split in splitDefinitions.values) {
    final times = legs[split.id]!;
    if (times.length < 2) continue;
    final timeFit = linearRegression(
      times.entries.map((e) => (e.value, finishTimes[e.key]!)),
    );
    if (timeFit == null) continue;
    final splitRanks = ranksByTime(times);
    final rankFit = linearRegression(
      splitRanks.entries.map((e) => (e.value, finishRanks[e.key]!)),
    );
    if (rankFit == null) continue;
    points.add(
      ResultSplitAnalysisPoint(
        splitId: split.id,
        label: visibleById?[split.id]?.label ?? split.label,
        sort: visibleById?[split.id]?.sort ?? split.sort,
        timeCorrelation: timeFit.correlation.abs(),
        rankCorrelation: rankFit.correlation.abs(),
        sampleSize: times.length,
      ),
    );
  }

  points.sort((left, right) {
    final bySort = left.sort.compareTo(right.sort);
    return bySort != 0 ? bySort : left.label.compareTo(right.label);
  });
  final preferredExitRounds = <int>{};
  for (final point in points) {
    final round =
        _shootingExitRound(point.label) ??
        _shootingExitRound(splitDefinitions[point.splitId]?.label ?? '');
    if (round != null) preferredExitRounds.add(round);
  }
  final visiblePoints = points.where((point) {
    final round =
        _shootingOutRound(point.label) ??
        _shootingOutRound(splitDefinitions[point.splitId]?.label ?? '');
    return round == null || !preferredExitRounds.contains(round);
  }).toList();
  return visiblePoints.length < 2
      ? null
      : ResultSplitAnalysisData(points: visiblePoints);
}

int? _shootingExitRound(String label) {
  final match = RegExp(
    r'^US0*(\d+)$',
    caseSensitive: false,
  ).firstMatch(label.trim());
  return match == null ? null : int.tryParse(match.group(1)!);
}

int? _shootingOutRound(String label) {
  final match = RegExp(
    r'^UTS0*(\d+)$',
    caseSensitive: false,
  ).firstMatch(label.trim());
  return match == null ? null : int.tryParse(match.group(1)!);
}

bool _isExcludedFromSplitAnalysis(SplitValue split, SplitOption? visible) {
  final kind = split.kind.trim().toLowerCase();
  final visibleKind = visible?.kind.trim().toLowerCase();
  return split.id == biathlonSplitId ||
      split.id == relayLegFinishSplitId ||
      kind == 'analysis' ||
      kind == 'finish' ||
      visibleKind == 'analysis' ||
      visibleKind == 'finish';
}
