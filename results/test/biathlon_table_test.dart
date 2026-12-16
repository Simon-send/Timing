import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:results/app/app_theme.dart';
import 'package:results/features/results/domain/race_result.dart';
import 'package:results/features/results/presentation/biathlon_table.dart';
import 'package:results/features/results/presentation/results_table.dart';
import 'package:results/features/settings/domain/user_settings.dart';

void main() {
  Future<void> showTable(
    WidgetTester tester,
    List<ResultTableRow> rows, {
    String search = '',
    String sortKey = 'ski',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        home: Scaffold(
          body: BiathlonTable(
            rows: rows,
            searchQuery: search,
            sortKey: sortKey,
            onSortKeyChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('mobile keeps ski as the default when a range is missing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 820));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final rows = [
      for (final (name, ski, shooting) in [
        ('Alfa', 100000, 30000),
        ('Beta', 120000, 20000),
        ('Zero', 0, 40000),
        ('Negative', -100, 50000),
      ])
        _row(
          RaceResult.fromMap(name, {
            'name': name,
            'clubName': 'Nord',
            'bib': 'bib-$name',
            'totalMs': ski + shooting,
            'analysis': {
              'skiTimeMs': ski,
              'shootingTimeMs': shooting,
              if (ski <= 0) 'skiRank': 1,
            },
          }),
          name,
        ),
    ];
    await showTable(tester, rows, sortKey: 'range:4');
    expect(find.text('1(Alfa)'), findsOneWidget);
    expect(find.text('2(Beta)'), findsOneWidget);
    expect(find.text('1(Zero)'), findsNothing);
    expect(find.text('1(Negative)'), findsNothing);
    expect(find.text('-'), findsNWidgets(4));
    expect(
      tester.getTopLeft(find.text('Alfa')).dy,
      lessThan(tester.getTopLeft(find.text('Beta')).dy),
    );
    expect(
      tester.getTopLeft(find.text('SKYTETID')).dx,
      lessThan(tester.getTopLeft(find.text('SKITID')).dx),
    );
  });

  testWidgets(
    'ranks across classes before search and keeps ties in name order',
    (tester) async {
      final rows = [
        for (final (name, time, classId, rank) in [
          ('Beta', 100000, 'b', 1),
          ('Alfa', 100000, 'a', 1),
          ('Celia', 200000, 'b', 2),
        ])
          _row(
            _result(
              id: 'bib-$name',
              name: name,
              skiTimeMs: time,
              skiRank: rank,
            ),
            name,
            classId: classId,
          ),
      ];
      await showTable(tester, rows);
      expect(
        tester.getTopLeft(find.text('Alfa')).dy,
        lessThan(tester.getTopLeft(find.text('Beta')).dy),
      );
      expect(find.text('1(Alfa)'), findsOneWidget);
      expect(find.text('1(Beta)'), findsOneWidget);
      expect(find.text('3(Celia)'), findsOneWidget);

      await showTable(tester, rows, search: 'Celia');
      expect(find.text('Alfa'), findsNothing);
      expect(find.text('3(Celia)'), findsOneWidget);
    },
  );

  testWidgets('uses persisted ski ranks in the biathlon result list', (
    tester,
  ) async {
    final fasterByTime = _result(
      id: 'faster-by-time',
      name: 'Faster by time',
      skiTimeMs: 100000,
      skiRank: 2,
    );
    final slowerByTime = _result(
      id: 'slower-by-time',
      name: 'Slower by time',
      skiTimeMs: 200000,
      skiRank: 3,
    );

    await showTable(tester, [
      _row(fasterByTime, 'FAST'),
      _row(slowerByTime, 'SLOW'),
    ]);
    expect(find.text('2(FAST)'), findsOneWidget);
    expect(find.text('3(SLOW)'), findsOneWidget);
  });
}

ResultTableRow _row(
  RaceResult result,
  String originalPlacement, {
  String classId = 'class-1',
}) {
  return ResultTableRow(
    result: result,
    classId: classId,
    className: 'Senior',
    color: null,
    originalPlacementLabel: originalPlacement,
  );
}

RaceResult _result({
  required String id,
  required String name,
  required int skiTimeMs,
  required int skiRank,
}) {
  return RaceResult(
    id: id,
    rank: null,
    bib: id,
    name: name,
    club: '',
    totalMs: skiTimeMs,
    totalText: '2:00.0',
    shooting: '',
    status: 'TIME',
    splitValues: const {},
    biathlon: BiathlonAnalysis(
      skiTimeMs: skiTimeMs,
      netSkiTimeMs: null,
      shootingTimeMs: null,
      penaltyTimeMs: null,
      missesTotal: null,
      skiRank: skiRank,
      netSkiRank: null,
      shootingRank: null,
      penaltyRank: null,
      passes: const [],
    ),
  );
}
