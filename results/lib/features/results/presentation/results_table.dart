import 'package:flutter/material.dart';
import 'package:results/l10n/app_localizations.dart';

import '../../../core/formatting/time_formatters.dart';
import '../../settings/domain/user_settings.dart';
import '../domain/race_result.dart';
import '../domain/race_result_order.dart';
import '../domain/result_sort_mode.dart';
import '../domain/split_def.dart';

class ResultsTable extends StatelessWidget {
  const ResultsTable({
    super.key,
    required this.rows,
    required this.selectedSplitId,
    required this.splitRange,
    required this.sortMode,
    required this.onSortModeChanged,
    required this.tableDensity,
    required this.affiliationView,
    required this.onAffiliationViewToggle,
    this.disabledResultId,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.pageScrollController,
    this.stickyClassHeader,
    required this.onAthleteTap,
  });

  final List<ResultTableRow> rows;
  final String? selectedSplitId;
  final SplitRangeSelection? splitRange;
  final ResultSortMode sortMode;
  final ValueChanged<ResultSortMode> onSortModeChanged;
  final TableDensity tableDensity;
  final ResultAffiliationView affiliationView;
  final VoidCallback onAffiliationViewToggle;
  final String? disabledResultId;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final String searchQuery;
  final ScrollController? pageScrollController;
  final Widget? stickyClassHeader;
  final ValueChanged<ResultTableRow> onAthleteTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final splitId = splitRange?.toSplitId ?? selectedSplitId;
    final independent = splitRange?.isIndependent == true;
    final mode = independent ? ResultSortMode.split : sortMode;
    final timeFirst = MediaQuery.sizeOf(context).width < 850;
    final time = ResultTableColumn(
      key: ResultSortMode.cumulative.name,
      label: l10n.time.toUpperCase(),
      onSort: independent
          ? null
          : () => onSortModeChanged(ResultSortMode.cumulative),
      text: (result) => independent
          ? '-'
          : splitId == null
          ? result.totalText
          : result.splitValues[splitId]?.cumText ?? '',
    );
    String shooting(RaceResult result) {
      if (splitId == null) return result.shooting;
      final split = result.splitValues[splitId];
      if (split == null) return '';
      return split.additionParts.isEmpty
          ? split.addition
          : split.additionParts.join('+');
    }

    final showShooting = rows.any(
      (row) => shooting(row.result).replaceAll('-', '').trim().isNotEmpty,
    );
    return ResultDataTable(
      rows: rows,
      columns: [
        if (timeFirst) time,
        if (showShooting)
          ResultTableColumn(
            key: 'shooting',
            label: l10n.shooting.toUpperCase(),
            text: shooting,
            numeric: false,
            alignEnd: false,
          ),
        ResultTableColumn(
          key: ResultSortMode.split.name,
          label: l10n.split.toUpperCase(),
          onSort: () => onSortModeChanged(ResultSortMode.split),
          numeric: false,
          text: (result) {
            if (splitRange == null) {
              if (splitId == null) return '-';
              final text = result.splitValues[splitId]?.legText;
              if (text != null && text.isNotEmpty) return text;
            }
            return formatDurationMs(
              resultTimeMs(result, splitId, splitRange, ResultSortMode.split),
            );
          },
        ),
        if (!timeFirst) time,
      ],
      sortKey: mode.name,
      sortValue: (result) => resultTimeMs(result, splitId, splitRange, mode),
      showOriginalPlacement: (result) {
        // Relay legs always keep the team's overall place in parentheses.
        if (result.relayLegNumber != null || mode == ResultSortMode.split) {
          return true;
        }
        if (splitId == null) return false;
        final cumulative = result.splitValues[splitId]?.cumMs;
        return cumulative == null || cumulative != result.totalMs;
      },
      gapLabel: l10n.gap.toUpperCase(),
      tableDensity: tableDensity,
      affiliationView: affiliationView,
      onAffiliationViewToggle: onAffiliationViewToggle,
      onAthleteTap: onAthleteTap,
      disabledResultId: disabledResultId,
      onLoadMore: onLoadMore,
      isLoadingMore: isLoadingMore,
      searchQuery: searchQuery,
      pageScrollController: pageScrollController,
      stickyClassHeader: stickyClassHeader,
    );
  }
}

/// A metric's heading and cells move together when column priorities change.
class ResultTableColumn {
  const ResultTableColumn({
    required this.key,
    required this.label,
    required this.text,
    this.onSort,
    this.numeric = true,
    this.alignEnd = true,
  });

