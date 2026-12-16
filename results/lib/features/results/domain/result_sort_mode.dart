import 'race_result.dart';
import 'split_def.dart';

enum ResultSortMode { cumulative, split }

/// The time used by the list, distribution and regression for one selection.
/// A missing endpoint or independent leg makes the entire interval unknown.
int? resultTimeMs(
  RaceResult result,
  String? splitId,
  SplitRangeSelection? range,
  ResultSortMode mode,
) {
  if (range != null) {
    if (range.isIndependent) {
      return combinedSplitLegMs(result, range.includedSplitIds);
    }
    final end = result.splitValues[range.toSplitId]?.cumMs;
    final fromId = range.fromSplitId;
    if (mode == ResultSortMode.cumulative) return end;
    final start = fromId == null ? 0 : result.splitValues[fromId]?.cumMs;
    if (start == null || start < 0 || end == null || end <= start) return null;
    return end - start;
  }
  if (splitId == null) return result.totalMs;
  return switch (mode) {
    ResultSortMode.cumulative => result.splitValues[splitId]?.cumMs,
    ResultSortMode.split => effectiveSplitLegMs(result, splitId),
  };
}
