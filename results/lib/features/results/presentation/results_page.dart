import 'package:flutter/material.dart';
import 'package:results/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../app/app_theme.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/loading_state.dart';
import '../../auth/presentation/account_menu.dart';
import '../../events/domain/result_event.dart';
import '../../settings/presentation/settings_menu.dart';
import '../domain/race_result.dart';
import '../domain/race_result_order.dart';
import '../domain/competition_stage.dart';
import '../domain/result_class.dart';
import '../domain/result_sort_mode.dart';
import '../domain/result_split_analysis.dart';
import '../domain/split_def.dart';
import 'biathlon_table.dart';
import 'import_status_label.dart';
import 'result_distribution_button.dart';
import 'result_locations.dart';
import 'result_measure.dart';
import 'relay_leg_selector.dart';
import 'results_table.dart';
import 'split_selector.dart';
import 'sprint_podium_reference.dart';

export '../domain/result_split_analysis.dart' show buildResultSplitAnalysis;

final _regressionSelectionProvider =
    StateProvider.autoDispose<_RegressionSelection?>((ref) => null);

class _RegressionSelection {
  const _RegressionSelection({
    required this.eventId,
    required this.stageId,
    required this.classId,
    required this.sourceLocation,
    required this.subject,
    required this.sortMode,
    required this.biathlonKey,
    this.target,
  });

  final String eventId;
  final String stageId;
  final String classId;
  final String sourceLocation;
  final ResultMeasure subject;
  final ResultSortMode sortMode;
  final String biathlonKey;
  final ResultMeasure? target;

  _RegressionSelection withTarget(ResultMeasure measure) =>
      _RegressionSelection(
        eventId: eventId,
        stageId: stageId,
        classId: classId,
        sourceLocation: sourceLocation,
        subject: subject,
        sortMode: sortMode,
        biathlonKey: biathlonKey,
        target: measure,
      );
}

class ResultsPage extends ConsumerWidget {
  const ResultsPage({
    super.key,
    required this.eventId,
    this.selectedStageId,
    this.selectedClassId,
    this.selectedSplitId,
    this.selectedSplitRange,
    this.selectedRelayLegNumber,
    this.compareBaseClassId,
    this.compareBaseResultId,
    this.compareBaseRelayLegNumber,
  });

  final String eventId;
  final String? selectedStageId;
  final String? selectedClassId;
  final String? selectedSplitId;
  final SplitRangeSelection? selectedSplitRange;
  final int? selectedRelayLegNumber;
  final String? compareBaseClassId;
  final String? compareBaseResultId;
  final int? compareBaseRelayLegNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final events = ref.watch(eventsProvider);
    final classes = ref.watch(classesProvider(eventId));
    final stages = ref.watch(competitionStagesProvider(eventId));

