import 'package:flutter_test/flutter_test.dart';
import 'package:results/features/results/domain/race_result.dart';
import 'package:results/features/results/domain/result_sort_mode.dart';
import 'package:results/features/results/domain/split_def.dart';
import 'package:results/features/results/presentation/result_distribution.dart';
import 'package:results/features/results/presentation/results_table.dart';

void main() {
  test('list and plots agree on legacy and authoritative leg times', () {
    final legacy = _row('legacy', current: true);
    final unknown = _row('unknown', authoritative: true);
    final explicit = _row(
      'explicit',
      authoritative: true,
      leg: 1300,
      total: 4800,
    );
    final dnf = _row('dnf', status: 'DNF');

    int? leg(ResultTableRow row) =>
        resultTimeMs(row.result, 'last', null, ResultSortMode.split);
    expect(leg(legacy), 1600);
    expect(leg(unknown), isNull);
    expect(leg(explicit), 1300);

    final data = _distribution([legacy, unknown, explicit, dnf]);
    expect(data.values, [1600, 1300]);
    expect(data.currentAthleteValue, 1600);
    expect(data.regression!.points.map((point) => (point.x, point.y)), [
      (4500, 1600),
      (4800, 1300),
    ]);
  });

  test('an incomplete interval never falls back to the last leg', () {
    const range = SplitRangeSelection(fromSplitId: 'first', toSplitId: 'last');
    expect(_distribution([_row('start', start: 0)], range: range).values, [
      3600,
    ]);
    for (final start in [null, -100, 3600, 4000]) {
      final row = _row('runner', start: start, leg: 900);
      expect(
        resultTimeMs(row.result, 'last', range, ResultSortMode.split),
        isNull,
      );
      expect(
        resultTimeMs(row.result, 'last', range, ResultSortMode.cumulative),
        3600,
      );
      expect(_distribution([row], range: range).values, isEmpty);
    }
  });

  for (final (metric, field, positive) in [
    ('misses', 'missesTotal', 2),
    ('penalty', 'penaltyTimeMs', 1200),
  ]) {
    test('zero $metric counts in the distribution, marker and regression', () {
      final data = _distribution([
        _row('clean', analysis: {field: 0}, current: true),
        _row('two', analysis: {field: positive}, total: 5000),
        _row('unknown'),
      ], metric: metric);
      expect(data.values, [0, positive]);
      expect(data.currentAthleteValue, 0);
      expect(data.regression!.points.map((point) => (point.x, point.y)), [
        (4500, 0),
        (5000, positive),
      ]);
    });
  }

  test(
    'a missing column falls back to ski but invalid values never switch columns',
    () {
      final rows = [
        _row('valid', analysis: {'skiTimeMs': 3100, 'shootingTimeMs': 800}),
        _row('zero', analysis: {'skiTimeMs': 0, 'shootingTimeMs': 1000}),
        _row('dnf', status: 'DNF', analysis: {'missesTotal': 3}),
      ];
      expect(_distribution(rows, metric: 'range:4').values, [3100]);
      expect(_distribution(rows, metric: 'misses').values, isEmpty);
    },
  );
}

ResultDistributionData _distribution(
  List<ResultTableRow> rows, {
  SplitRangeSelection? range,
  String? metric,
}) => buildResultDistribution(
  tableRows: rows,
  analysisClassId: 'one',
  visibleSplits: const [],
  isBiathlonSplit: metric != null,
  activeSplitId: 'last',
  splitRange: range,
  sortMode: ResultSortMode.split,
  biathlonSortKey: metric ?? 'ski',
).data;

ResultTableRow _row(
  String name, {
  bool current = false,
  bool authoritative = false,
  int? start = 2000,
  int? leg,
  int total = 4500,
  Map<String, int>? analysis,
  String status = 'TIME',
}) => ResultTableRow(
  result: RaceResult.fromMap(name, {
    'name': name,
    'totalMs': total,
    'status': status,
    'splitLegsAuthoritative': authoritative,
    'timingPoints': [
      if (start != null) {'setupUid': 'first', 'cumMs': start},
      {'setupUid': 'last', 'cumMs': 3600, 'legMs': ?leg},
    ],
    'analysis': ?analysis,
  }),
  classId: 'one',
  className: 'One',
  color: null,
  originalPlacementLabel: '',
  isCurrentAthlete: current,
);