  final String key;
  final String label;
  final String Function(RaceResult) text;
  final VoidCallback? onSort;
  final bool numeric;
  final bool alignEnd;
}

/// The standard and biathlon lists share row order, visibility and navigation.
class ResultDataTable extends StatelessWidget {
  const ResultDataTable({
    super.key,
    required this.rows,
    required this.columns,
    required this.sortKey,
    required this.sortValue,
    required this.tableDensity,
    required this.affiliationView,
    required this.onAffiliationViewToggle,
    required this.disabledResultId,
    required this.onLoadMore,
    required this.isLoadingMore,
    required this.searchQuery,
    required this.pageScrollController,
    required this.stickyClassHeader,
    required this.onAthleteTap,
    this.showOriginalPlacement,
    this.storedRank,
    this.gapLabel,
  });

  final List<ResultTableRow> rows;
  final List<ResultTableColumn> columns;
  final String sortKey;
  final int? Function(RaceResult) sortValue;
  final bool Function(RaceResult)? showOriginalPlacement;
  final int? Function(RaceResult)? storedRank;
  final String? gapLabel;
  final TableDensity tableDensity;
  final ResultAffiliationView affiliationView;
  final VoidCallback onAffiliationViewToggle;
  final String? disabledResultId;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;
  final String searchQuery;
  final ScrollController? pageScrollController;
  final Widget? stickyClassHeader;
  final ValueChanged<ResultTableRow> onAthleteTap;

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 850;
    final ultraCompact = width < 320;
    final showGap = width >= 700 && gapLabel != null;
    final athleteColumnWidth = narrow
        ? (width - (ultraCompact ? 170 : 202)).clamp(72.0, 300.0)
        : 320.0;
    final rowHeight = tableDensity == TableDensity.compact
        ? (narrow ? 38.0 : 42.0)
        : (narrow ? 44.0 : 54.0);
    final club = l10n?.club.toUpperCase() ?? 'KLUBB';
    final sortIndex = columns.indexWhere((column) => column.key == sortKey);

