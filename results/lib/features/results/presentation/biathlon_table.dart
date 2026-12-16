import 'package:flutter/material.dart';

import '../../settings/domain/user_settings.dart';
import '../domain/race_result.dart';
import 'result_measure.dart';
import 'results_table.dart';

class BiathlonTable extends StatelessWidget {
  const BiathlonTable({
    super.key,
    required this.rows,
    required this.sortKey,
    required this.onSortKeyChanged,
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
  final String sortKey;
  final ValueChanged<String> onSortKeyChanged;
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

  static bool hasBiathlonData(List<ResultTableRow> rows) =>
      rows.any((row) => row.result.biathlon?.hasData ?? false);

  @override
  Widget build(BuildContext context) {
    final (:measures, :selected) = biathlonMeasures(
      rows.map((row) => row.result),
      sortKey,
    );
    if (MediaQuery.sizeOf(context).width < 850) {
      // Keep the shooting time next to the athlete on narrow displays.
      final shooting = measures.indexWhere(
        (measure) => measure.key == 'shooting',
      );
      if (shooting > 0) measures.insert(0, measures.removeAt(shooting));
    }
    final singleClass = rows.every((row) => row.classId == rows.first.classId);
    return ResultDataTable(
      rows: rows,
      columns: [
        for (final measure in measures)
          ResultTableColumn(
            key: measure.key,
            label: measure.label.toUpperCase(),
            onSort: () => onSortKeyChanged(measure.key),
            text: (result) {
              final value = measure.read(result);
              return value == null ? '-' : measure.format(value);
            },
          ),
      ],
      sortKey: selected?.key ?? sortKey,
      sortValue: (result) => selected?.read(result),
      // A stored ski rank only describes the athlete's own class.
      storedRank: singleClass && selected?.key == 'ski'
          ? (result) => result.biathlon?.skiRank
          : null,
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