    return AppShell(
      title:
          events.asData?.value
              .where((event) => event.id == eventId)
              .firstOrNull
              ?.name ??
          eventId,
      subtitle: null,
      leading: IconButton.outlined(
        tooltip: l10n.eventsTitle,
        onPressed: () => context.go('/events'),
        icon: const Icon(Icons.arrow_back),
      ),
      actions: const [AccountMenu(), SettingsMenu()],
      child: ShellPanel(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 600 ? 4 : 16,
        ),
        child: events.when(
          loading: () => LoadingState(
            label: l10n.loadingEvents,
            onRetry: () => refreshAppData(ref),
          ),
          error: (error, _) => ErrorState(
            title: l10n.couldNotReadEvents,
            error: error,
            onRetry: () => refreshAppData(ref),
          ),
          data: (events) {
            final event = events
                .where((event) => event.id == eventId)
                .firstOrNull;
            return classes.when(
              loading: () => LoadingState(
                label: l10n.loadingResults,
                onRetry: () => refreshAppData(ref),
              ),
              error: (error, _) => ErrorState(
                title: l10n.couldNotReadResults,
                error: error,
                onRetry: () => refreshAppData(ref),
              ),
              data: (classes) {
                if (classes.isEmpty) {
                  return EmptyState(
                    title: l10n.noClassesTitle,
                    message: l10n.noClassesMessage,
                  );
                }
                return stages.when(
                  loading: () => LoadingState(
                    label: l10n.loadingResults,
                    onRetry: () => refreshAppData(ref),
                  ),
                  error: (error, _) => ErrorState(
                    title: l10n.couldNotReadResults,
                    error: error,
                    onRetry: () => refreshAppData(ref),
                  ),
                  data: (stages) {
                    return _ResultsContent(
                      eventId: eventId,
                      event: event,
                      classes: classes,
                      stages: stages,
                      selectedStageId: selectedStageId,
                      selectedClassId: selectedClassId,
                      selectedSplitId: selectedSplitId,
                      selectedSplitRange: selectedSplitRange,
                      selectedRelayLegNumber: selectedRelayLegNumber,
                      compareBaseClassId: compareBaseClassId,
                      compareBaseResultId: compareBaseResultId,
                      compareBaseRelayLegNumber: compareBaseRelayLegNumber,
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ResultsContent extends ConsumerStatefulWidget {
  const _ResultsContent({
    required this.eventId,
    required this.event,
    required this.classes,
    required this.stages,
    required this.selectedStageId,
    required this.selectedClassId,
    required this.selectedSplitId,
    required this.selectedSplitRange,
    required this.selectedRelayLegNumber,
    required this.compareBaseClassId,
    required this.compareBaseResultId,
    required this.compareBaseRelayLegNumber,
  });

  final String eventId;
  final ResultEvent? event;
  final List<ResultClass> classes;
  final List<CompetitionStage> stages;
  final String? selectedStageId;
  final String? selectedClassId;
  final String? selectedSplitId;
  final SplitRangeSelection? selectedSplitRange;
  final int? selectedRelayLegNumber;
  final String? compareBaseClassId;
  final String? compareBaseResultId;
  final int? compareBaseRelayLegNumber;

  @override
  ConsumerState<_ResultsContent> createState() => _ResultsContentState();
}

class _ResultsContentState extends ConsumerState<_ResultsContent> {
  bool _classesCollapsed = false;
  final ScrollController _pageScrollController = ScrollController();

  String get eventId => widget.eventId;
  ResultEvent? get event => widget.event;
  List<ResultClass> get classes => widget.classes;
  List<CompetitionStage> get stages => widget.stages;
  String? get selectedStageId => widget.selectedStageId;
  String? get selectedClassId => widget.selectedClassId;
  String? get selectedSplitId => widget.selectedSplitId;
  SplitRangeSelection? get selectedSplitRange => widget.selectedSplitRange;
  int? get selectedRelayLegNumber => widget.selectedRelayLegNumber;
  String? get compareBaseClassId => widget.compareBaseClassId;
  String? get compareBaseResultId => widget.compareBaseResultId;
  int? get compareBaseRelayLegNumber => widget.compareBaseRelayLegNumber;

  @override
  void dispose() {
    _pageScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final regressionSelection = ref.watch(_regressionSelectionProvider);
    final athleteEvent = ref.watch(linkedAthleteEventProvider(eventId));
    final compareSelection = _CompareSelection.tryParse(
      classId: compareBaseClassId,
      resultId: compareBaseResultId,
      relayLegNumber: compareBaseRelayLegNumber,
    );
    final activeClass = _activeClass(
      compareSelection?.classId ?? selectedClassId ?? athleteEvent?.classId,
    );
    final classId = activeClass.id;
    final classStages = stages
        .where((stage) => stage.supportsClass(classId))
        .toList();
    final activeStage = _activeStage(activeClass, classStages);
    if (activeStage == null) {
      return const EmptyState(
        title: 'Ingen konkurranseledd',
        message: 'Klassen har ingen importerte konkurranseledd ennå.',
      );
    }
    final query = _ClassQuery(eventId, activeClass, activeStage);
    final splitDefs = ref.watch(query.splits);
    final results = ref.watch(query.results);

    return SingleChildScrollView(
      key: const Key('results-page-scroll'),
      controller: _pageScrollController,
      primary: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showClassSidebar = constraints.maxWidth >= 1050;
          void onClassChanged(String? value) {
            if (regressionSelection?.eventId == eventId &&
                regressionSelection?.target == null) {
              return;
            }
            ref.read(_regressionSelectionProvider.notifier).state = null;
            ref
                .read(settingsControllerProvider.notifier)
                .setDefaultClass(value);
            ref.read(comparisonClassIdsProvider.notifier).state = [];
            context.go(
              resultsLocation(
                eventId: eventId,
                classId: value,
                splitId: selectedSplitId,
              ),
            );
          }

          final Widget? headingLeading = !showClassSidebar
              ? _MobileClassMenu(
                  eventId: eventId,
                  activeStage: activeStage,
                  classes: classes,
                  selectedClassId: classId,
                  activeSplitDefs: splitDefs,
                  onChanged: onClassChanged,
                )
              : _classesCollapsed
              ? IconButton(
                  key: const Key('classes-expand-inline'),
                  tooltip: 'Vis klasser',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  onPressed: () => setState(() => _classesCollapsed = false),
                  icon: const Icon(Icons.chevron_right),
                )
              : null;
          final resultsArea = _ResultsArea(
            eventId: eventId,
            event: event,
            activeClass: activeClass,
            classes: classes,
            activeStage: activeStage,
            stages: classStages,
            headingLeading: headingLeading,
            splitDefs: splitDefs,
            results: results,
            selectedSplitId: selectedSplitId,
            selectedSplitRange: selectedSplitRange,
            selectedRelayLegNumber: selectedRelayLegNumber,
            compareSelection: compareSelection,
            pageScrollController: _pageScrollController,
          );

          if (!showClassSidebar) return resultsArea;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_classesCollapsed) ...[
                SizedBox(
                  width: 280,
                  child: _ClassSidebar(
                    eventId: eventId,
                    activeStage: activeStage,
                    classes: classes,
                    selectedClassId: classId,
                    activeSplitDefs: splitDefs,
                    collapsed: false,
                    fillAvailableHeight: false,
                    onCollapseChanged: (collapsed) {
                      setState(() => _classesCollapsed = collapsed);
                    },
                    onChanged: onClassChanged,
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(child: resultsArea),
            ],
          );
        },
      ),
    );
  }

  ResultClass _activeClass(String? preferredClassId) {
    return initialResultClass(classes, preferredClassId: preferredClassId);
  }

  CompetitionStage? _activeStage(
    ResultClass raceClass,
    List<CompetitionStage> classStages,
  ) {
    return selectActiveCompetitionStage(
      raceClass: raceClass,
      classStages: classStages,
      selectedStageId: selectedStageId,
    );
  }
}

CompetitionStage? selectActiveCompetitionStage({
  required ResultClass raceClass,
  required List<CompetitionStage> classStages,
  String? selectedStageId,
}) {
  if (classStages.isEmpty) return null;
  return classStages
          .where((stage) => stage.id == selectedStageId)
          .firstOrNull ??
      classStages
          .where((stage) => stage.id == raceClass.primaryStageId)
          .firstOrNull ??
      classStages.first;
}

class _ResultsArea extends ConsumerStatefulWidget {
  const _ResultsArea({
    required this.eventId,
    required this.event,
    required this.activeClass,
    required this.classes,
    required this.activeStage,
    required this.stages,
    required this.headingLeading,
    required this.splitDefs,
    required this.results,
    required this.selectedSplitId,
    required this.selectedSplitRange,
    required this.selectedRelayLegNumber,
    required this.compareSelection,
    required this.pageScrollController,
  });

  final String eventId;
  final ResultEvent? event;
  final ResultClass activeClass;
  final List<ResultClass> classes;
  final CompetitionStage activeStage;
  final List<CompetitionStage> stages;
  final Widget? headingLeading;
  final AsyncValue<List<SplitDef>> splitDefs;
  final AsyncValue<List<RaceResult>> results;
  final String? selectedSplitId;
  final SplitRangeSelection? selectedSplitRange;
  final int? selectedRelayLegNumber;
  final _CompareSelection? compareSelection;
  final ScrollController pageScrollController;

  @override
  ConsumerState<_ResultsArea> createState() => _ResultsAreaState();
}

class _ResultsAreaState extends ConsumerState<_ResultsArea> {
  bool _returnDialogScheduled = false;
  String get eventId => widget.eventId;
  ResultEvent? get event => widget.event;
  ResultClass get activeClass => widget.activeClass;
  List<ResultClass> get classes => widget.classes;
  CompetitionStage get activeStage => widget.activeStage;
  List<CompetitionStage> get stages => widget.stages;
  Widget? get headingLeading => widget.headingLeading;
  AsyncValue<List<SplitDef>> get splitDefs => widget.splitDefs;
  AsyncValue<List<RaceResult>> get results => widget.results;
  String? get selectedSplitId => widget.selectedSplitId;
  SplitRangeSelection? get selectedSplitRange => widget.selectedSplitRange;
  int? get selectedRelayLegNumber => widget.selectedRelayLegNumber;
  _CompareSelection? get compareSelection => widget.compareSelection;
  ScrollController get pageScrollController => widget.pageScrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final regressionSelection = ref.watch(_regressionSelectionProvider);
    final activeRegressionSelection =
        regressionSelection?.eventId == eventId &&
            regressionSelection?.stageId == activeStage.id &&
            regressionSelection?.classId == activeClass.id
        ? regressionSelection
        : null;
    final settings = ref.watch(settingsControllerProvider);
    final sortMode = ref.watch(resultSortModeProvider(eventId));
    final biathlonSortKey = ref.watch(biathlonSortKeyProvider);
    final affiliationView = ref.watch(resultAffiliationViewProvider);
    final linkedAthleteId = ref.watch(linkedAthleteIdProvider).asData?.value;
    final favoriteAthleteIds =
        ref.watch(favoriteAthleteIdsProvider).asData?.value ?? const <String>{};
    final linkedAthleteProfile = linkedAthleteId == null
        ? null
        : ref.watch(athleteProfileProvider(linkedAthleteId)).asData?.value;
    final linkedAffiliations = linkedAthleteProfile == null
        ? null
        : ref
              .watch(
                athleteAffiliationsProvider((
                  clubId: linkedAthleteProfile.primaryClubId,
                  teamId: linkedAthleteProfile.primaryTeamId,
                )),
              )
              .asData
              ?.value;
    final comparisonClassIds = compareSelection == null
        ? ref.watch(comparisonClassIdsProvider)
        : <String>[];
    final requestedSplitRange = selectedSplitRange;
    final classId = activeClass.id;
    final searchArgs = (
      eventId: eventId,
      stageId: activeStage.id,
      classId: classId,
    );
    final searchQuery = ref.watch(resultSearchQueryProvider(searchArgs));
    final relaySelectionArgs = (
      eventId: eventId,
      stageId: activeStage.id,
      classId: classId,
    );
    final requestedRelayComparisonLegs = ref.watch(
      relayComparisonLegNumbersProvider(relaySelectionArgs),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ResultTitle(
          event: event,
          raceClass: activeClass,
          stage: activeStage,
          leading: headingLeading,
        ),
        ImportStatusLabel(state: activeStage.classImportStates[classId]),
        if (stages.length > 1) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 300,
                child: _CompetitionStageSelector(
                  stages: stages,
                  selectedStageId: activeStage.id,
                  onChanged: (value) {
                    if (activeRegressionSelection?.target == null &&
                        activeRegressionSelection != null) {
                      return;
                    }
                    ref.read(_regressionSelectionProvider.notifier).state =
                        null;
                    ref.read(comparisonClassIdsProvider.notifier).state = [];
                    context.go(
                      resultsLocation(
                        eventId: eventId,
                        classId: classId,
                        stageId: value,
                        splitId: selectedSplitId,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        splitDefs.when(
          loading: () => LoadingState(
            label: l10n.loadingResults,
            onRetry: () => refreshAppData(ref),
          ),
          error: (error, _) => ErrorState(
            title: l10n.couldNotReadResults,
            error: error,
            onRetry: () => refreshAppData(ref),
          ),
          data: (splitDefs) {
            return results.when(
              skipLoadingOnReload: true,
              skipError: true,
              loading: () => LoadingState(
                label: l10n.loadingResults,
                onRetry: () => refreshAppData(ref),
              ),
              error: (error, _) => ErrorState(
                title: l10n.couldNotReadResults,
                error: error,
                onRetry: () => refreshAppData(ref),
              ),
              data: (loadedResults) {
                if (loadedResults.isEmpty) {
                  return EmptyState(
                    title: l10n.noResultsTitle,
                    message: l10n.noResultsMessage,
                  );
                }
                final availableRelayLegs =
                    activeStage.isRelay ||
                        loadedResults.any(
                          (result) =>
                              result.entrant?.kind == ResultEntrantKind.team,
                        )
                    ? relayLegNumbers(loadedResults)
                    : const <int>[];
                final preferredRelayLeg =
                    selectedRelayLegNumber ?? compareSelection?.relayLegNumber;
                final activeRelayLeg =
                    availableRelayLegs.contains(preferredRelayLeg)
                    ? preferredRelayLeg
                    : null;
                final relayComparisonLegs = activeRelayLeg == null
                    ? const <int>[]
                    : requestedRelayComparisonLegs
                          .where(
                            (leg) =>
                                leg != activeRelayLeg &&
                                availableRelayLegs.contains(leg),
                          )
                          .toList();
                final displayedPrimaryResults = activeRelayLeg == null
                    ? loadedResults
                    : relayLegRaceResults(loadedResults, activeRelayLeg);
                final displayedSplitDefs = activeRelayLeg == null
                    ? splitDefs
                    : relayLegSplitDefs(
                        splitDefs,
                        activeRelayLeg,
                        displayedPrimaryResults,
                      );
                final primaryViewClass = activeRelayLeg == null
                    ? activeClass
                    : _relayLegClass(
                        activeClass,
                        activeRelayLeg,
                        displayedPrimaryResults.length,
                      );
                final selectableSplitDefs =
                    activeRelayLeg != null && relayComparisonLegs.isNotEmpty
                    ? displayedSplitDefs
                          .where((split) => split.id == relayLegFinishSplitId)
                          .toList()
                    : displayedSplitDefs;
                final comparisonRead = activeRelayLeg == null
                    ? _readComparisonData(
                        ref,
                        displayedSplitDefs,
                        comparisonClassIds,
                      )
                    : _ComparisonRead.data([
                        for (final legNumber in relayComparisonLegs)
                          _ComparisonRows(
                            raceClass: _relayLegClass(
                              activeClass,
                              legNumber,
                              loadedResults.length,
                            ),
                            sourceClassId: activeClass.id,
                            results: relayLegRaceResults(
                              loadedResults,
                              legNumber,
                            ),
                          ),
                      ]);
                if (comparisonRead.isLoading && comparisonRead.rows.isEmpty) {
                  return LoadingState(
                    label: l10n.loadingResults,
                    onRetry: () => refreshAppData(ref),
                  );
                }
                if (comparisonRead.error != null) {
                  return ErrorState(
                    title: l10n.couldNotReadResults,
                    error: comparisonRead.error!,
                    onRetry: () => refreshAppData(ref),
                  );
                }
                final isLoadingMore =
                    (results.isLoading && results.hasValue) ||
                    comparisonRead.isLoading;
                final pendingPages = [
                  ?_query(activeClass).nextPage(ref, loadedResults.length),
                  if (activeRelayLeg == null)
                    for (final comparison in comparisonRead.rows)
                      ?_query(
                        comparison.raceClass,
                      ).nextPage(ref, comparison.results.length),
                ];
                final canLoadMore = pendingPages.isNotEmpty;
                final tableRows = _buildTableRows(
                  primaryClass: primaryViewClass,
                  primaryResults: displayedPrimaryResults,
                  comparisons: comparisonRead.rows,
                  linkedAthleteId: linkedAthleteId,
                  linkedClubName: linkedAffiliations?.clubName,
                  linkedTeamName: linkedAffiliations?.teamName,
                  favoriteAthleteIds: favoriteAthleteIds,
                );
                final baseRow = compareSelection == null
                    ? null
                    : tableRows.where((row) {
                        return row.sourceClassId == compareSelection!.classId &&
                            row.result.detailResultId ==
                                compareSelection!.resultId &&
                            row.result.relayLegNumber ==
                                compareSelection!.relayLegNumber;
                      }).firstOrNull;
                final hasBiathlonData = BiathlonTable.hasBiathlonData(
                  tableRows,
                );
                final allSplitOptions = _splitOptions(
                  selectableSplitDefs,
                  displayedPrimaryResults,
                  hasBiathlonData,
                );
                final splitOptions =
                    activeRelayLeg != null && relayComparisonLegs.isNotEmpty
                    ? allSplitOptions
                          .where(
                            (split) =>
                                split.id == relayLegFinishSplitId ||
                                split.id == biathlonSplitId,
                          )
                          .toList()
                    : allSplitOptions;
                final activeSplitId = _activeSplitId(
                  selectedSplitId,
                  splitOptions,
                );
                final isBiathlonSplit = activeSplitId == biathlonSplitId;
                final rangeSplitOptions = splitOptions
                    .where((split) => split.id != biathlonSplitId)
                    .toList();
                final activeSplitRange = isBiathlonSplit
                    ? null
                    : _activeSplitRange(
                        requestedSplitRange,
                        activeSplitId,
                        rangeSplitOptions,
                      );
                final selectedResultSplitId =
                    activeSplitRange?.toSplitId ?? activeSplitId;
                final effectiveSortMode =
                    activeSplitRange?.isIndependent == true
                    ? ResultSortMode.split
                    : sortMode;
                final comparisonTarget = activeRegressionSelection?.target;
                final (
                  subject: currentMeasure,
                  data: distributionData,
                ) = buildResultDistribution(
                  tableRows: tableRows,
                  analysisClassId: primaryViewClass.id,
                  visibleSplits: rangeSplitOptions,
                  isBiathlonSplit: isBiathlonSplit,
                  activeSplitId: selectedResultSplitId,
                  splitRange: activeSplitRange,
                  sortMode: effectiveSortMode,
                  biathlonSortKey: biathlonSortKey,
                  comparisonTarget: comparisonTarget,
                );
                final effectiveBiathlonKey = isBiathlonSplit
                    ? currentMeasure.key
                    : biathlonSortKey;
                Future<ResultDistributionData?> loadFullDistributionData() {
                  return _loadFullDistributionData(
                    ref: ref,
                    primarySplitDefs: selectableSplitDefs,
                    visibleSplits: rangeSplitOptions,
                    comparisonClassIds: comparisonClassIds,
                    relayLegNumber: activeRelayLeg,
                    relayComparisonLegNumbers: relayComparisonLegs,
                    isBiathlonSplit: isBiathlonSplit,
                    activeSplitId: selectedResultSplitId,
                    splitRange: activeSplitRange,
                    sortMode: effectiveSortMode,
                    biathlonSortKey: effectiveBiathlonKey,
                    comparisonTarget: comparisonTarget,
                    linkedAthleteId: linkedAthleteId,
                    linkedClubName: linkedAffiliations?.clubName,
                    linkedTeamName: linkedAffiliations?.teamName,
                    favoriteAthleteIds: favoriteAthleteIds,
                  );
                }

                void chooseFromResults() {
                  ref
                      .read(_regressionSelectionProvider.notifier)
                      .state = _RegressionSelection(
                    eventId: eventId,
                    stageId: activeStage.id,
                    classId: classId,
                    sourceLocation: GoRouterState.of(context).uri.toString(),
                    subject: currentMeasure,
                    sortMode: effectiveSortMode,
                    biathlonKey: effectiveBiathlonKey,
                  );
                }

                void restoreSubject() {
                  final selection = activeRegressionSelection;
                  if (selection == null) return;
                  ref.read(resultSortModeProvider(eventId).notifier).state =
                      selection.sortMode;
                  ref.read(biathlonSortKeyProvider.notifier).state =
                      selection.biathlonKey;
                  context.go(selection.sourceLocation);
                }

                if (comparisonTarget != null &&
                    !_returnDialogScheduled &&
                    GoRouterState.of(context).uri.toString() ==
                        activeRegressionSelection!.sourceLocation) {
                  _returnDialogScheduled = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    _returnDialogScheduled = false;
                    ref.read(_regressionSelectionProvider.notifier).state =
                        null;
                    showResultAnalysisDialog(
                      context,
                      data: distributionData,
                      loadData: () async {
                        final fullData = await loadFullDistributionData();
                        if (fullData == null ||
                            !fullData.regressionTargets.any(
                              (target) => target.key == 'selected',
                            )) {
                          return null;
                        }
                        return fullData;
                      },
                      loadingLabel: l10n.loadingResults,
                      errorTitle: l10n.couldNotReadResults,
                      openRegression: true,
                      initialRegressionTargetKey: 'selected',
                      onChooseFromResultsList: chooseFromResults,
                    );
                  });
                }

                void loadMoreResults() {
                  for (final loadPage in pendingPages) {
                    loadPage();
                  }
                }

                final stickyClassHeader = _StickyResultClassHeader(
                  raceClass: primaryViewClass,
                  stage: activeStage,
                  leading: headingLeading,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (availableRelayLegs.isNotEmpty) ...[
                      RelayLegSelector(
                        legNumbers: availableRelayLegs,
                        activeLegNumber: activeRelayLeg,
                        comparisonLegNumbers: relayComparisonLegs,
                        onPrimaryChanged: (legNumber) {
                          ref
                                  .read(_regressionSelectionProvider.notifier)
                                  .state =
                              null;
                          ref
                                  .read(
                                    relayComparisonLegNumbersProvider(
                                      relaySelectionArgs,
                                    ).notifier,
                                  )
                                  .state =
                              [];
                          context.go(
                            resultsLocation(
                              eventId: eventId,
                              classId: classId,
                              stageId: activeStage.id,
                              relayLegNumber: legNumber,
                              splitId: legNumber == null
                                  ? null
                                  : relayLegFinishSplitId,
                            ),
                          );
                        },
                        onComparisonChanged: (legNumber, selected) {
                          final next = [...relayComparisonLegs];
                          if (selected) {
                            if (!next.contains(legNumber)) {
                              next.add(legNumber);
                            }
                          } else {
                            next.remove(legNumber);
                          }
                          next.sort();
                          ref
                                  .read(
                                    relayComparisonLegNumbersProvider(
                                      relaySelectionArgs,
                                    ).notifier,
                                  )
                                  .state =
                              next;
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (compareSelection != null) ...[
                      _CompareSelectionBanner(
                        baseName: baseRow?.result.name ?? 'Valgt utover',
                        onCancel: () => context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitId: selectedResultSplitId,
                            splitRange: activeSplitRange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (activeRegressionSelection != null &&
                        activeRegressionSelection.target == null) ...[
                      Card(
                        key: const Key('regression-list-selection'),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              Text(
                                l10n.regressionSelectFromList(
                                  activeRegressionSelection.subject.label,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  restoreSubject();
                                  ref
                                          .read(
                                            _regressionSelectionProvider
                                                .notifier,
                                          )
                                          .state =
                                      null;
                                },
                                child: Text(l10n.regressionCancel),
                              ),
                              FilledButton(
                                key: const Key('regression-list-apply'),
                                onPressed: () {
                                  ref
                                      .read(
                                        _regressionSelectionProvider.notifier,
                                      )
                                      .state = activeRegressionSelection
                                      .withTarget(currentMeasure);
                                  restoreSubject();
                                },
                                child: Text(l10n.regressionApply),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    _SplitAndInfoRow(
                      sticky: false,
                      splitOptions: splitOptions,
                      rangeSplitOptions: rangeSplitOptions,
                      selectedSplitId: selectedResultSplitId,
                      splitRange: activeSplitRange,
                      distributionData: distributionData,
                      loadFullDistributionData: loadFullDistributionData,
                      onChooseFromResultsList: chooseFromResults,
                      searchField: _ResultSearchField(
                        key: ValueKey(
                          '${searchArgs.eventId}/${searchArgs.classId}',
                        ),
                        initialQuery: searchQuery,
                        onChanged: (value) {
                          ref
                                  .read(
                                    resultSearchQueryProvider(
                                      searchArgs,
                                    ).notifier,
                                  )
                                  .state =
                              value;
                          if (value.trim().isNotEmpty) {
                            _loadAllResultsForSearch(ref, comparisonClassIds);
                          }
                        },
                      ),
                      onSplitChanged: (value) {
                        ref
                            .read(settingsControllerProvider.notifier)
                            .setPreferredSplit(value);
                        context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitId: value,
                            compareBaseClassId: compareSelection?.classId,
                            compareBaseResultId: compareSelection?.resultId,
                            compareBaseRelayLegNumber:
                                compareSelection?.relayLegNumber,
                          ),
                        );
                      },
                      onRangeToggle: () {
                        if (activeSplitRange != null) {
                          context.go(
                            resultsLocation(
                              eventId: eventId,
                              classId: classId,
                              stageId: activeStage.id,
                              relayLegNumber: activeRelayLeg,
                              splitId: selectedResultSplitId,
                              compareBaseClassId: compareSelection?.classId,
                              compareBaseResultId: compareSelection?.resultId,
                              compareBaseRelayLegNumber:
                                  compareSelection?.relayLegNumber,
                            ),
                          );
                          return;
                        }
                        final range = _initialSplitRange(
                          activeSplitId,
                          rangeSplitOptions,
                        );
                        if (range == null) return;
                        context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitRange: range,
                            compareBaseClassId: compareSelection?.classId,
                            compareBaseResultId: compareSelection?.resultId,
                            compareBaseRelayLegNumber:
                                compareSelection?.relayLegNumber,
                          ),
                        );
                      },
                      onRangeFromChanged: (value) {
                        final current = activeSplitRange;
                        if (current == null) return;
                        final next = _normalizeSplitRange(
                          current.copyWith(
                            fromSplitId: value,
                            clearFromSplitId: value == null,
                          ),
                          rangeSplitOptions,
                        );
                        context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitId: next?.toSplitId ?? selectedResultSplitId,
                            splitRange: next,
                            compareBaseClassId: compareSelection?.classId,
                            compareBaseResultId: compareSelection?.resultId,
                            compareBaseRelayLegNumber:
                                compareSelection?.relayLegNumber,
                          ),
                        );
                      },
                      onRangeToChanged: (value) {
                        if (value == null) return;
                        final current = activeSplitRange;
                        if (current == null) return;
                        final next = _normalizeSplitRange(
                          current.copyWith(toSplitId: value),
                          rangeSplitOptions,
                        );
                        ref
                            .read(settingsControllerProvider.notifier)
                            .setPreferredSplit(next?.toSplitId);
                        context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitId: next?.toSplitId ?? selectedResultSplitId,
                            splitRange: next,
                            compareBaseClassId: compareSelection?.classId,
                            compareBaseResultId: compareSelection?.resultId,
                            compareBaseRelayLegNumber:
                                compareSelection?.relayLegNumber,
                          ),
                        );
                      },
                      onIndependentChanged: (enabled) {
                        final current = activeSplitRange;
                        if (current == null) return;
                        final next = _normalizeSplitRange(
                          current.copyWith(isIndependent: enabled),
                          rangeSplitOptions,
                        );
                        context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitId: next?.toSplitId ?? selectedResultSplitId,
                            splitRange: next,
                            compareBaseClassId: compareSelection?.classId,
                            compareBaseResultId: compareSelection?.resultId,
                            compareBaseRelayLegNumber:
                                compareSelection?.relayLegNumber,
                          ),
                        );
                      },
                      onIncludedSplitsChanged: (splitIds) {
                        final current = activeSplitRange;
                        if (current == null || !current.isIndependent) {
                          return;
                        }
                        final next = _normalizeSplitRange(
                          current.copyWith(includedSplitIds: splitIds),
                          rangeSplitOptions,
                        );
                        if (next != null) {
                          ref
                              .read(settingsControllerProvider.notifier)
                              .setPreferredSplit(next.toSplitId);
                        }
                        context.go(
                          resultsLocation(
                            eventId: eventId,
                            classId: classId,
                            stageId: activeStage.id,
                            relayLegNumber: activeRelayLeg,
                            splitId: next?.toSplitId ?? selectedResultSplitId,
                            splitRange: next,
                            compareBaseClassId: compareSelection?.classId,
                            compareBaseResultId: compareSelection?.resultId,
                            compareBaseRelayLegNumber:
                                compareSelection?.relayLegNumber,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    if (activeStage.profile == ResultProfile.sprint &&
                        rangeSplitOptions.isNotEmpty)
                      SprintPodiumReference(
                        eventId: eventId,
                        stageId: activeStage.id,
                        classId: classId,
                        splits: rangeSplitOptions,
                      ),
                    isBiathlonSplit
                        ? BiathlonTable(
                            rows: tableRows,
                            searchQuery: searchQuery,
                            sortKey: effectiveBiathlonKey,
                            onSortKeyChanged: (value) {
                              ref.read(biathlonSortKeyProvider.notifier).state =
                                  value;
                            },
                            tableDensity: settings.tableDensity,
                            affiliationView: affiliationView,
                            onAffiliationViewToggle: () {
                              ref
                                      .read(
                                        resultAffiliationViewProvider.notifier,
                                      )
                                      .state =
                                  affiliationView == ResultAffiliationView.club
                                  ? ResultAffiliationView.team
                                  : ResultAffiliationView.club;
                            },
                            disabledResultId: baseRow?.result.id,
                            onLoadMore: canLoadMore ? loadMoreResults : null,
                            isLoadingMore: isLoadingMore,
                            pageScrollController: pageScrollController,
                            stickyClassHeader: stickyClassHeader,
                            onAthleteTap: (row) {
                              _openAthlete(
                                context,
                                row,
                                compareSelection,
                                splitId: selectedResultSplitId,
                                splitRange: activeSplitRange,
                              );
                            },
                          )
                        : ResultsTable(
                            rows: tableRows,
                            searchQuery: searchQuery,
                            selectedSplitId: selectedResultSplitId,
                            splitRange: activeSplitRange,
                            sortMode: effectiveSortMode,
                            onSortModeChanged: (value) {
                              ref
                                      .read(
                                        resultSortModeProvider(
                                          eventId,
                                        ).notifier,
                                      )
                                      .state =
                                  value;
                            },
                            tableDensity: settings.tableDensity,
                            affiliationView: affiliationView,
                            onAffiliationViewToggle: () {
                              ref
                                      .read(
                                        resultAffiliationViewProvider.notifier,
                                      )
                                      .state =
                                  affiliationView == ResultAffiliationView.club
                                  ? ResultAffiliationView.team
                                  : ResultAffiliationView.club;
                            },
                            disabledResultId: baseRow?.result.id,
                            onLoadMore: canLoadMore ? loadMoreResults : null,
                            isLoadingMore: isLoadingMore,
                            pageScrollController: pageScrollController,
                            stickyClassHeader: stickyClassHeader,
                            onAthleteTap: (row) {
                              _openAthlete(
                                context,
                                row,
                                compareSelection,
                                splitId: selectedResultSplitId,
                                splitRange: activeSplitRange,
                              );
                            },
                          ),
                    const SizedBox(height: 10),
                    _InfoCard(
                      event: event,
                      raceClass: primaryViewClass,
                      resultCount:
                          activeRelayLeg == null && activeClass.resultCount > 0
                          ? activeClass.resultCount
                          : tableRows.length,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _openAthlete(
    BuildContext context,
    ResultTableRow row,
    _CompareSelection? compareSelection, {
    required String? splitId,
    required SplitRangeSelection? splitRange,
  }) {
    if (compareSelection == null) {
      context.go(
        athleteLocation(
          eventId: eventId,
          classId: row.sourceClassId ?? row.classId,
          resultId: row.result.detailResultId,
          stageId: row.stageId,
          relayLegNumber: row.result.relayLegNumber,
          splitId: splitId,
          splitRange: splitRange,
        ),
      );
      return;
    }
    context.go(
      athleteLocation(
        eventId: eventId,
        classId: compareSelection.classId,
        resultId: compareSelection.resultId,
        stageId: activeStage.id,
        relayLegNumber: compareSelection.relayLegNumber,
        splitId: splitId,
        splitRange: splitRange,
        compareWithResultId: row.result.detailResultId,
        compareWithRelayLegNumber: row.result.relayLegNumber,
      ),
    );
  }

  List<SplitOption> _splitOptions(
    List<SplitDef> splitDefs,
    List<RaceResult> results,
    bool hasBiathlonData,
  ) {
    final options = buildSplitOptions(splitDefs, results);
    if (!hasBiathlonData) return options;
    return [
      ...options,
      const SplitOption(
        id: biathlonSplitId,
        label: 'Skiskytinganalyse',
        sort: 1000000,
        kind: 'analysis',
      ),
    ];
  }

  String? _activeSplitId(String? preferredSplitId, List<SplitOption> options) {
    if (options.isEmpty) return null;
    for (final split in options) {
      if (split.id == preferredSplitId) return split.id;
    }
    for (final split in options.reversed) {
      if (split.kind.toLowerCase() == 'finish') return split.id;
    }
    for (final split in options.reversed) {
      if (split.id != biathlonSplitId) return split.id;
    }
    return options.last.id;
  }

  SplitRangeSelection? _activeSplitRange(
    SplitRangeSelection? requested,
    String? activeSplitId,
    List<SplitOption> splitOptions,
  ) {
    if (requested == null || activeSplitId == null || splitOptions.isEmpty) {
      return null;
    }
    return _normalizeSplitRange(requested, splitOptions);
  }

  SplitRangeSelection? _initialSplitRange(
    String? activeSplitId,
    List<SplitOption> splitOptions,
  ) {
    if (activeSplitId == null || splitOptions.isEmpty) return null;
    final toIndex = splitOptions.indexWhere(
      (split) => split.id == activeSplitId,
    );
    if (toIndex < 0) return null;
    return _normalizeSplitRange(
      SplitRangeSelection(
        fromSplitId: toIndex > 0 ? splitOptions[toIndex - 1].id : null,
        toSplitId: activeSplitId,
      ),
      splitOptions,
    );
  }

  SplitRangeSelection? _normalizeSplitRange(
    SplitRangeSelection range,
    List<SplitOption> splitOptions,
  ) {
    if (splitOptions.isEmpty) return null;
    final toIndex = splitOptions.indexWhere(
      (split) => split.id == range.toSplitId,
    );
    if (toIndex < 0) return null;

    if (range.isIndependent) {
      final requestedIds = range.includedSplitIds.toSet();
      final includedSplitIds = splitOptions
          .where((split) => requestedIds.contains(split.id))
          .map((split) => split.id)
          .toList();
      if (includedSplitIds.isEmpty) return null;
      final focusedId = includedSplitIds.last;
      return SplitRangeSelection(
        fromSplitId: range.fromSplitId,
        toSplitId: focusedId,
        includedSplitIds: includedSplitIds,
        isIndependent: true,
      );
    }

    final requestedFromId = range.fromSplitId;
    final fromIndex = requestedFromId == null
        ? -1
        : splitOptions.indexWhere((split) => split.id == requestedFromId);
    if (fromIndex < -1 || fromIndex >= toIndex) return null;

    final includedSplitIds = splitOptions
        .skip(fromIndex + 1)
        .take(toIndex - fromIndex)
        .map((split) => split.id)
        .toList();
    return SplitRangeSelection(
      fromSplitId: fromIndex >= 0 ? splitOptions[fromIndex].id : null,
      toSplitId: splitOptions[toIndex].id,
      includedSplitIds: includedSplitIds,
      isIndependent: false,
    );
  }

  _ClassQuery _query(ResultClass raceClass) =>
      _ClassQuery(eventId, raceClass, activeStage);

  void _loadAllResultsForSearch(
    WidgetRef ref,
    List<String> comparisonClassIds,
  ) {
    final classIds = {activeClass.id, ...comparisonClassIds};
    for (final raceClass in classes) {
      if (!classIds.contains(raceClass.id) || raceClass.resultCount <= 0) {
        continue;
      }
      final limit = _query(raceClass).limit;
      if (ref.read(limit) < raceClass.resultCount) {
        ref.read(limit.notifier).state = raceClass.resultCount;
      }
    }
  }

  Future<ResultDistributionData?> _loadFullDistributionData({
    required WidgetRef ref,
    required List<SplitDef> primarySplitDefs,
    required List<SplitOption> visibleSplits,
    required List<String> comparisonClassIds,
    required int? relayLegNumber,
    required List<int> relayComparisonLegNumbers,
    required bool isBiathlonSplit,
    required String? activeSplitId,
    required SplitRangeSelection? splitRange,
    required ResultSortMode sortMode,
    required String biathlonSortKey,
    ResultMeasure? comparisonTarget,
    required String? linkedAthleteId,
    required String? linkedClubName,
    required String? linkedTeamName,
    required Set<String> favoriteAthleteIds,
  }) async {
    final repository = ref.read(resultsRepositoryProvider);
    final rawPrimaryResults = await repository.fetchStageResults(
      eventId,
      activeStage.id,
      activeClass.id,
    );
    final primaryResults = relayLegNumber == null
        ? rawPrimaryResults
        : relayLegRaceResults(rawPrimaryResults, relayLegNumber);
    final primaryClass = relayLegNumber == null
        ? activeClass
        : _relayLegClass(activeClass, relayLegNumber, primaryResults.length);
    final comparisons = relayLegNumber == null
        ? await _fetchFullComparisonData(
            ref,
            primarySplitDefs,
            comparisonClassIds,
          )
        : [
            for (final legNumber in relayComparisonLegNumbers)
              _ComparisonRows(
                raceClass: _relayLegClass(
                  activeClass,
                  legNumber,
                  rawPrimaryResults.length,
                ),
                sourceClassId: activeClass.id,
                results: relayLegRaceResults(rawPrimaryResults, legNumber),
              ),
          ];
    final tableRows = _buildTableRows(
      primaryClass: primaryClass,
      primaryResults: primaryResults,
      comparisons: comparisons,
      linkedAthleteId: linkedAthleteId,
      linkedClubName: linkedClubName,
      linkedTeamName: linkedTeamName,
      favoriteAthleteIds: favoriteAthleteIds,
    );
    if (tableRows.isEmpty) return null;
    if (isBiathlonSplit && !BiathlonTable.hasBiathlonData(tableRows)) {
      return null;
    }
    return buildResultDistribution(
      tableRows: tableRows,
      analysisClassId: primaryClass.id,
      visibleSplits: visibleSplits,
      isBiathlonSplit: isBiathlonSplit,
      activeSplitId: activeSplitId,
      splitRange: splitRange,
      sortMode: sortMode,
      biathlonSortKey: biathlonSortKey,
      comparisonTarget: comparisonTarget,
    ).data;
  }

  Future<List<_ComparisonRows>> _fetchFullComparisonData(
    WidgetRef ref,
    List<SplitDef> primarySplitDefs,
    List<String> comparisonClassIds,
  ) async {
    final primarySignature = _splitSignature(primarySplitDefs);
    final classesById = {
      for (final raceClass in classes) raceClass.id: raceClass,
    };
    final repository = ref.read(resultsRepositoryProvider);
    final reads = [
      for (final classId in comparisonClassIds)
        if (classesById[classId] != null && classId != activeClass.id)
          () async {
            final raceClass = classesById[classId]!;
            final query = _query(raceClass);
            final splitDefs = await ref.read(query.splits.future);
            if (_splitSignature(splitDefs) != primarySignature) return null;
            final stageId = query.stageId;
            final results = stageId == null
                ? await repository.fetchResults(eventId, raceClass.id)
                : await repository.fetchStageResults(
                    eventId,
                    stageId,
                    raceClass.id,
                  );
            return _ComparisonRows(raceClass: raceClass, results: results);
          }(),
    ];
    return (await Future.wait(reads)).whereType<_ComparisonRows>().toList();
  }

  _ComparisonRead _readComparisonData(
    WidgetRef ref,
    List<SplitDef> primarySplitDefs,
    List<String> comparisonClassIds,
  ) {
    final primarySignature = _splitSignature(primarySplitDefs);
    final comparisons = <_ComparisonRows>[];
    var isLoading = false;
    final classesById = {
      for (final raceClass in classes) raceClass.id: raceClass,
    };

    for (final classId in comparisonClassIds) {
      final raceClass = classesById[classId];
      if (raceClass == null) continue;
      if (raceClass.id == activeClass.id) continue;

      final query = _query(raceClass);
      final splitDefs = ref.watch(query.splits);
      final splitDefData = splitDefs.value;
      if (splitDefs.isLoading && splitDefData == null) {
        return const _ComparisonRead.loading();
      }
      if (splitDefs.hasError && splitDefData == null) {
        return _ComparisonRead.error(splitDefs.error!);
      }
      if (splitDefs.isLoading) isLoading = true;
      if (splitDefData == null ||
          _splitSignature(splitDefData) != primarySignature) {
        continue;
      }

      final results = ref.watch(query.results);
      final resultData = results.value;
      if (results.isLoading && resultData == null) {
        return const _ComparisonRead.loading();
      }
      if (results.hasError && resultData == null) {
        return _ComparisonRead.error(results.error!);
      }
      if (results.isLoading) isLoading = true;
      comparisons.add(
        _ComparisonRows(raceClass: raceClass, results: resultData ?? const []),
      );
    }

    return _ComparisonRead.data(comparisons, isLoading: isLoading);
  }

  List<ResultTableRow> _buildTableRows({
    required ResultClass primaryClass,
    required List<RaceResult> primaryResults,
    required List<_ComparisonRows> comparisons,
    String? linkedAthleteId,
    String? linkedClubName,
    String? linkedTeamName,
    Set<String> favoriteAthleteIds = const <String>{},
  }) {
    final groups = [
      _ComparisonRows(
        raceClass: primaryClass,
        sourceClassId: activeClass.id,
        results: primaryResults,
      ),
      ...comparisons,
    ];
    final rows = <ResultTableRow>[];
    for (final (index, group) in groups.indexed) {
      final stageId = group.sourceClassId == null
          ? _query(group.raceClass).stageId
          : activeStage.id;
      final ranks = ranksByTime({
        for (final result in group.results)
          if (result.isFinished && result.totalMs != null)
            result: result.totalMs!,
      });
      for (final result in group.results) {
        final stored = result.relayOverallRank ?? result.finishRank;
        final rank = ranks[result];
        final original = rank == null
            ? result.placementLabel
            : (stored != null && stored > 0 ? stored : rank).toString();
        rows.add(
          ResultTableRow(
            result: result,
            classId: group.raceClass.id,
            sourceClassId: group.sourceClassId,
            stageId: stageId,
            className: group.raceClass.name,
            color: comparisons.isEmpty ? null : _classColor(index),
            originalPlacementLabel: original,
            highlight: resultHighlightFor(
              result,
              linkedAthleteId: linkedAthleteId,
              linkedClubName: linkedClubName,
              linkedTeamName: linkedTeamName,
              favoriteAthleteIds: favoriteAthleteIds,
            ),
            isCurrentAthlete: _isCurrentAthlete(result, linkedAthleteId),
          ),
        );
      }
    }
    return rows;
  }
}

bool _isCurrentAthlete(RaceResult result, String? linkedAthleteId) {
  final athleteId = result.athleteId?.trim();
  final currentAthleteId = linkedAthleteId?.trim();
  return athleteId != null &&
      athleteId.isNotEmpty &&
      currentAthleteId != null &&
      athleteId == currentAthleteId;
}

class _CompareSelection {
  const _CompareSelection({
    required this.classId,
    required this.resultId,
    this.relayLegNumber,
  });

  static _CompareSelection? tryParse({
    String? classId,
    String? resultId,
    int? relayLegNumber,
  }) {
    if (classId == null ||
        classId.trim().isEmpty ||
        resultId == null ||
        resultId.trim().isEmpty) {
      return null;
    }
    return _CompareSelection(
      classId: classId,
      resultId: resultId,
      relayLegNumber: relayLegNumber,
    );
  }

  final String classId;
  final String resultId;
  final int? relayLegNumber;
}

class _CompareSelectionBanner extends StatelessWidget {
  const _CompareSelectionBanner({
    required this.baseName,
    required this.onCancel,
  });

  final String baseName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.primary.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(Icons.compare_arrows, color: palette.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Velg motstander for $baseName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.outlined(
            tooltip: 'Avbryt',
            onPressed: onCancel,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

/// All reads, pagination and detail links for a comparison must address
/// the same stage. Legacy classes may have no explicit primary stage.
class _ClassQuery {
  _ClassQuery(this.eventId, this.raceClass, CompetitionStage activeStage)
    : stageId = activeStage.supportsClass(raceClass.id)
          ? activeStage.id
          : raceClass.primaryStageId;

  final String eventId;
  final ResultClass raceClass;
  final String? stageId;

  ({String eventId, String classId}) get _classArgs =>
      (eventId: eventId, classId: raceClass.id);
  ({String eventId, String stageId, String classId}) get _stageArgs =>
      (eventId: eventId, stageId: stageId!, classId: raceClass.id);

  StreamProvider<List<SplitDef>> get splits => stageId == null
      ? splitDefsProvider(_classArgs)
      : stageSplitDefsProvider(_stageArgs);
  StreamProvider<List<RaceResult>> get results => stageId == null
      ? raceResultsProvider(_classArgs)
      : stageResultsProvider(_stageArgs);
  StateProvider<int> get limit => stageId == null
      ? raceResultsLimitProvider(_classArgs)
      : stageResultsLimitProvider(_stageArgs);

  VoidCallback? nextPage(WidgetRef ref, int loadedCount) {
    final count = raceClass.resultCount;
    if (count > 0 && loadedCount >= count) return null;
    final provider = limit;
    final current = ref.read(provider);
    if (loadedCount < current) return null;
    return () {
      if (ref.read(provider) == current) {
        ref.read(provider.notifier).state = current + raceResultsPageSize;
      }
    };
  }
}

class _ComparisonRows {
  const _ComparisonRows({
    required this.raceClass,
    required this.results,
    this.sourceClassId,
  });

  final ResultClass raceClass;
  final List<RaceResult> results;
  final String? sourceClassId;
}

class _ComparisonRead {
  const _ComparisonRead.data(this.rows, {this.isLoading = false})
    : error = null;

  const _ComparisonRead.loading()
    : rows = const [],
      isLoading = true,
      error = null;

  const _ComparisonRead.error(this.error) : rows = const [], isLoading = false;

  final List<_ComparisonRows> rows;
  final bool isLoading;
  final Object? error;
}

String _splitSignature(List<SplitDef> splitDefs) {
  final parts = [...splitDefs]
    ..sort((a, b) {
      if (a.sort != b.sort) return a.sort - b.sort;
      return a.id.compareTo(b.id);
    });
  return parts
      .map((split) => '${split.id}:${split.sort}:${split.kind}:${split.label}')
      .join('|');
}

Color _classColor(int index) {
  const colors = [
    Color(0xFF5CC8B2),
    Color(0xFFF4B45F),
    Color(0xFF8ED8FF),
    Color(0xFFFF8E72),
    Color(0xFFBBA6FF),
    Color(0xFF7EE081),
  ];
  return colors[index % colors.length];
}

ResultClass _relayLegClass(ResultClass source, int legNumber, int resultCount) {
  return ResultClass(
    id: '${source.id}::relay-leg-$legNumber',
    name: 'Etappe $legNumber',
    resultCount: resultCount,
    participantCount: resultCount,
    etappeUid: source.etappeUid,
    etappeName: source.etappeName,
    etappeKm: source.etappeKm,
    primaryStageId: source.primaryStageId,
  );
}

class _MobileClassMenu extends StatelessWidget {
  const _MobileClassMenu({
    required this.eventId,
    required this.activeStage,
    required this.classes,
    required this.selectedClassId,
    required this.activeSplitDefs,
    required this.onChanged,
  });

  final String eventId;
  final CompetitionStage activeStage;
  final List<ResultClass> classes;
  final String selectedClassId;
  final AsyncValue<List<SplitDef>> activeSplitDefs;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('mobile-class-menu-button'),
      tooltip: 'Vis klasser',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 36),
      onPressed: () => _open(context),
      icon: const Icon(Icons.chevron_right),
    );
  }

  Future<void> _open(BuildContext context) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Lukk klasser',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, _, _) {
        final width = MediaQuery.sizeOf(dialogContext).width * 0.7;
        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            key: const Key('mobile-class-panel'),
            width: width,
            height: MediaQuery.sizeOf(dialogContext).height,
            child: SafeArea(
              child: Material(
                type: MaterialType.transparency,
                child: _ClassSidebar(
                  eventId: eventId,
                  activeStage: activeStage,
                  classes: classes,
                  selectedClassId: selectedClassId,
                  activeSplitDefs: activeSplitDefs,
                  collapsed: false,
                  showCollapseToggle: false,
                  onCollapseChanged: (_) {},
                  onChanged: (value) {
                    Navigator.of(dialogContext).pop();
                    onChanged(value);
                  },
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );
  }
}

class _ClassSidebar extends ConsumerWidget {
  const _ClassSidebar({
    required this.eventId,
    required this.activeStage,
    required this.classes,
    required this.selectedClassId,
    required this.activeSplitDefs,
    required this.collapsed,
    this.showCollapseToggle = true,
    this.fillAvailableHeight = true,
    required this.onCollapseChanged,
    required this.onChanged,
  });

  final String eventId;
  final CompetitionStage activeStage;
  final List<ResultClass> classes;
  final String selectedClassId;
  final AsyncValue<List<SplitDef>> activeSplitDefs;
  final bool collapsed;
  final bool showCollapseToggle;
  final bool fillAvailableHeight;
  final ValueChanged<bool> onCollapseChanged;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final sortedClasses = sortResultClassesByDistance(classes);
    final disciplineLabel = combinedDisciplineLabel(sortedClasses);
    final comparisonClassIds = ref.watch(comparisonClassIdsProvider);
    final activeSplitDefData = activeSplitDefs.asData?.value;
    final activeSignature = activeSplitDefData == null
        ? null
        : _splitSignature(activeSplitDefData);
    final classList = ListView.separated(
      shrinkWrap: !fillAvailableHeight,
      physics: fillAvailableHeight
          ? null
          : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      itemCount: sortedClasses.length,
      separatorBuilder: (context, index) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final raceClass = sortedClasses[index];
        final selected = raceClass.id == selectedClassId;
        return _ClassTile(
          eventId: eventId,
          activeStage: activeStage,
          raceClass: raceClass,
          selected: selected,
          activeSignature: activeSignature,
          comparisonClassIds: comparisonClassIds,
          onTap: () => onChanged(raceClass.id),
        );
      },
    );
    return Container(
      decoration: BoxDecoration(
        color: palette.panelAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                if (!collapsed)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disciplineLabel ?? l10n.classes,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (disciplineLabel != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            l10n.classes,
                            style: TextStyle(
                              color: palette.mutedText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (showCollapseToggle)
                  IconButton(
                    key: const Key('classes-collapse-toggle'),
                    constraints: BoxConstraints(
                      minWidth: collapsed ? 42 : 48,
                      minHeight: 48,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: collapsed ? 'Vis klasser' : 'Minimer klasser',
                    onPressed: () => onCollapseChanged(!collapsed),
                    icon: Icon(
                      collapsed ? Icons.chevron_right : Icons.chevron_left,
                    ),
                  ),
              ],
            ),
          ),
          if (!collapsed)
            if (fillAvailableHeight) Expanded(child: classList) else classList,
        ],
      ),
    );
  }
}

class _ClassTile extends ConsumerWidget {
  const _ClassTile({
    required this.eventId,
    required this.activeStage,
    required this.raceClass,
    required this.selected,
    required this.activeSignature,
    required this.comparisonClassIds,
    required this.onTap,
  });

  final String eventId;
  final CompetitionStage activeStage;
  final ResultClass raceClass;
  final bool selected;
  final String? activeSignature;
  final List<String> comparisonClassIds;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final splitDefs = ref.watch(
      _ClassQuery(eventId, raceClass, activeStage).splits,
    );
    final splitDefData = splitDefs.asData?.value;
    final classSignature = splitDefData == null
        ? null
        : _splitSignature(splitDefData);
    final canCompare =
        !selected &&
        activeSignature != null &&
        classSignature != null &&
        classSignature == activeSignature;
    final checked = selected || comparisonClassIds.contains(raceClass.id);
    final comparisonIndex = comparisonClassIds.indexOf(raceClass.id);
    final comparisonActive = comparisonClassIds.isNotEmpty;
    final color = selected
        ? (comparisonActive ? _classColor(0) : null)
        : (comparisonIndex >= 0 ? _classColor(comparisonIndex + 1) : null);
    final tileColor = selected
        ? palette.primary.withValues(alpha: 0.16)
        : canCompare
        ? palette.panel
        : palette.panelAlt.withValues(alpha: 0.52);

    return Material(
      color: tileColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? palette.primary : palette.border,
            ),
          ),
          child: Row(
            children: [
              Checkbox(
                value: checked,
                onChanged: selected || !canCompare
                    ? null
                    : (value) {
                        final next = [...comparisonClassIds];
                        if (value ?? false) {
                          if (!next.contains(raceClass.id)) {
                            next.add(raceClass.id);
                          }
                        } else {
                          next.remove(raceClass.id);
                        }
                        ref.read(comparisonClassIdsProvider.notifier).state =
                            next;
                      },
                activeColor: color ?? palette.primary,
              ),
              SizedBox(
                width: 6,
                height: 32,
                child: color == null
                    ? const SizedBox.shrink()
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Opacity(
                  opacity: canCompare || selected || checked ? 1 : 0.58,
                  child: Text(
                    raceClass.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${raceClass.athleteCount}',
                style: TextStyle(
                  color: selected ? palette.primary : palette.mutedText,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompetitionStageSelector extends StatelessWidget {
  const _CompetitionStageSelector({
    required this.stages,
    required this.selectedStageId,
    required this.onChanged,
  });

  final List<CompetitionStage> stages;
  final String selectedStageId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedStageId,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Konkurranseledd'),
      items: [
        for (final stage in stages)
          DropdownMenuItem(value: stage.id, child: Text(stage.name)),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class _ResultTitle extends StatelessWidget {
  const _ResultTitle({
    required this.event,
    required this.raceClass,
    required this.stage,
    this.leading,
  });

  final ResultEvent? event;
  final ResultClass raceClass;
  final CompetitionStage stage;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final subtitle = [
      raceClass.name,
      stage.name,
    ].where((value) => value.trim().isNotEmpty).join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[leading!, SizedBox(width: compact ? 2 : 6)],
        Expanded(
          child: Text(
            subtitle.isEmpty ? event?.name ?? raceClass.name : subtitle,
            key: const Key('result-body-heading'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 20 : 26,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

class _StickyResultClassHeader extends StatelessWidget {
  const _StickyResultClassHeader({
    required this.raceClass,
    required this.stage,
    required this.leading,
  });

  final ResultClass raceClass;
  final CompetitionStage stage;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final label = [
      raceClass.name,
      stage.name,
    ].where((value) => value.trim().isNotEmpty).join(' · ');
    return ColoredBox(
      color: context.palette.panel,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            Expanded(
              child: Text(
                label,
                key: const Key('sticky-result-class-label'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultSearchField extends StatelessWidget {
  const _ResultSearchField({
    super.key,
    required this.initialQuery,
    required this.onChanged,
  });

  final String initialQuery;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('result-search-field'),
      initialValue: initialQuery,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).searchResults,
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }
}

class _SplitAndInfoRow extends StatelessWidget {
  const _SplitAndInfoRow({
    required this.sticky,
    required this.splitOptions,
    required this.rangeSplitOptions,
    required this.selectedSplitId,
    required this.splitRange,
    required this.distributionData,
    required this.loadFullDistributionData,
    required this.onChooseFromResultsList,
    required this.searchField,
    required this.onSplitChanged,
    required this.onRangeToggle,
    required this.onRangeFromChanged,
    required this.onRangeToChanged,
    required this.onIndependentChanged,
    required this.onIncludedSplitsChanged,
  });

  final bool sticky;
  final List<SplitOption> splitOptions;
  final List<SplitOption> rangeSplitOptions;
  final String? selectedSplitId;
  final SplitRangeSelection? splitRange;
  final ResultDistributionData? distributionData;
  final Future<ResultDistributionData?> Function() loadFullDistributionData;
  final VoidCallback onChooseFromResultsList;
  final Widget searchField;
  final ValueChanged<String?> onSplitChanged;
  final VoidCallback onRangeToggle;
  final ValueChanged<String?> onRangeFromChanged;
  final ValueChanged<String?> onRangeToChanged;
  final ValueChanged<bool> onIndependentChanged;
  final ValueChanged<List<String>> onIncludedSplitsChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final splitSelector = SplitSelector(
          splitOptions: splitRange == null ? splitOptions : rangeSplitOptions,
          selectedSplitId: selectedSplitId,
          onChanged: onSplitChanged,
          rangeSelection: splitRange,
          canUseRange: rangeSplitOptions.any(
            (split) => split.id == selectedSplitId,
          ),
          onRangeToggle: onRangeToggle,
          onRangeFromChanged: onRangeFromChanged,
          onRangeToChanged: onRangeToChanged,
          onIndependentChanged: onIndependentChanged,
          onIncludedSplitsChanged: onIncludedSplitsChanged,
        );
        final distributionButton = ResultDistributionButton(
          data: distributionData,
          loadData: loadFullDistributionData,
          loadingLabel: AppLocalizations.of(context).loadingResults,
          errorTitle: AppLocalizations.of(context).couldNotReadResults,
          onSplitSelected: (splitId) => onSplitChanged(splitId),
          onChooseFromResultsList: onChooseFromResultsList,
        );

        if (sticky) {
          return Row(
            key: const Key('sticky-split-controls'),
            children: [
              Expanded(child: splitSelector),
              const SizedBox(width: 10),
              distributionButton,
            ],
          );
        }

        if (constraints.maxWidth < 700) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: splitSelector),
                  const SizedBox(width: 10),
                  distributionButton,
                ],
              ),
              const SizedBox(height: 10),
              searchField,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: splitSelector),
                      const SizedBox(width: 10),
                      distributionButton,
                    ],
                  ),
                  const SizedBox(height: 10),
                  searchField,
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.event,
    required this.raceClass,
    required this.resultCount,
  });

  final ResultEvent? event;
  final ResultClass raceClass;
  final int resultCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Container(
      key: const Key('results-info-card'),
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.panelAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.border),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          _InlineMetric(label: l10n.results, value: '$resultCount'),
          _InlineMetric(
            label: l10n.athlete,
            value: '${raceClass.participantCount}',
          ),
          _InlineMetric(label: l10n.date, value: event?.dateLabel ?? '-'),
          _InlineMetric(label: l10n.sport, value: event?.sportName ?? '-'),
        ],
      ),
    );
  }
}

class _InlineMetric extends StatelessWidget {
  const _InlineMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 92, maxWidth: 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.mutedText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            value.isEmpty ? '-' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