    // Deriving a leg from an older import may walk all its splits. Resolve it
    // once per row before sorting, then rank the full field before search.
    final sorted = [
      for (final row in rows) (row: row, value: sortValue(row.result)),
    ];
    sorted.sort((a, b) {
      final order = compareResultValues(
        a.row.result,
        b.row.result,
        a.value,
        b.value,
      );
      return order != 0 ? order : a.row.classId.compareTo(b.row.classId);
    });
    final ranks = ranksForSortedValues(
      sorted
          .where((item) => item.row.result.isFinished)
          .map((item) => item.value)
          .whereType<int>(),
    );
    final winnerMs = ranks.keys.where((value) => value > 0).firstOrNull;
    final table = RepaintBoundary(
      child: DataTable(
        showCheckboxColumn: false,
        sortColumnIndex: sortIndex < 0 ? null : (narrow ? 2 : 3) + sortIndex,
        sortAscending: true,
        headingRowHeight: narrow ? 36 : 42,
        dataRowMinHeight: rowHeight,
        dataRowMaxHeight: rowHeight + (narrow ? 2 : 8),
        horizontalMargin: narrow ? 0 : 8,
        columnSpacing: narrow ? 4 : 26,
        columns: [
          DataColumn(
            label: Text(
              ultraCompact ? '#' : l10n?.place.toUpperCase() ?? 'PLASS',
            ),
          ),
          DataColumn(label: Text(l10n?.athlete.toUpperCase() ?? 'UTOVER')),
          if (!narrow)
            DataColumn(
              label: ResultAffiliationHeader(
                view: affiliationView,
                clubLabel: '$club/TEAM',
                teamLabel: 'TEAM/$club',
                onToggle: onAffiliationViewToggle,
              ),
            ),
          for (final column in columns)
            DataColumn(
              label: column.onSort == null
                  ? Text(column.label)
                  : SortableTableHeader(label: column.label),
              numeric: column.numeric,
              onSort: column.onSort == null ? null : (_, _) => column.onSort!(),
            ),
          if (showGap) DataColumn(label: Text(gapLabel!), numeric: true),
        ],
        rows: [
          for (final (:row, :value) in sorted)
            if (row.result.matchesSearch(searchQuery))
              DataRow(
                color: _rowColor(context, row),
                onSelectChanged: _isDisabled(row)
                    ? null
                    : (_) => onAthleteTap(row),
                cells: [
                  DataCell(_MonoText(_placement(row, ranks[value]))),
                  DataCell(
                    _NameCell(
                      row: row,
                      compact: width < 600,
                      showBib: width >= 480,
                      width: athleteColumnWidth,
                    ),
                  ),
                  if (!narrow)
                    DataCell(
                      Text(
                        _orDash(row.result.affiliationName(affiliationView)),
                      ),
                    ),
                  for (final column in columns)
                    DataCell(
                      _MonoText(
                        _orDash(column.text(row.result)),
                        alignEnd: column.alignEnd,
                      ),
                    ),
                  if (showGap)
                    DataCell(
                      _MonoText(
                        _gapText(row.result, value, winnerMs),
                        alignEnd: true,
                      ),
                    ),
                ],
              ),
        ],
      ),
    );
    return ResultsLoadMoreViewport(
      onLoadMore: onLoadMore,
      isLoadingMore: isLoadingMore,
      itemCount: rows.length,
      pageScrollController: pageScrollController,
      stickyClassHeader: stickyClassHeader,
      stickyTableHeader: table,
      child: table,
    );
  }

  static String _orDash(String text) => text.isEmpty ? '-' : text;

  String _placement(ResultTableRow row, int? rank) {
    final result = row.result;
    if (result.isClassification) return result.placementLabel;
    final showOriginal = showOriginalPlacement?.call(result) ?? true;
    if (!result.isFinished) {
      final status = result.status.trim();
      final label = status.isEmpty ? 'DNF' : status;
      final relay = result.relayOverallRank;
      if (relay != null && relay > 0) return '$label($relay)';
      return showOriginal ? '$label(DNF)' : label;
    }
    if (rank == null) return showOriginal ? '-' : result.placementLabel;
    final official = storedRank?.call(result);
    if (official != null && official > 0) rank = official;
    final original = row.originalPlacementLabel;
    return showOriginal && original.isNotEmpty ? '$rank($original)' : '$rank';
  }

  static String _gapText(RaceResult result, int? timeMs, int? winnerMs) {
    if (!result.isFinished || winnerMs == null || timeMs == null) return '-';
    final gap = timeMs - winnerMs;
    return gap <= 0 ? '+0.0' : '+${formatDurationMs(gap)}';
  }

  bool _isDisabled(ResultTableRow row) {
    return disabledResultId != null && row.result.id == disabledResultId;
  }

  WidgetStateProperty<Color?>? _rowColor(
    BuildContext context,
    ResultTableRow row,
  ) {
    if (_isDisabled(row)) {
      return WidgetStatePropertyAll(
        Theme.of(context).disabledColor.withValues(alpha: 0.16),
      );
    }
    final color = switch (row.highlight) {
      ResultRowHighlight.favorite => Theme.of(context).colorScheme.tertiary,
      ResultRowHighlight.self => Theme.of(context).colorScheme.primary,
      ResultRowHighlight.affiliationMate => Theme.of(
        context,
      ).colorScheme.secondary,
      ResultRowHighlight.none => null,
    };
    if (color == null) return null;
    final alpha = switch (row.highlight) {
      ResultRowHighlight.favorite => 0.24,
      ResultRowHighlight.self => 0.22,
      ResultRowHighlight.affiliationMate => 0.14,
      ResultRowHighlight.none => 0.0,
    };
    return WidgetStatePropertyAll(color.withValues(alpha: alpha));
  }
}

class SortableTableHeader extends StatefulWidget {
  const SortableTableHeader({super.key, required this.label});

  final String label;

  @override
  State<SortableTableHeader> createState() => _SortableTableHeaderState();
}

class _SortableTableHeaderState extends State<SortableTableHeader> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headingColor =
        theme.dataTableTheme.headingTextStyle?.color ??
        theme.colorScheme.onSurface;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        scale: _hovering ? 1.04 : 1,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          style: TextStyle(color: headingColor, fontWeight: FontWeight.w800),
          child: Text(widget.label),
        ),
      ),
    );
  }
}

class ResultsLoadMoreViewport extends StatelessWidget {
  const ResultsLoadMoreViewport({
    super.key,
    required this.child,
    required this.itemCount,
    required this.isLoadingMore,
    this.onLoadMore,
    this.pageScrollController,
    this.stickyClassHeader,
    this.stickyTableHeader,
  });

