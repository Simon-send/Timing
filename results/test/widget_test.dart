import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:results/app/app_providers.dart';
import 'package:results/app/app_theme.dart';
import 'package:results/features/auth/data/auth_repository.dart';
import 'package:results/features/profile/domain/athlete_profile.dart';
import 'package:results/features/settings/data/settings_repository.dart';
import 'package:results/features/settings/domain/user_settings.dart';
import 'package:results/features/results/presentation/results_split_graph.dart';
import 'package:results/features/results/presentation/result_distribution_button.dart';
import 'package:results/features/results/presentation/results_table.dart';
import 'package:results/features/results/presentation/result_locations.dart';
import 'package:results/features/results/presentation/results_page.dart';
import 'package:results/features/results/presentation/relay_leg_selector.dart';
import 'package:results/features/results/domain/sprint_podium.dart';
import 'package:results/features/athlete/presentation/athlete_summary_panel.dart';
import 'package:results/features/athlete/presentation/relay_team_panel.dart';
import 'package:results/features/athlete/presentation/biathlon_result_panel.dart';
import 'package:results/features/events/presentation/event_card.dart';
import 'package:results/features/results/presentation/split_selector.dart';
import 'package:results/l10n/app_localizations.dart';
import 'package:results/results_app.dart';
import 'package:results/results_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'mobile event list recovers a stalled read and builds visible cards only',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(375, 720);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final stalled = StreamController<List<ResultEvent>>();
      addTearDown(stalled.close);
      var attempts = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
            settingsRepositoryProvider.overrideWithValue(
              _FakeSettingsRepository(),
            ),
            eventsRepositoryProvider.overrideWithValue(
              _EventsFromStream(() {
                if (++attempts == 1) return stalled.stream;
                return Stream.value(
                  List.generate(
                    100,
                    (i) => ResultEvent(
                      id: '$i',
                      name: 'Renn $i',
                      sportName: 'Langrenn',
                      date: null,
                      place: '',
                    ),
                  ),
                );
              }),
            ),
          ],
          child: const ResultsApp(),
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(const Duration(seconds: 21));
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(stalled.hasListener, isFalse);
      expect(find.text('Renn 0'), findsOneWidget);
      expect(find.byType(EventCard).evaluate().length, lessThan(10));
      final scrollable = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const Key('events-page-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Renn 99'), findsOneWidget);
    },
  );

  testWidgets('participated events use a highlighted card background', (
    WidgetTester tester,
  ) async {
    const participated = ResultEvent(
      id: 'event-participated',
      name: 'Deltatt renn',
      sportName: 'Langrenn',
      date: null,
      place: '',
    );
    const ordinary = ResultEvent(
      id: 'event-ordinary',
      name: 'Annet renn',
      sportName: 'Langrenn',
      date: null,
      place: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        locale: const Locale('nb'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 300,
                height: 220,
                child: EventCard(
                  event: participated,
                  participated: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 300,
                height: 220,
                child: EventCard(event: ordinary, onTap: () {}),
              ),
            ],
          ),
        ),
      ),
    );

    final highlighted = tester.widget<Card>(
      find.byKey(const ValueKey('event-card-event-participated')),
    );
    final normal = tester.widget<Card>(
      find.byKey(const ValueKey('event-card-event-ordinary')),
    );
    expect(highlighted.color, isNot(normal.color));
  });

  testWidgets(
    'load-more state fills the bottom fifth and blocks repeat loads',
    (WidgetTester tester) async {
      var isLoadingMore = true;
      var loadMoreCalls = 0;
      late StateSetter updateViewport;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 500,
              child: StatefulBuilder(
                builder: (context, setState) {
                  updateViewport = setState;
                  return ResultsLoadMoreViewport(
                    isLoadingMore: isLoadingMore,
                    itemCount: 1,
                    onLoadMore: () => loadMoreCalls++,
                    child: const SizedBox(width: 900, height: 80),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final indicator = find.byKey(
        const ValueKey('results-loading-more-indicator'),
      );
      expect(indicator, findsOneWidget);
      expect(tester.getSize(indicator).height, 100);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Laster flere resultater'), findsOneWidget);
      expect(loadMoreCalls, 0);

      updateViewport(() => isLoadingMore = false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(indicator, findsNothing);
      expect(loadMoreCalls, 1);
    },
  );

  testWidgets('login has a separate forgot-password flow', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final authRepository = _FakeAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          authRepositoryProvider.overrideWithValue(authRepository),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Glemt passord?'), findsOneWidget);

    await tester.tap(find.text('Glemt passord?'));
    await tester.pumpAndSettle();
    expect(find.text('Send tilbakestillingslenke'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'E-post'),
      'test@example.com',
    );
    await tester.tap(find.text('Send tilbakestillingslenke'));
    await tester.pumpAndSettle();

    expect(authRepository.resetEmail, 'test@example.com');
    expect(find.textContaining('har vi sendt en lenke'), findsOneWidget);
  });

  test(
    'result highlighting prioritizes favorites and matches club or team',
    () {
      const ownResult = RaceResult(
        id: 'own-result',
        athleteId: 'athlete-1',
        rank: 1,
        bib: '1',
        name: 'Own Athlete',
        club: 'Alta Skiskytterlag',
        totalMs: 1000,
        totalText: '1.0',
        shooting: '',
        status: 'TIME',
        splitValues: {},
      );
      const teamMateResult = RaceResult(
        id: 'team-result',
        athleteId: 'athlete-3',
        rank: 3,
        bib: '3',
        name: 'Team Mate',
        club: 'Another Club',
        team: '  TEAM   ALTA ',
        totalMs: 1200,
        totalText: '1.2',
        shooting: '',
        status: 'TIME',
        splitValues: {},
      );
      const clubMateResult = RaceResult(
        id: 'club-result',
        athleteId: 'athlete-2',
        rank: 2,
        bib: '2',
        name: 'Club Mate',
        club: '  ALTA   SKISKYTTERLAG ',
        totalMs: 1100,
        totalText: '1.1',
        shooting: '',
        status: 'TIME',
        splitValues: {},
      );

      expect(
        resultHighlightFor(
          ownResult,
          linkedAthleteId: 'athlete-1',
          linkedClubName: 'Alta Skiskytterlag',
          linkedTeamName: 'Team Alta',
        ),
        ResultRowHighlight.self,
      );
      expect(
        resultHighlightFor(
          clubMateResult,
          linkedAthleteId: 'athlete-1',
          linkedClubName: 'Alta Skiskytterlag',
          linkedTeamName: 'Team Alta',
        ),
        ResultRowHighlight.affiliationMate,
      );
      expect(
        resultHighlightFor(
          teamMateResult,
          linkedAthleteId: 'athlete-1',
          linkedClubName: 'Alta Skiskytterlag',
          linkedTeamName: 'Team Alta',
        ),
        ResultRowHighlight.affiliationMate,
      );
      expect(
        resultHighlightFor(
          clubMateResult,
          linkedAthleteId: 'athlete-1',
          linkedClubName: 'Alta Skiskytterlag',
          linkedTeamName: 'Team Alta',
          favoriteAthleteIds: const {'athlete-2'},
        ),
        ResultRowHighlight.favorite,
      );
      expect(
        resultHighlightFor(
          ownResult,
          linkedAthleteId: 'athlete-1',
          linkedClubName: 'Alta Skiskytterlag',
          linkedTeamName: 'Team Alta',
          favoriteAthleteIds: const {'athlete-1'},
        ),
        ResultRowHighlight.favorite,
      );
    },
  );

  test('RaceResult keeps club and team names separate', () {
    final result = RaceResult.fromMap('result-1', {
      'name': 'Elle Simensen',
      'clubName': 'Alta Skiskytterlag',
      'teamName': 'Team Alta',
    });

    expect(result.club, 'Alta Skiskytterlag');
    expect(result.team, 'Team Alta');
  });

  testWidgets('result placement keeps finish rank inside parentheses', (
    WidgetTester tester,
  ) async {
    final result = RaceResult.fromMap('result-1', {
      'name': 'Elle Simensen',
      'bib': '12',
      'finishRank': 2,
      'totalMs': 2000,
      'totalText': '2.0',
      'status': 'TIME',
      'splitValues': {
        'split-1': {
          'cumRank': 7,
          'cumMs': 1000,
          'cumText': '1.0',
          'legMs': 1000,
          'legText': '1.0',
        },
      },
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('nb'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ResultsTable(
            rows: [
              ResultTableRow(
                result: result,
                classId: 'class-1',
                className: 'Testklasse',
                color: null,
                originalPlacementLabel: '2',
              ),
            ],
            selectedSplitId: 'split-1',
            splitRange: null,
            sortMode: ResultSortMode.cumulative,
            onSortModeChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('1(2)'), findsOneWidget);
    expect(find.text('1(7)'), findsNothing);
    expect(find.text('SKYTING'), findsNothing);
  });

  testWidgets('DNF retains its split without a statistical gap', (
    tester,
  ) async {
    final rows = [
      for (final (id, name, time, status) in [
        ('a', 'Første', 1000, ''),
        ('b', 'Andre', 1200, ''),
        ('dnf', 'Brutt', 500, 'DNF'),
      ])
        ResultTableRow(
          result: RaceResult.fromMap(id, {
            'name': name,
            'status': status,
            if (status.isEmpty) 'totalMs': time + 1000,
            'timingPoints': [
              {'setupUid': 'mid', 'cumMs': time, 'legMs': time},
            ],
          }),
          classId: 'senior',
          className: 'Senior',
          color: null,
          originalPlacementLabel: '',
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('nb'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ResultsTable(
            rows: rows,
            selectedSplitId: 'mid',
            splitRange: null,
            sortMode: ResultSortMode.cumulative,
            onSortModeChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );
    expect(find.textContaining('DNF'), findsOneWidget);
    expect(find.text('0:00.5'), findsNWidgets(2));
    expect(find.text('+0.0'), findsOneWidget);
    expect(find.text('+0:00.2'), findsOneWidget);
  });

  testWidgets('missing NSF legs stay blank in table and outside split graph', (
    tester,
  ) async {
    final rows = [
      for (final (id, name, missingLeg) in [
        ('missing', 'Mangler segment', true),
        ('known', 'Kjent segment', false),
      ])
        ResultTableRow(
          result: RaceResult.fromMap(id, {
            'name': name,
            'totalMs': 4600,
            'splitLegsAuthoritative': true,
            'timingPoints': [
              {'setupUid': 'first', 'cumMs': 1000, 'legMs': 1000},
              {
                'setupUid': 'third',
                'cumMs': 3900,
                if (!missingLeg) 'legMs': 1200,
              },
              {'setupUid': 'finish', 'cumMs': 4600, 'legMs': 700},
            ],
          }),
          classId: 'senior',
          className: 'Senior',
          color: null,
          originalPlacementLabel: '',
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('nb'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ResultsTable(
            rows: rows,
            selectedSplitId: 'third',
            splitRange: null,
            sortMode: ResultSortMode.cumulative,
            onSortModeChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('0:03.9'), findsNWidgets(2));
    expect(find.text('0:02.9'), findsNothing);
    expect(find.text('0:01.2'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('nsf-missing-leg-graph'),
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        home: Scaffold(
          body: SizedBox(
            width: 900,
            height: 420,
            child: ResultsSplitGraph(
              rows: rows,
              splitOptions: const [
                SplitOption(
                  id: 'third',
                  label: 'Tredje',
                  sort: 2,
                  kind: 'split',
                ),
              ],
              selectedSplitId: 'third',
              splitRange: null,
              onAthleteTap: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('Mangler segment'), findsNothing);
    expect(find.text('Kjent segment'), findsOneWidget);
  });

  testWidgets('qualified result shows an advancement badge', (tester) async {
    final result = RaceResult.fromMap('qualified', {
      'name': 'Oslo lag 1',
      'bib': '12',
      'totalMs': 2000,
      'totalText': '2.0',
      'status': 'TIME',
      'advanced': true,
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('nb'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ResultsTable(
            rows: [
              ResultTableRow(
                result: result,
                classId: 'class-1',
                className: 'Testklasse',
                color: null,
                originalPlacementLabel: '1',
              ),
            ],
            selectedSplitId: null,
            splitRange: null,
            sortMode: ResultSortMode.cumulative,
            onSortModeChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('advancement-badge')), findsOneWidget);
    expect(find.text('Q'), findsOneWidget);
  });

  testWidgets(
    'independent split picker returns checked splits in split order',
    (WidgetTester tester) async {
      const splitOptions = [
        SplitOption(id: 'first', label: 'Første', sort: 1, kind: 'split'),
        SplitOption(id: 'middle', label: 'Midten', sort: 2, kind: 'split'),
        SplitOption(id: 'last', label: 'Siste', sort: 3, kind: 'finish'),
      ];
      var selection = const SplitRangeSelection(
        fromSplitId: 'first',
        toSplitId: 'middle',
        includedSplitIds: ['middle'],
      );
      List<String>? submittedIds;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('nb'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SizedBox(
                  width: 600,
                  child: SplitSelector(
                    splitOptions: splitOptions,
                    selectedSplitId: selection.toSplitId,
                    onChanged: (_) {},
                    rangeSelection: selection,
                    canUseRange: true,
                    onRangeToggle: () {},
                    onRangeFromChanged: (_) {},
                    onRangeToChanged: (_) {},
                    onIndependentChanged: (value) {
                      setState(() {
                        selection = selection.copyWith(isIndependent: value);
                      });
                    },
                    onIncludedSplitsChanged: (ids) {
                      submittedIds = ids;
                      setState(() {
                        selection = selection.copyWith(includedSplitIds: ids);
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('independent-splits-checkbox')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('independent-splits-picker')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('independent-splits-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('independent-split-middle')));
      await tester.tap(find.byKey(const Key('independent-split-last')));
      await tester.tap(find.byKey(const Key('independent-split-first')));
      await tester.tap(find.text('Bruk'));
      await tester.pumpAndSettle();

      expect(submittedIds, ['first', 'last']);
      expect(find.text('Første, Siste'), findsOneWidget);
    },
  );

  testWidgets('independent splits sum legs, hide time, and sort by split', (
    WidgetTester tester,
  ) async {
    RaceResult result(
      String id,
      String name, {
      required int firstMs,
      required int middleMs,
      required int lastMs,
    }) {
      return RaceResult.fromMap(id, {
        'name': name,
        'bib': id,
        'club': 'Klubb',
        'totalMs': firstMs + middleMs + lastMs,
        'totalText': 'sluttid',
        'status': 'TIME',
        'splitValues': {
          'first': {'cumMs': firstMs, 'legMs': firstMs, 'addition': '0'},
          'middle': {
            'cumMs': firstMs + middleMs,
            'legMs': middleMs,
            'addition': '0',
          },
          'last': {
            'cumMs': firstMs + middleMs + lastMs,
            'legMs': lastMs,
            'addition': '0',
          },
        },
      });
    }

    final rows = [
      ResultTableRow(
        result: result('1', 'Alfa', firstMs: 2000, middleMs: 500, lastMs: 3000),
        classId: 'class-1',
        className: 'Testklasse',
        color: null,
        originalPlacementLabel: '1',
      ),
      ResultTableRow(
        result: result(
          '2',
          'Beta',
          firstMs: 1000,
          middleMs: 4000,
          lastMs: 2000,
        ),
        classId: 'class-1',
        className: 'Testklasse',
        color: null,
        originalPlacementLabel: '2',
      ),
      ResultTableRow(
        result: RaceResult.fromMap('3', {
          'name': 'Incomplete',
          'bib': '3',
          'totalMs': 5500,
          'splitValues': {
            'last': {'cumMs': 5500, 'legMs': 900, 'addition': '0'},
          },
        }),
        classId: 'class-1',
        className: 'Testklasse',
        color: null,
        originalPlacementLabel: '3',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('nb'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ResultsTable(
            rows: rows,
            selectedSplitId: 'last',
            splitRange: const SplitRangeSelection(
              fromSplitId: null,
              toSplitId: 'last',
              includedSplitIds: ['first', 'last'],
              isIndependent: true,
            ),
            sortMode: ResultSortMode.cumulative,
            onSortModeChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );

    final table = tester.widget<DataTable>(find.byType(DataTable));
    expect(table.sortColumnIndex, 4);
    expect(table.columns[5].onSort, isNull);
    expect(find.text('0:03.0'), findsOneWidget);
    expect(find.text('0:05.0'), findsOneWidget);
    expect(find.text('0:00.9'), findsNothing);
    expect(find.text('3(3)'), findsNothing);
    expect(find.text('-'), findsNWidgets(6));
    expect(
      tester.getTopLeft(find.text('Incomplete')).dy,
      greaterThan(tester.getTopLeft(find.text('Alfa')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Beta')).dy,
      lessThan(tester.getTopLeft(find.text('Alfa')).dy),
    );
  });

  testWidgets('search does not recalculate result placement', (
    WidgetTester tester,
  ) async {
    RaceResult result(String id, String name, int timeMs) {
      return RaceResult.fromMap(id, {
        'name': name,
        'totalMs': timeMs + 1000,
        'totalText': '${timeMs + 1000}',
        'status': 'TIME',
        'splitValues': {
          'split-1': {
            'cumMs': timeMs,
            'cumText': '$timeMs',
            'legMs': timeMs,
            'legText': '$timeMs',
          },
        },
      });
    }

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('nb'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ResultsTable(
            rows: [
              ResultTableRow(
                result: result('first', 'Første utøver', 1000),
                classId: 'class-1',
                className: 'Testklasse',
                color: null,
                originalPlacementLabel: '4',
              ),
              ResultTableRow(
                result: result('target', 'Søkt utøver', 2000),
                classId: 'class-1',
                className: 'Testklasse',
                color: null,
                originalPlacementLabel: '9',
              ),
            ],
            selectedSplitId: 'split-1',
            splitRange: null,
            sortMode: ResultSortMode.cumulative,
            onSortModeChanged: (_) {},
            tableDensity: TableDensity.comfortable,
            affiliationView: ResultAffiliationView.club,
            onAffiliationViewToggle: () {},
            searchQuery: 'søkt',
            onAthleteTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Første utøver'), findsNothing);
    expect(find.text('Søkt utøver'), findsOneWidget);
    expect(find.text('2(9)'), findsOneWidget);
    expect(find.text('1(9)'), findsNothing);
  });

  testWidgets('load more shows a footer until new results arrive', (
    WidgetTester tester,
  ) async {
    var itemCount = 20;
    var contentHeight = 600.0;
    var isLoadingMore = false;
    var loadCalls = 0;
    late StateSetter updateHost;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        home: Scaffold(
          body: SizedBox(
            height: 240,
            child: StatefulBuilder(
              builder: (context, setState) {
                updateHost = setState;
                return ResultsLoadMoreScrollView(
                  itemCount: itemCount,
                  isLoadingMore: isLoadingMore,
                  onLoadMore: () {
                    loadCalls++;
                    updateHost(() => isLoadingMore = true);
                  },
                  child: SizedBox(width: 400, height: contentHeight),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Laster flere resultater'), findsNothing);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pump();

    expect(loadCalls, 1);
    expect(find.text('Laster flere resultater'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    updateHost(() {
      itemCount = 40;
      contentHeight = 1000;
      isLoadingMore = false;
    });
    await tester.pump();

    expect(find.text('Laster flere resultater'), findsNothing);
    expect(loadCalls, 1);
  });

  testWidgets('split graph calculates missing ranks from split times', (
    WidgetTester tester,
  ) async {
    RaceResult result(
      String id,
      String name,
      int timeMs, {
      String status = 'TIME',
    }) {
      return RaceResult.fromMap(id, {
        'name': name,
        'totalMs': timeMs,
        'status': status,
        'rawPasses': [
          {'setupUid': 'split-1', 'code': 'MT1', 'cumMs': timeMs},
        ],
      });
    }

    final rows = [
      ResultTableRow(
        result: result('first', 'Første utøver', 1000),
        classId: 'class-1',
        className: 'Testklasse',
        color: null,
        originalPlacementLabel: '1',
      ),
      ResultTableRow(
        result: result('second', 'Andre utøver', 1200),
        classId: 'class-1',
        className: 'Testklasse',
        color: null,
        originalPlacementLabel: '2',
      ),
      ResultTableRow(
        result: result('dnf', 'Brutt utøver', 1, status: 'DNF'),
        classId: 'class-1',
        className: 'Testklasse',
        color: null,
        originalPlacementLabel: 'DNF',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        home: Scaffold(
          body: SizedBox(
            width: 900,
            height: 420,
            child: ResultsSplitGraph(
              rows: rows,
              splitOptions: const [
                SplitOption(
                  id: 'split-1',
                  label: 'MT1',
                  sort: 1,
                  kind: 'split',
                ),
              ],
              selectedSplitId: 'split-1',
              splitRange: null,
              onAthleteTap: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Ingen splitgrafdata'), findsNothing);
    expect(find.text('Første utøver'), findsOneWidget);
    expect(find.text('Andre utøver'), findsOneWidget);
    expect(find.text('Brutt utøver'), findsNothing);
  });

  testWidgets('sprint stages reuse the ordinary result table', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = _FakeResultsRepository(
      stages: const [
        CompetitionStage(
          id: 'prolog',
          name: 'Prolog',
          type: 'interval',
          level: 1,
          order: 0,
          classIds: ['other-class', '1292218'],
          profile: ResultProfile.sprint,
          profileSource: ResultProfileSource.eq,
        ),
        CompetitionStage(
          id: 'final',
          name: 'Finale',
          type: 'heats',
          level: 7,
          order: 1,
          classIds: ['other-class', '1292218'],
          profile: ResultProfile.sprint,
          profileSource: ResultProfileSource.eq,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(repository),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('AKSA Cup 7'));
    await tester.pumpAndSettle();

    expect(find.text('Konkurranseledd'), findsOneWidget);
    expect(find.text('Prolog'), findsWidgets);
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Elle Simensen'), findsOneWidget);

    await tester.tap(find.text('Elle Simensen'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('athlete-stage-results-panel')),
      findsOneWidget,
    );
    expect(find.text('Alle tider'), findsOneWidget);
    expect(find.text('Finale'), findsOneWidget);
    expect(
      find.byKey(const Key('show-athlete-stage-result-lists')),
      findsOneWidget,
    );
  });

  testWidgets(
    'NSF sprint keeps official placements and phase reference across navigation',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = _NsfSprintResultsRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            eventsRepositoryProvider.overrideWithValue(
              _FakeEventsRepository(
                eventId: 'nsf-123',
                eventName: 'NSF sprint',
              ),
            ),
            resultsRepositoryProvider.overrideWithValue(repository),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
            settingsRepositoryProvider.overrideWithValue(
              _FakeSettingsRepository(),
            ),
          ],
          child: const ResultsApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('NSF sprint'));
      await tester.pumpAndSettle();

      final heading = find.byKey(const Key('result-body-heading'));
      expect(tester.widget<Text>(heading).data, 'Kvinner · Sammenlagt');
      expect(find.text('Top 3 overall'), findsNothing);
      expect(find.text('DNF'), findsNothing);
      expect(find.text('0:00.0'), findsNothing);
      expect(find.text('DSQ'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Zara')).dy,
        lessThan(tester.getTopLeft(find.text('Alma')).dy),
      );
      expect(
        find.descendant(of: find.byType(DataTable), matching: find.text('4')),
        findsOneWidget,
      );

      final selector = find.ancestor(
        of: find.text('Konkurranseledd'),
        matching: find.byType(DropdownButtonFormField<String>),
      );
      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finale 1').last);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(heading).data, 'Kvinner · Finale 1');
      expect(find.text('Top 3 overall'), findsOneWidget);
      expect(find.text('Average from start 0:46.0 (2 of 3)'), findsOneWidget);
      expect(find.text('Split average 0:45.5 (1 of 3)'), findsOneWidget);
      expect(find.text('Average from start 2:08.2 (3 of 3)'), findsOneWidget);
      expect(find.text('Split average 1:22.2 (3 of 3)'), findsNothing);
      expect(
        repository.podiumRequests,
        contains((eventId: 'nsf-123', stageId: 'final-1', classId: 'women')),
      );
      expect(
        GoRouterState.of(
          tester.element(heading),
        ).uri.queryParameters[resultStageQueryParameter],
        'final-1',
      );

      GoRouter.of(tester.element(heading)).go(
        resultsLocation(
          eventId: 'nsf-123',
          classId: 'women',
          stageId: 'final-1',
          splitId: 'mid',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zara'));
      await tester.pumpAndSettle();
      final athleteContext = tester.element(find.byType(AthleteSummaryPanel));
      final athleteUri = GoRouterState.of(athleteContext).uri;
      expect(athleteUri.path, '/events/nsf-123/results/women/athletes/zara');
      expect(athleteUri.queryParameters[resultStageQueryParameter], 'final-1');
      expect(athleteUri.queryParameters[resultSplitQueryParameter], 'mid');
      await tester.tap(find.byTooltip('Back to results'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(heading).data, 'Kvinner · Finale 1');
      expect(find.text('Top 3 overall'), findsOneWidget);
      expect(
        GoRouterState.of(
          tester.element(heading),
        ).uri.queryParameters[resultSplitQueryParameter],
        'mid',
      );

      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prolog').last);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(heading).data, 'Kvinner · Prolog');
      expect(find.text('Top 3 overall'), findsNothing);
      expect(
        GoRouterState.of(
          tester.element(heading),
        ).uri.queryParameters[resultStageQueryParameter],
        'prolog',
      );
    },
  );

  Future<void> openClassA(
    WidgetTester tester,
    _PerClassStageRepository repository,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(repository),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('AKSA Cup 7'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Klasse A'));
    await tester.pumpAndSettle();
  }

  for (final separate in [true, false]) {
    final expectedStage = separate ? 'stage-b' : 'stage-a';
    testWidgets(
      'class picker, table and athlete use $expectedStage for comparison',
      (tester) async {
        final repository = _PerClassStageRepository(separateStages: separate);
        await openClassA(tester, repository);
        final classB = find
            .ancestor(of: find.text('Klasse B'), matching: find.byType(Row))
            .first;
        await tester.tap(
          find.descendant(of: classB, matching: find.byType(Checkbox)),
        );
        await tester.pumpAndSettle();
        final expected = (classId: '1292218', stageId: expectedStage);
        expect(repository.splitRequests, contains(expected));
        expect(repository.stageRequests, contains(expected));
        final table = find.byType(ResultsTable).first;
        final router = GoRouter.of(tester.element(table));
        final widget = tester.widget<ResultsTable>(table);
        final row = widget.rows.singleWhere((row) => row.classId == '1292218');
        widget.onAthleteTap(row);
        await tester.pumpAndSettle();
        final url = router.routeInformationProvider.value.uri;
        expect(url.queryParameters['stageId'], expectedStage);
        expect(url.path, contains('/1292218/athletes/'));
      },
    );
  }

  testWidgets('class clicks open each class primary stage and show its count', (
    tester,
  ) async {
    final repository = _PerClassStageRepository();
    await openClassA(tester, repository);
    expect(repository.stageRequests.last, (
      classId: 'other-class',
      stageId: 'stage-a',
    ));
    expect(
      find.descendant(of: find.byType(ListView), matching: find.text('50')),
      findsOneWidget,
    );
    await tester.tap(find.text('Klasse B'));
    await tester.pumpAndSettle();
    expect(repository.stageRequests.last, (
      classId: '1292218',
      stageId: 'stage-b',
    ));
    expect(
      find.descendant(of: find.byType(ListView), matching: find.text('30')),
      findsOneWidget,
    );
    await tester.tap(find.text('Klasse A'));
    await tester.pumpAndSettle();
    // Returning to a class reuses Riverpod's cached stream.
    expect(find.text('Klasse A · Ledd A'), findsOneWidget);
  });

  testWidgets('relay details add runners and leg times', (tester) async {
    final result = RaceResult.fromMap('team', {
      'entrant': {'kind': 'team', 'name': 'Oslo lag 1'},
      'team': {
        'members': [
          {'legNumber': 1, 'name': 'Ada'},
          {'legNumber': 2, 'name': 'Grace'},
        ],
      },
      'timingPoints': [
        {
          'setupUid': 'exchange',
          'code': '1. Veksling',
          'sort': 1,
          'legNumber': 1,
          'cumMs': 60000,
        },
        {
          'setupUid': 'finish',
          'code': 'Mål',
          'sort': 2,
          'legNumber': 2,
          'cumMs': 130000,
        },
      ],
    });
    final fasterResult = RaceResult.fromMap('faster-team', {
      'entrant': {'kind': 'team', 'name': 'Bergen lag 1'},
      'team': {
        'members': [
          {'legNumber': 1, 'name': 'Lin'},
          {'legNumber': 2, 'name': 'Mia'},
        ],
      },
      'timingPoints': [
        {
          'setupUid': 'exchange',
          'code': '1. Veksling',
          'sort': 1,
          'legNumber': 1,
          'cumMs': 55000,
        },
        {
          'setupUid': 'finish',
          'code': 'Mål',
          'sort': 2,
          'legNumber': 2,
          'cumMs': 125000,
        },
      ],
    });
    String? selectedSplitId;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RelayTeamPanel(
              result: result,
              classResults: [result, fasterResult],
              onSplitSelected: (splitId) => selectedSplitId = splitId,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Lagoppstilling og etappetider'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Grace'), findsOneWidget);
    expect(find.text('1:00.0'), findsNWidgets(2));
    expect(find.text('1:10.0'), findsOneWidget);
    expect(find.text('Totalt'), findsNWidgets(2));
    expect(find.text('Etappe'), findsNWidgets(2));
    expect(find.text('Rank 2'), findsNWidgets(3));
    expect(find.text('Rank 1'), findsOneWidget);

    await tester.tap(find.text('Ada'));
    expect(selectedSplitId, 'exchange');
  });

  testWidgets('biathlon details show metrics and every shooting pass', (
    tester,
  ) async {
    const analysis = BiathlonAnalysis(
      skiTimeMs: 58000,
      netSkiTimeMs: 59000,
      shootingTimeMs: 11000,
      penaltyTimeMs: 1000,
      missesTotal: 1,
      skiRank: null,
      netSkiRank: null,
      shootingRank: null,
      penaltyRank: null,
      passes: [
        ShootingPass(
          index: 3,
          rangeMs: 5000,
          misses: 1,
          penaltyMs: 1000,
          position: 'prone',
        ),
        ShootingPass(
          index: 4,
          rangeMs: 6000,
          misses: 0,
          penaltyMs: 0,
          position: 'standing',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        locale: const Locale('nb'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: BiathlonResultPanel(analysis: analysis),
          ),
        ),
      ),
    );

    expect(find.text('Skiskytinganalyse'), findsOneWidget);
    expect(find.text('Inn skyting 3'), findsOneWidget);
    expect(find.text('Inn skyting 4'), findsOneWidget);
    expect(find.textContaining('1 bom'), findsOneWidget);
  });

  testWidgets('relay leg row selects a primary leg and extra comparisons', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(340, 500);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    int? primaryLeg = 99;
    final comparisonChanges = <(int, bool)>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppThemeVariant.nordicDark),
        home: Scaffold(
          body: RelayLegSelector(
            legNumbers: const [1, 2, 3],
            activeLegNumber: 1,
            comparisonLegNumbers: const [3],
            onPrimaryChanged: (value) => primaryLeg = value,
            onComparisonChanged: (leg, selected) {
              comparisonChanges.add((leg, selected));
            },
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('relay-leg-selector')), findsOneWidget);
    expect(find.text('Lagresultat'), findsOneWidget);
    expect(find.text('Etappe 1'), findsOneWidget);
    expect(find.text('Etappe 2'), findsOneWidget);

    await tester.tap(find.text('Etappe 1'));
    expect(primaryLeg, 1);

    final secondLegCheckbox = find.descendant(
      of: find.byKey(const Key('relay-leg-2')),
      matching: find.byType(Checkbox),
    );
    await tester.ensureVisible(secondLegCheckbox);
    await tester.tap(secondLegCheckbox);
    expect(comparisonChanges, [(2, true)]);
  });

  testWidgets('biathlon relay keeps analysis inside the selected leg', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(
            _FakeRelayResultsRepository(),
          ),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('AKSA Cup 7'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('relay-leg-selector')), findsOneWidget);
    await tester.tap(find.text('Etappe 2'));
    await tester.pumpAndSettle();

    expect(find.text('Grace Hopper'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsNothing);
    expect(find.text('1(1)'), findsOneWidget);
    final firstLegCheckbox = find.descendant(
      of: find.byKey(const Key('relay-leg-1')),
      matching: find.byType(Checkbox),
    );
    await tester.tap(firstLegCheckbox);
    await tester.pumpAndSettle();
    expect(find.text('Ada Lovelace'), findsOneWidget);
    final splitPicker = find.byType(DropdownButtonFormField<String>);
    expect(splitPicker, findsOneWidget);
    await tester.tap(splitPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skiskytinganalyse').last);
    await tester.pumpAndSettle();
    expect(find.text('SKITID'), findsOneWidget);
    expect(find.text('SKYTETID'), findsOneWidget);
    expect(find.text('BOM'), findsOneWidget);
    await tester.ensureVisible(find.text('Grace Hopper'));
    await tester.tap(find.text('Grace Hopper'));
    await tester.pumpAndSettle();

    expect(find.text('Athlete details'), findsOneWidget);
    expect(find.text('Grace Hopper'), findsWidgets);
    expect(find.text('Etappe 2'), findsWidgets);
    expect(find.textContaining('inkludert splitter'), findsOneWidget);
    expect(find.text('Skiskytinganalyse'), findsOneWidget);
    expect(find.text('Etappe 2 mellomtid'), findsWidgets);
    expect(find.text('Etappe 1 mellomtid'), findsNothing);
  });

  testWidgets('routes from event to result list and athlete details', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final resultsRepository = _FakeResultsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(resultsRepository),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          linkedAthleteIdProvider.overrideWith(
            (ref) => Stream.value('athlete-1'),
          ),
          athleteProfileProvider.overrideWith(
            (ref, athleteId) => Stream.value(
              const AthleteProfile(
                athleteId: 'athlete-1',
                displayName: 'Elle Simensen',
                normalizedName: 'elle simensen',
                primaryClubId: null,
                primaryTeamId: null,
                events: [
                  AthleteEvent(
                    eventId: '83078',
                    name: 'AKSA Cup 7',
                    classId: '1292218',
                    className: 'J11-12, 5 x 400 m',
                    rank: 37,
                    finishRank: 37,
                  ),
                ],
              ),
            ),
          ),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AKSA Cup 7'), findsOneWidget);
    final eventsScroll = find.byKey(const Key('events-page-scroll'));
    expect(
      find.descendant(
        of: eventsScroll,
        matching: find.byKey(const Key('event-filters-toggle')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: eventsScroll,
        matching: find.byKey(const ValueKey('event-card-83078')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('AKSA Cup 7'));
    await tester.pumpAndSettle();

    expect(
      resultsRepository.watchedRequests,
      contains((classId: '1292218', limit: 50)),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('result-body-heading'))).data,
      'J11-12, 5 x 400 m · Sprint jenter',
    );
    final mobileClassArrow = find.byKey(const Key('mobile-class-menu-button'));
    final bodyHeading = find.byKey(const Key('result-body-heading'));
    expect(
      tester.getTopRight(mobileClassArrow).dx,
      lessThanOrEqualTo(tester.getTopLeft(bodyHeading).dx),
    );

    final originalPhysicalSize = tester.view.physicalSize;
    final devicePixelRatio = tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = Size(
      1200 * devicePixelRatio,
      800 * devicePixelRatio,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('classes-collapse-toggle')));
    await tester.pumpAndSettle();
    final inlineClassArrow = find.byKey(const Key('classes-expand-inline'));
    expect(inlineClassArrow, findsOneWidget);
    expect(find.byKey(const Key('classes-collapse-toggle')), findsNothing);
    expect(
      tester.getTopRight(inlineClassArrow).dx,
      lessThanOrEqualTo(tester.getTopLeft(bodyHeading).dx),
    );
    await tester.tap(inlineClassArrow);
    await tester.pumpAndSettle();
    tester.view.physicalSize = originalPhysicalSize;
    await tester.pumpAndSettle();

    expect(find.text('CLUB/TEAM'), findsNothing);
    expect(find.text('Elle Simensen'), findsOneWidget);
    expect(find.text('Alta Skiskytterlag'), findsNothing);
    expect(find.text('Team Alta'), findsNothing);
    expect(find.text('Maal'), findsOneWidget);
    final resultTable = find.byType(DataTable);
    final resultTableContext = tester.element(resultTable);
    expect(
      Theme.of(resultTableContext).dataTableTheme.headingTextStyle?.color,
      Theme.of(resultTableContext).colorScheme.onSurface,
    );
    expect(tester.widget<DataTable>(resultTable).sortColumnIndex, 2);

    final pageScroll = find.byKey(const Key('results-page-scroll'));
    final infoCard = find.byKey(const Key('results-info-card'));
    expect(
      find.descendant(of: pageScroll, matching: find.byType(DataTable)),
      findsOneWidget,
    );
    expect(find.descendant(of: pageScroll, matching: infoCard), findsOneWidget);
    expect(
      tester.getTopLeft(infoCard).dy,
      greaterThan(tester.getBottomLeft(find.byType(DataTable)).dy),
    );

    final resultSearch = find.byKey(const Key('result-search-field'));
    expect(resultSearch, findsOneWidget);
    await tester.enterText(resultSearch, 'ingen treff');
    await tester.pumpAndSettle();
    expect(find.text('Elle Simensen'), findsNothing);
    await tester.enterText(resultSearch, 'team alta');
    await tester.pumpAndSettle();
    expect(find.text('Elle Simensen'), findsOneWidget);
    await tester.enterText(resultSearch, '');
    await tester.pumpAndSettle();

    final selectors = find.byType(DropdownButtonFormField<String>);
    expect(selectors, findsOneWidget);
    await tester.tap(selectors.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mellomtid').last);
    await tester.pumpAndSettle();
    tester.widget<DataTable>(find.byType(DataTable)).columns[4].onSort!(
      4,
      true,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mobile-class-menu-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mobile-class-panel')), findsOneWidget);
    expect(find.byKey(const Key('classes-collapse-toggle')), findsNothing);
    final mobileDisciplineHeading = find.text('Sprint / Fellesstart').last;
    final mobileHeadingDefaults = DefaultTextStyle.of(
      tester.element(mobileDisciplineHeading),
    ).style;
    expect(mobileHeadingDefaults.color, isNot(Colors.red));
    expect(mobileHeadingDefaults.decoration, isNot(TextDecoration.underline));
    final logicalWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    await tester.tapAt(Offset(logicalWidth - 4, 100));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mobile-class-panel')), findsNothing);

    await tester.tap(find.byKey(const Key('mobile-class-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('G10, 3 x 400 m').last);
    await tester.pumpAndSettle();

    expect(find.text('Mellomtid'), findsOneWidget);
    expect(tester.widget<DataTable>(find.byType(DataTable)).sortColumnIndex, 4);

    await tester.tap(find.byKey(const Key('mobile-class-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('J11-12, 5 x 400 m').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next split'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = Size(
      1200 * devicePixelRatio,
      900 * devicePixelRatio,
    );
    await tester.pumpAndSettle();
    tester.widget<DataTable>(find.byType(DataTable)).columns[5].onSort!(
      5,
      true,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('CLUB/TEAM'));
    await tester.pumpAndSettle();

    expect(find.text('TEAM/CLUB'), findsOneWidget);
    expect(find.text('Team Alta'), findsOneWidget);
    expect(find.text('2:04.1'), findsWidgets);

    await tester.ensureVisible(find.text('Elle Simensen'));
    await tester.tap(find.text('Elle Simensen'));
    await tester.pumpAndSettle();

    expect(find.text('Athlete details'), findsOneWidget);
    expect(find.text('Split breakdown'), findsOneWidget);
    expect(find.text('Head to head'), findsNothing);
  });

  testWidgets('a shared independent split URL opens the matching selection', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final uri = Uri.parse(
      resultsLocation(
        eventId: '83078',
        classId: '1292218',
        stageId: '337936',
        splitRange: const SplitRangeSelection(
          fromSplitId: null,
          toSplitId: 'finish',
          includedSplitIds: ['mid', 'finish'],
          isIndependent: true,
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(_FakeResultsRepository()),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(AppThemeVariant.nordicDark),
          locale: const Locale('nb'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ResultsPage(
              eventId: '83078',
              selectedClassId: '1292218',
              selectedStageId: '337936',
              selectedSplitId: resultSplitQueryValue(uri.queryParameters),
              selectedSplitRange: resultSplitRangeQueryValue(
                uri.queryParameters,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final checkbox = tester.widget<CheckboxListTile>(
      find.byKey(const Key('independent-splits-checkbox')),
    );
    expect(checkbox.value, isTrue);
    expect(find.byKey(const Key('independent-splits-picker')), findsOneWidget);
  });

  testWidgets('first split regression pairs each athlete with total ski time', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(
            _RegressionResultsRepository(),
          ),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(AppThemeVariant.nordicDark),
          locale: Locale('nb'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ResultsPage(
              eventId: '83078',
              selectedClassId: '1292218',
              selectedStageId: '337936',
              selectedSplitId: 'mid',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final data = tester
        .widget<ResultDistributionButton>(
          find.byType(ResultDistributionButton).first,
        )
        .data!;
    final ski = data.regressionTargets
        .firstWhere((target) => target.key == 'ski')
        .regression;
    expect(ski.title, 'Regresjon: Rangert tid mot Skitid');
    expect(ski.xLabel, 'Skitid');
    expect(ski.yLabel, 'Rangert tid');
    expect(ski.points.map((point) => (point.label, point.x, point.y)), [
      ('Ada', 80000, 30000),
      ('Grace', 90000, 40000),
    ]);
  });

  testWidgets('regression target can be chosen from the results list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(
            _RegressionResultsRepository(),
          ),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('AKSA Cup 7'));
    await tester.pumpAndSettle();
    final comparisonTile = find
        .ancestor(
          of: find.text('J11-12, 5 x 400 m').first,
          matching: find.byType(InkWell),
        )
        .first;
    final comparisonCheckbox = find.descendant(
      of: comparisonTile,
      matching: find.byType(Checkbox),
    );
    await tester.tap(comparisonCheckbox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(comparisonCheckbox).value, isTrue);
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mellomtid').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fordeling, regresjon og splittanalyse'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regresjon'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('regression-target-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('regression-list-selection')), findsOneWidget);
    expect(tester.widget<Checkbox>(comparisonCheckbox).value, isTrue);
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skiskytinganalyse').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('regression-list-apply')));
    await tester.pumpAndSettle();
    expect(find.text('Regresjon: Mellomtid mot Skitid'), findsOneWidget);
    expect(find.text('Compare with: Skitid'), findsOneWidget);
    expect(find.byKey(const Key('regression-list-selection')), findsNothing);
    expect(tester.widget<Checkbox>(comparisonCheckbox).value, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('regression target supports independent split selection', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          eventsRepositoryProvider.overrideWithValue(_FakeEventsRepository()),
          resultsRepositoryProvider.overrideWithValue(
            _RegressionResultsRepository(),
          ),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          settingsRepositoryProvider.overrideWithValue(
            _FakeSettingsRepository(),
          ),
        ],
        child: const ResultsApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('AKSA Cup 7'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mellomtid').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fordeling, regresjon og splittanalyse'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Regresjon'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('regression-target-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Velg intervall'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('independent-splits-checkbox')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('independent-splits-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('independent-split-finish')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Bruk'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byKey(const Key('regression-list-apply')));
    await tester.pumpAndSettle();
    expect(
      find.text('Regresjon: Mellomtid mot Valgte splittider'),
      findsOneWidget,
    );
    expect(find.text('Compare with: Valgte splittider'), findsOneWidget);
    expect(find.byKey(const Key('independent-splits-checkbox')), findsNothing);

    await tester.tap(find.byKey(const Key('regression-target-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Velg intervall'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maal').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('regression-list-apply')));
    await tester.pumpAndSettle();
    expect(find.text('Regresjon: Mellomtid mot Start–Maal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _EventsFromStream implements EventsRepository {
  _EventsFromStream(this.open);
  final Stream<List<ResultEvent>> Function() open;
  @override
  Stream<List<ResultEvent>> watchEvents() => open();
}

class _FakeEventsRepository implements EventsRepository {
  _FakeEventsRepository({
    this.eventId = '83078',
    this.eventName = 'AKSA Cup 7',
  });

  final String eventId;
  final String eventName;

  @override
  Stream<List<ResultEvent>> watchEvents() {
    return Stream.value([
      ResultEvent(
        id: eventId,
        name: eventName,
        sportName: 'Skiskyting',
        date: DateTime(2026, 5, 26),
        place: 'Alta',
      ),
    ]);
  }
}

class _NsfSprintResultsRepository extends _FakeResultsRepository {
  _NsfSprintResultsRepository()
    : super(
        stages: [
          for (final (id, name, type, order) in [
            ('prolog', 'Prolog', 'interval', 0),
            ('final-1', 'Finale 1', 'heats', 1),
            ('sprint-overall', 'Sammenlagt', 'overall', 2),
          ])
            CompetitionStage.fromMap(id, {
              'name': name,
              'type': type,
              'order': order,
              'classIds': ['women'],
              'resultProfile': 'sprint',
            }),
        ],
      );

  final podiumRequests = <({String eventId, String stageId, String classId})>[];

  @override
  Stream<List<ResultClass>> watchClasses(String eventId) => Stream.value([
    ResultClass.fromMap('women', {
      'name': 'Kvinner',
      'resultCount': 3,
      'primaryStageId': 'sprint-overall',
    }),
  ]);

  @override
  Stream<SprintPodium?> watchStageSprintPodium(
    String eventId,
    String stageId,
    String classId,
  ) {
    podiumRequests.add((eventId: eventId, stageId: stageId, classId: classId));
    return Stream.value(
      stageId != 'final-1'
          ? null
          : SprintPodium.fromMap({
              'phase': 'final',
              'points': {
                'mid': {
                  'cumMeanMs': 46000,
                  'cumCount': 2,
                  'legMeanMs': 45500,
                  'legCount': 1,
                },
                'finish': {'cumMeanMs': 128200, 'cumCount': 3},
              },
            }),
    );
  }

  @override
  Stream<List<SplitDef>> watchStageSplitDefs(
    String eventId,
    String stageId,
    String classId,
  ) => stageId == 'sprint-overall'
      ? Stream.value(const [])
      : super.watchStageSplitDefs(eventId, stageId, classId);

  @override
  Stream<List<RaceResult>> watchStageResults(
    String eventId,
    String stageId,
    String classId, {
    int limit = initialResultsLimit,
  }) => Stream.value(_stageRows(stageId));

  @override
  Future<List<RaceResult>> fetchStageResults(
    String eventId,
    String stageId,
    String classId,
  ) async => _stageRows(stageId);

  @override
  Stream<RaceResult?> watchStageResult(
    String eventId,
    String stageId,
    String classId,
    String resultId,
  ) => Stream.value(
    _stageRows(stageId).where((row) => row.id == resultId).firstOrNull,
  );

  List<RaceResult> _stageRows(String stageId) {
    if (stageId == 'sprint-overall') {
      return [
        for (final (id, name, rank, status) in [
          ('alma', 'Alma', 4, ''),
          ('disqualified', 'Diskvalifisert', 1, 'DSQ'),
          ('zara', 'Zara', 1, ''),
        ])
          RaceResult.fromMap(id, {
            'name': name,
            'stageId': stageId,
            'resultKind': 'classification',
            'rank': rank,
            'status': status,
          }),
      ];
    }
    return [
      RaceResult.fromMap('zara', {
        'name': 'Zara',
        'stageId': stageId,
        'rank': 1,
        'totalMs': 128000,
        'timingPoints': [
          {'setupUid': 'mid', 'cumMs': 45900},
          {'setupUid': 'finish', 'cumMs': 128000},
        ],
      }),
    ];
  }
}

class _PerClassStageRepository extends _FakeResultsRepository {
  _PerClassStageRepository({bool separateStages = false})
    : super(
        stages: [
          CompetitionStage(
            id: 'stage-a',
            name: 'Ledd A',
            type: 'interval',
            level: 1,
            order: 0,
            classIds: separateStages
                ? ['other-class']
                : ['other-class', '1292218'],
            profile: ResultProfile.standard,
            profileSource: ResultProfileSource.eq,
          ),
          CompetitionStage(
            id: 'stage-b',
            name: 'Ledd B',
            type: 'interval',
            level: 2,
            order: 1,
            classIds: separateStages ? ['1292218'] : ['other-class', '1292218'],
            profile: ResultProfile.standard,
            profileSource: ResultProfileSource.eq,
          ),
        ],
      );

  final stageRequests = <({String classId, String stageId})>[];
  final splitRequests = <({String classId, String stageId})>[];

  @override
  Stream<List<SplitDef>> watchStageSplitDefs(
    String eventId,
    String stageId,
    String classId,
  ) {
    splitRequests.add((classId: classId, stageId: stageId));
    return super.watchStageSplitDefs(eventId, stageId, classId);
  }

  @override
  Stream<List<ResultClass>> watchClasses(String eventId) => Stream.value(const [
    ResultClass(
      id: 'other-class',
      name: 'Klasse A',
      resultCount: 45,
      participantCount: 50,
      etappeUid: 1,
      primaryStageId: 'stage-a',
    ),
    ResultClass(
      id: '1292218',
      name: 'Klasse B',
      resultCount: 25,
      participantCount: 30,
      etappeUid: 2,
      primaryStageId: 'stage-b',
    ),
  ]);

  @override
  Stream<List<RaceResult>> watchStageResults(
    String eventId,
    String stageId,
    String classId, {
    int limit = initialResultsLimit,
  }) {
    stageRequests.add((classId: classId, stageId: stageId));
    return super.watchStageResults(eventId, stageId, classId, limit: limit);
  }
}

class _FakeResultsRepository implements ResultsRepository {
  _FakeResultsRepository({List<CompetitionStage>? stages})
    : stages = stages ?? _defaultStages;

  final List<CompetitionStage> stages;
  final watchedRequests = <({String classId, int limit})>[];

  static const _defaultStages = [
    CompetitionStage(
      id: '337936',
      name: 'Sprint jenter',
      type: 'mass',
      level: 1,
      order: 0,
      classIds: ['other-class', '1292218'],
      profile: ResultProfile.standard,
      profileSource: ResultProfileSource.eq,
    ),
  ];

  @override
  Stream<List<ResultClass>> watchClasses(String eventId) {
    return Stream.value(const [
      ResultClass(
        id: 'other-class',
        name: 'G10, 3 x 400 m',
        resultCount: 1,
        participantCount: 50,
        etappeUid: 337935,
        etappeName: 'Fellesstart gutter',
      ),
      ResultClass(
        id: '1292218',
        name: 'J11-12, 5 x 400 m',
        resultCount: 1,
        participantCount: 1,
        etappeUid: 337936,
        etappeName: 'Sprint jenter',
      ),
    ]);
  }

  @override
  Stream<List<CompetitionStage>> watchStages(String eventId) {
    return Stream.value(stages);
  }

  @override
  Stream<SprintPodium?> watchStageSprintPodium(
    String eventId,
    String stageId,
    String classId,
  ) => Stream.value(null);

  @override
  Stream<List<SplitDef>> watchStageSplitDefs(
    String eventId,
    String stageId,
    String classId,
  ) => watchSplitDefs(eventId, classId);

  @override
  Stream<List<RaceResult>> watchStageResults(
    String eventId,
    String stageId,
    String classId, {
    int limit = initialResultsLimit,
  }) => watchResults(eventId, classId, limit: limit);

  @override
  Future<List<RaceResult>> fetchStageResults(
    String eventId,
    String stageId,
    String classId,
  ) => fetchResults(eventId, classId);

  @override
  Stream<RaceResult?> watchStageResult(
    String eventId,
    String stageId,
    String classId,
    String resultId,
  ) => watchResult(eventId, classId, resultId);

  @override
  Stream<List<SplitDef>> watchSplitDefs(String eventId, String classId) {
    return Stream.value(const [
      SplitDef(
        id: 'mid',
        label: 'Mellomtid',
        sort: 10,
        kind: 'split',
        stationName: 'Mellomtid',
        isPublic: true,
      ),
      SplitDef(
        id: 'finish',
        label: 'Maal',
        sort: 50,
        kind: 'finish',
        stationName: 'Maal',
        isPublic: true,
      ),
    ]);
  }

  @override
  Stream<List<RaceResult>> watchResults(
    String eventId,
    String classId, {
    int limit = initialResultsLimit,
  }) {
    watchedRequests.add((classId: classId, limit: limit));
    return Stream.value([_result]);
  }

  @override
  Future<List<RaceResult>> fetchResults(String eventId, String classId) async {
    return [_result];
  }

  @override
  Stream<RaceResult?> watchResult(
    String eventId,
    String classId,
    String resultId,
  ) {
    return Stream.value(_result);
  }

  static const _result = RaceResult(
    id: '14503260',
    athleteId: 'athlete-1',
    rank: 1,
    bib: '15',
    name: 'Elle Simensen',
    club: 'Alta Skiskytterlag',
    team: 'Team Alta',
    totalMs: 124100,
    totalText: '2:04.1',
    shooting: '0+0',
    status: 'TIME',
    splitValues: {
      'mid': SplitValue(
        id: 'mid',
        label: 'Mellomtid',
        sort: 10,
        cumRank: 1,
        legRank: 1,
        cumMs: 60000,
        legMs: 60000,
        cumText: '1:00.0',
        legText: '1:00.0',
        status: 'TIME',
        addition: '0',
        additionParts: [0],
      ),
      'finish': SplitValue(
        id: 'finish',
        label: 'Maal',
        sort: 50,
        cumRank: null,
        legRank: null,
        cumMs: 124100,
        legMs: 124100,
        cumText: '2:04.1',
        legText: '2:04.1',
        status: 'TIME',
        addition: '0+0',
        additionParts: [0, 0],
      ),
    },
  );
}

class _RegressionResultsRepository extends _FakeResultsRepository {
  static RaceResult row(String name, int totalMs, int splitMs, int? skiMs) =>
      RaceResult(
        id: name,
        rank: 1,
        bib: '1',
        name: name,
        club: '',
        totalMs: totalMs,
        totalText: '',
        shooting: '',
        status: 'TIME',
        splitValues: {
          'mid': SplitValue(
            id: 'mid',
            label: 'Mellomtid',
            sort: 10,
            cumRank: null,
            legRank: null,
            cumMs: splitMs,
            legMs: splitMs,
            cumText: '',
            legText: '',
            status: 'TIME',
            addition: '',
            additionParts: const [],
          ),
          'finish': SplitValue(
            id: 'finish',
            label: 'Maal',
            sort: 50,
            cumRank: null,
            legRank: null,
            cumMs: totalMs,
            legMs: totalMs - splitMs,
            cumText: '',
            legText: '',
            status: 'TIME',
            addition: '',
            additionParts: const [],
          ),
        },
        biathlon: BiathlonAnalysis(
          skiTimeMs: skiMs,
          netSkiTimeMs: null,
          shootingTimeMs: null,
          penaltyTimeMs: null,
          missesTotal: null,
          skiRank: null,
          netSkiRank: null,
          shootingRank: null,
          penaltyRank: null,
          passes: const [],
        ),
      );

  static final rows = [
    row('Ada', 110000, 30000, 80000),
    row('Grace', 120000, 40000, 90000),
    row('Lin', 130000, 50000, null),
  ];

  @override
  Stream<List<RaceResult>> watchResults(
    String eventId,
    String classId, {
    int limit = initialResultsLimit,
  }) => Stream.value(rows);

  @override
  Future<List<RaceResult>> fetchResults(String eventId, String classId) async =>
      rows;
}

class _FakeRelayResultsRepository extends _FakeResultsRepository {
  _FakeRelayResultsRepository()
    : super(
        stages: const [
          CompetitionStage(
            id: '337936',
            name: 'Skiskytterstafett',
            type: 'interval-relay',
            level: 1,
            order: 0,
            classIds: ['other-class', '1292218'],
            profile: ResultProfile.biathlon,
            profileSource: ResultProfileSource.eq,
            hasRelayCapability: true,
            hasBiathlonCapability: true,
          ),
        ],
      );

  @override
  Stream<List<SplitDef>> watchSplitDefs(String eventId, String classId) {
    return Stream.value(const [
      SplitDef(
        id: 'leg-1-mid',
        label: 'Etappe 1 mellomtid',
        sort: 10,
        kind: 'split',
        stationName: 'Kort løype',
        isPublic: true,
        legNumber: 1,
      ),
      SplitDef(
        id: 'leg-1-finish',
        label: 'Veksling',
        sort: 20,
        kind: 'split',
        stationName: 'Veksling',
        isPublic: true,
        legNumber: 1,
      ),
      SplitDef(
        id: 'leg-2-mid',
        label: 'Etappe 2 mellomtid',
        sort: 30,
        kind: 'split',
        stationName: 'Lang løype',
        isPublic: true,
        legNumber: 2,
      ),
      SplitDef(
        id: 'leg-2-finish',
        label: 'Mål',
        sort: 40,
        kind: 'finish',
        stationName: 'Mål',
        isPublic: true,
        legNumber: 2,
      ),
    ]);
  }

  @override
  Stream<List<RaceResult>> watchResults(
    String eventId,
    String classId, {
    int limit = initialResultsLimit,
  }) {
    return Stream.value(const [_relayResult]);
  }

  @override
  Future<List<RaceResult>> fetchResults(String eventId, String classId) async {
    return const [_relayResult];
  }

  @override
  Stream<RaceResult?> watchResult(
    String eventId,
    String classId,
    String resultId,
  ) {
    return Stream.value(_relayResult);
  }

  static const _relayResult = RaceResult(
    id: 'relay-team-1',
    rank: 1,
    bib: '7',
    name: 'Oslo lag 1',
    club: 'Oslo Skiklubb',
    totalMs: 130000,
    totalText: '2:10.0',
    shooting: '',
    status: 'TIME',
    entrant: ResultEntrant(
      kind: ResultEntrantKind.team,
      name: 'Oslo lag 1',
      bib: '7',
      clubName: 'Oslo Skiklubb',
    ),
    relayMembers: [
      RelayMember(legNumber: 1, name: 'Ada Lovelace', athleteId: 'athlete:1'),
      RelayMember(legNumber: 2, name: 'Grace Hopper', athleteId: 'athlete:2'),
    ],
    biathlon: BiathlonAnalysis(
      skiTimeMs: 115000,
      netSkiTimeMs: 116000,
      shootingTimeMs: 11000,
      penaltyTimeMs: 1000,
      missesTotal: 1,
      skiRank: 1,
      netSkiRank: 1,
      shootingRank: 1,
      penaltyRank: 1,
      passes: [
        ShootingPass(
          index: 3,
          rangeMs: 5000,
          misses: 1,
          penaltyMs: 1000,
          position: 'prone',
        ),
        ShootingPass(
          index: 4,
          rangeMs: 6000,
          misses: 0,
          penaltyMs: 0,
          position: 'standing',
        ),
      ],
    ),
    splitValues: {
      'leg-1-mid': SplitValue(
        id: 'leg-1-mid',
        label: 'Etappe 1 mellomtid',
        sort: 10,
        cumRank: 1,
        legRank: 1,
        cumMs: 30000,
        legMs: 30000,
        cumText: '0:30.0',
        legText: '0:30.0',
        status: 'TIME',
        addition: '',
        additionParts: [],
        legNumber: 1,
      ),
      'leg-1-finish': SplitValue(
        id: 'leg-1-finish',
        label: 'Veksling',
        sort: 20,
        cumRank: 1,
        legRank: 1,
        cumMs: 60000,
        legMs: 30000,
        cumText: '1:00.0',
        legText: '0:30.0',
        status: 'TIME',
        addition: '',
        additionParts: [],
        legNumber: 1,
      ),
      'leg-2-mid': SplitValue(
        id: 'leg-2-mid',
        label: 'Etappe 2 mellomtid',
        sort: 30,
        cumRank: 1,
        legRank: 1,
        cumMs: 90000,
        legMs: 30000,
        cumText: '1:30.0',
        legText: '0:30.0',
        status: 'TIME',
        addition: '',
        additionParts: [],
        legNumber: 2,
      ),
      'leg-2-shoot-3': SplitValue(
        id: 'leg-2-shoot-3',
        label: 'S3',
        sort: 32,
        cumRank: 1,
        legRank: 1,
        cumMs: 100000,
        legMs: 10000,
        cumText: '1:40.0',
        legText: '0:10.0',
        status: 'TIME',
        addition: '0+0+1',
        additionParts: [0, 0, 1],
        kind: 'shooting',
        legNumber: 2,
      ),
      'leg-2-shoot-4': SplitValue(
        id: 'leg-2-shoot-4',
        label: 'S4',
        sort: 35,
        cumRank: 1,
        legRank: 1,
        cumMs: 115000,
        legMs: 15000,
        cumText: '1:55.0',
        legText: '0:15.0',
        status: 'TIME',
        addition: '0+0+1+0',
        additionParts: [0, 0, 1, 0],
        kind: 'shooting',
        legNumber: 2,
      ),
      'leg-2-finish': SplitValue(
        id: 'leg-2-finish',
        label: 'Mål',
        sort: 40,
        cumRank: 1,
        legRank: 1,
        cumMs: 130000,
        legMs: 40000,
        cumText: '2:10.0',
        legText: '0:40.0',
        status: 'TIME',
        addition: '',
        additionParts: [],
        legNumber: 2,
      ),
    },
  );
}

class _FakeAuthRepository implements AuthRepository {
  String? resetEmail;

  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => Stream.value(null);

  @override
  Future<void> createUserWithEmail({
    required String email,
    required String password,
    Future<void> Function(String uid)? onCreated,
  }) async {}

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    resetEmail = email;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    Future<void> Function(String uid)? onCreated,
  }) async {}

  @override
  Future<GoogleSignInOutcome> signInWithGoogle() async {
    return GoogleSignInOutcome.signedIn;
  }

  @override
  Future<User?> completeGoogleRedirect() async => null;

  @override
  Future<void> signOut() async {}
}

class _FakeSettingsRepository implements SettingsRepository {
  var settings = UserSettings.defaults().copyWith(
    localeCode: 'en',
    preferredSplitId: 'mid',
  );

  @override
  Future<UserSettings> load() async => settings;

  @override
  Future<void> save(UserSettings settings) async {
    this.settings = settings;
  }
}
