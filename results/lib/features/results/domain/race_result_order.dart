import 'race_result.dart';

int _numbers(int? a, int? b) {
  if (a == b) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return a.compareTo(b);
}

/// Orders results by status, rank, time and name, with missing numbers last.
int compareRaceResults(
  RaceResult a,
  RaceResult b, {
  bool useFinishRank = false,
}) {
  final status = a.statusSortOrder.compareTo(b.statusSortOrder);
  if (status != 0) return status;
  final rank = _numbers(
    (useFinishRank ? a.finishRank : a.classificationRank) ?? a.rank,
    (useFinishRank ? b.finishRank : b.classificationRank) ?? b.rank,
  );
  if (rank != 0) return rank;
  final time = _numbers(a.totalMs, b.totalMs);
  return time != 0 ? time : _byName(a, b);
}

/// Stage lists and tables sort on the selected metric, not the finish rank.
/// Rank-only classifications retain their official order.
int compareResultValues(RaceResult a, RaceResult b, int? valueA, int? valueB) {
  final status = a.statusSortOrder.compareTo(b.statusSortOrder);
  if (status != 0) return status;
  final value = _numbers(valueA, valueB);
  if (value != 0) return value;
  final classification = _numbers(
    a.isFinished ? a.classificationRank : null,
    b.isFinished ? b.classificationRank : null,
  );
  return classification != 0 ? classification : _byName(a, b);
}

int _byName(RaceResult a, RaceResult b) {
  final name = a.name.compareTo(b.name);
  return name != 0 ? name : a.id.compareTo(b.id);
}

/// Each distinct value gets the position of its first occurrence (1, 1, 3).
Map<int, int> ranksForSortedValues(Iterable<int> sortedValues) {
  final ranks = <int, int>{};
  for (final (index, value) in sortedValues.indexed) {
    ranks[value] ??= index + 1;
  }
  return ranks;
}

Map<T, int> ranksByTime<T>(Map<T, int> times) {
  final ranks = ranksForSortedValues(times.values.toList()..sort());
  return times.map((key, time) => MapEntry(key, ranks[time]!));
}