  final Widget child;
  final int itemCount;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final ScrollController? pageScrollController;
  final Widget? stickyClassHeader;
  final Widget? stickyTableHeader;

  @override
  Widget build(BuildContext context) {
    if (pageScrollController != null) {
      return _PageEmbeddedResultsViewport(
        pageScrollController: pageScrollController!,
        enableStickyHeaders: MediaQuery.sizeOf(context).width >= 600,
        onLoadMore: onLoadMore,
        isLoadingMore: isLoadingMore,
        itemCount: itemCount,
        stickyClassHeader: stickyClassHeader,
        stickyTableHeader: stickyTableHeader,
        child: child,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final overlayHeight = (constraints.maxHeight * 0.2).clamp(96.0, 180.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              primary: false,
              child: ResultsLoadMoreScrollView(
                onLoadMore: onLoadMore,
                isLoadingMore: isLoadingMore,
                itemCount: itemCount,
                child: child,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: overlayHeight,
              child: IgnorePointer(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  reverseDuration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0, 0.16),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: isLoadingMore
                      ? const TableLoadingMoreIndicator(
                          key: ValueKey('results-loading-more'),
                        )
                      : const SizedBox.shrink(
                          key: ValueKey('results-loading-idle'),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PageEmbeddedResultsViewport extends StatefulWidget {
  const _PageEmbeddedResultsViewport({
    required this.pageScrollController,
    required this.enableStickyHeaders,
    required this.child,
    required this.itemCount,
    required this.isLoadingMore,
    required this.stickyClassHeader,
    required this.stickyTableHeader,
    this.onLoadMore,
  });

  final ScrollController pageScrollController;
  final bool enableStickyHeaders;
  final Widget child;
  final int itemCount;
  final bool isLoadingMore;
  final Widget? stickyClassHeader;
  final Widget? stickyTableHeader;
  final VoidCallback? onLoadMore;

  @override
  State<_PageEmbeddedResultsViewport> createState() =>
      _PageEmbeddedResultsViewportState();
}

class _PageEmbeddedResultsViewportState
    extends State<_PageEmbeddedResultsViewport> {
  static const _loadMoreExtent = 220.0;

  double get _stickyClassHeight =>
      MediaQuery.sizeOf(context).width < 600 ? 40 : 48;
  double get _stickyTableHeight =>
      MediaQuery.sizeOf(context).width < 850 ? 36 : 42;

  bool _loadRequestPending = false;
  bool _loadMoreQueued = false;
  bool _stickyVisible = false;
  bool _syncingHorizontalScroll = false;
  Rect _stickyRect = Rect.zero;
  double _tableContentWidth = 0;
  OverlayEntry? _stickyOverlay;
  ModalRoute<dynamic>? _route;
  final GlobalKey _horizontalViewportKey = GlobalKey();
  final GlobalKey _tableAnchorKey = GlobalKey();
  final ScrollController _bodyHorizontalController = ScrollController();
  final ScrollController _stickyHorizontalController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.pageScrollController.addListener(_handlePageScroll);
    _bodyHorizontalController.addListener(_syncStickyHorizontalScroll);
    _stickyHorizontalController.addListener(_syncBodyHorizontalScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncStickyOverlay();
      _maybeLoadMore();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    _removeRouteListeners();
    _route = route;
    _route?.animation?.addListener(_handleRouteVisibilityChanged);
    _route?.secondaryAnimation?.addListener(_handleRouteVisibilityChanged);
  }

  @override
  void didUpdateWidget(covariant _PageEmbeddedResultsViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageScrollController != widget.pageScrollController) {
      oldWidget.pageScrollController.removeListener(_handlePageScroll);
      widget.pageScrollController.addListener(_handlePageScroll);
    }
    final receivedMoreItems = widget.itemCount > oldWidget.itemCount;
    final loadFinished = oldWidget.isLoadingMore && !widget.isLoadingMore;
    if (receivedMoreItems || loadFinished) _loadRequestPending = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncStickyOverlay();
      _maybeLoadMore();
    });
  }

  @override
  void dispose() {
    _removeRouteListeners();
    widget.pageScrollController.removeListener(_handlePageScroll);
    _bodyHorizontalController.removeListener(_syncStickyHorizontalScroll);
    _stickyHorizontalController.removeListener(_syncBodyHorizontalScroll);
    _bodyHorizontalController.dispose();
    _stickyHorizontalController.dispose();
    _removeStickyOverlay();
    super.dispose();
  }

  void _removeRouteListeners() {
    _route?.animation?.removeListener(_handleRouteVisibilityChanged);
    _route?.secondaryAnimation?.removeListener(_handleRouteVisibilityChanged);
  }

  void _handleRouteVisibilityChanged() {
    if (!mounted) return;
    if (_route?.isCurrent != true) {
      _removeStickyOverlay();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _route?.isCurrent != true) return;
      _syncStickyOverlay();
    });
  }

  void _removeStickyOverlay() {
    _stickyVisible = false;
    _stickyOverlay?.remove();
    _stickyOverlay = null;
  }

  void _handlePageScroll() {
    _maybeLoadMore();
    if (widget.enableStickyHeaders) _updateStickyOverlay();
  }

  void _syncStickyOverlay() {
    if (!widget.enableStickyHeaders || _route?.isCurrent != true) {
      _removeStickyOverlay();
      return;
    }
    _ensureStickyOverlay();
    _updateStickyOverlay();
  }

  void _ensureStickyOverlay() {
    if (!mounted ||
        _route?.isCurrent != true ||
        widget.stickyClassHeader == null ||
        widget.stickyTableHeader == null) {
      _removeStickyOverlay();
      return;
    }
    if (_stickyOverlay != null) return;
    _stickyOverlay = OverlayEntry(builder: _buildStickyOverlay);
    Overlay.of(context).insert(_stickyOverlay!);
  }

  Widget _buildStickyOverlay(BuildContext overlayContext) {
    if (_route?.isCurrent != true || !_stickyVisible || _stickyRect.isEmpty) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(overlayContext).colorScheme;
    return Positioned(
      key: const Key('sticky-results-header'),
      left: _stickyRect.left,
      top: _stickyRect.top,
      width: _stickyRect.width,
      height: _stickyClassHeight + _stickyTableHeight,
      child: Material(
        color: colors.surface,
        elevation: 4,
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              key: const Key('sticky-result-class'),
              height: _stickyClassHeight,
              child: widget.stickyClassHeader,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colors.outlineVariant),
                  bottom: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: SizedBox(
                key: const Key('sticky-table-header'),
                height: _stickyTableHeight,
                child: SingleChildScrollView(
                  controller: _stickyHorizontalController,
                  scrollDirection: Axis.horizontal,
                  primary: false,
                  child: SizedBox(
                    width: _tableContentWidth,
                    height: _stickyTableHeight,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.topLeft,
                        minWidth: _tableContentWidth,
                        maxWidth: _tableContentWidth,
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: SizedBox(
                          width: _tableContentWidth,
                          child: widget.stickyTableHeader,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateStickyOverlay() {
    if (!mounted ||
        _route?.isCurrent != true ||
        !widget.enableStickyHeaders ||
        _stickyOverlay == null ||
        !widget.pageScrollController.hasClients) {
      return;
    }
    final tableBox =
        _tableAnchorKey.currentContext?.findRenderObject() as RenderBox?;
    final horizontalViewportBox =
        _horizontalViewportKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final verticalViewportBox =
        widget.pageScrollController.position.context.storageContext
                .findRenderObject()
            as RenderBox?;
    if (tableBox == null ||
        horizontalViewportBox == null ||
        overlayBox == null ||
        verticalViewportBox == null ||
        !tableBox.hasSize ||
        !horizontalViewportBox.hasSize ||
        !verticalViewportBox.hasSize) {
      return;
    }

    final tableTop = tableBox.localToGlobal(Offset.zero).dy;
    final tableBottom = tableBox
        .localToGlobal(Offset(0, tableBox.size.height))
        .dy;
    final viewportTop = verticalViewportBox.localToGlobal(Offset.zero).dy;
    final stickyHeight = _stickyClassHeight + _stickyTableHeight;
    final visible =
        tableTop <= viewportTop && tableBottom > viewportTop + stickyHeight;
    final viewportOrigin = horizontalViewportBox.localToGlobal(Offset.zero);
    final overlayOrigin = overlayBox.globalToLocal(
      Offset(viewportOrigin.dx, viewportTop),
    );
    final nextRect = Rect.fromLTWH(
      overlayOrigin.dx,
      overlayOrigin.dy,
      horizontalViewportBox.size.width,
      stickyHeight,
    );
    final nextTableWidth = tableBox.size.width;
    final changed =
        visible != _stickyVisible ||
        nextRect != _stickyRect ||
        nextTableWidth != _tableContentWidth;
    _stickyVisible = visible;
    _stickyRect = nextRect;
    _tableContentWidth = nextTableWidth;
    if (!changed) return;
    _stickyOverlay?.markNeedsBuild();
    if (visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncHorizontalOffset(
          _bodyHorizontalController,
          _stickyHorizontalController,
        );
      });
    }
  }

  void _syncStickyHorizontalScroll() {
    _syncHorizontalOffset(
      _bodyHorizontalController,
      _stickyHorizontalController,
    );
  }

  void _syncBodyHorizontalScroll() {
    _syncHorizontalOffset(
      _stickyHorizontalController,
      _bodyHorizontalController,
    );
  }

  void _syncHorizontalOffset(ScrollController source, ScrollController target) {
    if (_syncingHorizontalScroll || !source.hasClients || !target.hasClients) {
      return;
    }
    final nextOffset = source.offset.clamp(
      target.position.minScrollExtent,
      target.position.maxScrollExtent,
    );
    if ((target.offset - nextOffset).abs() < 0.5) return;
    _syncingHorizontalScroll = true;
    target.jumpTo(nextOffset);
    _syncingHorizontalScroll = false;
  }

  void _maybeLoadMore() {
    if (!mounted ||
        widget.onLoadMore == null ||
        !widget.pageScrollController.hasClients) {
      return;
    }
    final position = widget.pageScrollController.position;
    if (position.extentAfter >= _loadMoreExtent ||
        _loadMoreQueued ||
        _loadRequestPending ||
        widget.isLoadingMore) {
      return;
    }
    _loadMoreQueued = true;
    setState(() => _loadRequestPending = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreQueued = false;
      if (!mounted) return;
      widget.onLoadMore?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: _horizontalViewportKey,
      controller: _bodyHorizontalController,
      scrollDirection: Axis.horizontal,
      primary: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KeyedSubtree(key: _tableAnchorKey, child: widget.child),
          if (widget.isLoadingMore || _loadRequestPending)
            const PendingLoadMoreFooter(),
        ],
      ),
    );
  }
}

class TableLoadingMoreIndicator extends StatelessWidget {
  const TableLoadingMoreIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Laster flere resultater',
      liveRegion: true,
      child: DecoratedBox(
        key: const ValueKey('results-loading-more-indicator'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.surface.withValues(alpha: 0),
              colors.surface.withValues(alpha: 0.94),
              colors.surface,
            ],
            stops: const [0, 0.28, 1],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3.2,
                  strokeCap: StrokeCap.round,
                  color: colors.primary,
                  backgroundColor: colors.primary.withValues(alpha: 0.16),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Laster flere resultater',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PendingLoadMoreFooter extends StatelessWidget {
  const PendingLoadMoreFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 132,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 30, 18, 54),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.6),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Laster flere resultater',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultsLoadMoreScrollView extends StatefulWidget {
  const ResultsLoadMoreScrollView({
    super.key,
    required this.child,
    required this.itemCount,
    required this.isLoadingMore,
    this.onLoadMore,
  });

  final Widget child;
  final int itemCount;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;

  @override
  State<ResultsLoadMoreScrollView> createState() =>
      _ResultsLoadMoreScrollViewState();
}

class _ResultsLoadMoreScrollViewState extends State<ResultsLoadMoreScrollView> {
  static const _loadMoreExtent = 220.0;

  final _controller = ScrollController();
  bool _loadMoreQueued = false;
  bool _loadRequestPending = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_maybeLoadMore);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
  }

  @override
  void didUpdateWidget(covariant ResultsLoadMoreScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final receivedMoreItems = widget.itemCount > oldWidget.itemCount;
    final loadFinished = oldWidget.isLoadingMore && !widget.isLoadingMore;
    if (receivedMoreItems || loadFinished) {
      _loadRequestPending = false;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_maybeLoadMore)
      ..dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!mounted || widget.onLoadMore == null || !_controller.hasClients) {
      return;
    }
    final position = _controller.position;
    final nearBottom =
        position.maxScrollExtent <= 0 || position.extentAfter < _loadMoreExtent;
    if (!nearBottom ||
        _loadMoreQueued ||
        _loadRequestPending ||
        widget.isLoadingMore) {
      return;
    }

    _loadMoreQueued = true;
    setState(() => _loadRequestPending = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMoreQueued = false;
      if (!mounted) return;
      widget.onLoadMore?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _controller,
      primary: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.child,
          if (_loadRequestPending && !widget.isLoadingMore)
            const PendingLoadMoreFooter(),
        ],
      ),
    );
  }
}

class ResultAffiliationHeader extends StatelessWidget {
  const ResultAffiliationHeader({
    super.key,
    required this.view,
    required this.clubLabel,
    required this.teamLabel,
    required this.onToggle,
  });

  final ResultAffiliationView view;
  final String clubLabel;
  final String teamLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final label = view == ResultAffiliationView.club ? clubLabel : teamLabel;
    final tooltip = view == ResultAffiliationView.club
        ? 'Vis team'
        : 'Vis klubb';
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              const SizedBox(width: 4),
              const Icon(Icons.swap_horiz, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({
    required this.row,
    required this.width,
    this.compact = false,
    this.showBib = true,
  });

  final ResultTableRow row;
  final double width;
  final bool compact;
  final bool showBib;

  @override
  Widget build(BuildContext context) {
    final result = row.result;
    return SizedBox(
      width: width,
      child: Row(
        children: [
          if (showBib) ...[
            SizedBox(
              width: compact ? 38 : 52,
              child: _MonoText(result.bib.isEmpty ? '-' : result.bib),
            ),
            SizedBox(width: compact ? 4 : 8),
          ],
          Container(
            width: compact ? 5 : 8,
            height: compact ? 26 : 32,
            decoration: BoxDecoration(
              color: row.color ?? Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          SizedBox(width: compact ? 6 : 10),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    result.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (result.advanced) ...[
                  const SizedBox(width: 8),
                  const AdvancementBadge(),
                ],
                if (row.highlight == ResultRowHighlight.favorite) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.star,
                    size: 18,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdvancementBadge extends StatelessWidget {
  const AdvancementBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Kvalifisert videre',
      child: Semantics(
        label: 'Kvalifisert videre',
        child: Container(
          key: const Key('advancement-badge'),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: colors.tertiaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Q',
            style: TextStyle(
              color: colors.onTertiaryContainer,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class ResultTableRow {
  const ResultTableRow({
    required this.result,
    required this.classId,
    required this.className,
    required this.color,
    required this.originalPlacementLabel,
    this.sourceClassId,
    this.stageId,
    this.highlight = ResultRowHighlight.none,
    this.isCurrentAthlete = false,
  });

  final RaceResult result;
  final String classId;
  final String className;
  final String? sourceClassId;
  final String? stageId;
  final Color? color;
  final String originalPlacementLabel;
  final ResultRowHighlight highlight;
  final bool isCurrentAthlete;
}

enum ResultRowHighlight { none, self, affiliationMate, favorite }

ResultRowHighlight resultHighlightFor(
  RaceResult result, {
  required String? linkedAthleteId,
  required String? linkedClubName,
  required String? linkedTeamName,
  Set<String> favoriteAthleteIds = const <String>{},
}) {
  final athleteId = result.athleteId?.trim();
  if (athleteId != null &&
      athleteId.isNotEmpty &&
      favoriteAthleteIds.contains(athleteId)) {
    return ResultRowHighlight.favorite;
  }
  final currentAthleteId = linkedAthleteId?.trim();
  if (athleteId != null &&
      athleteId.isNotEmpty &&
      currentAthleteId != null &&
      athleteId == currentAthleteId) {
    return ResultRowHighlight.self;
  }

  final resultClub = _normalizedAffiliation(result.club);
  final currentClub = _normalizedAffiliation(linkedClubName);
  final resultTeam = _normalizedAffiliation(result.team);
  final currentTeam = _normalizedAffiliation(linkedTeamName);
  if ((resultClub != null && resultClub == currentClub) ||
      (resultTeam != null && resultTeam == currentTeam)) {
    return ResultRowHighlight.affiliationMate;
  }
  return ResultRowHighlight.none;
}

String? _normalizedAffiliation(String? value) {
  final normalized = value
      ?.trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .toLowerCase();
  return normalized == null || normalized.isEmpty ? null : normalized;
}

class _MonoText extends StatelessWidget {
  const _MonoText(this.text, {this.alignEnd = false});

  final String text;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: const TextStyle(
        fontFeatures: [FontFeature.tabularFigures()],
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
