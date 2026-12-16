import '../../../core/formatting/time_formatters.dart';
import '../domain/race_result.dart';

/// One measurement used by a sortable column or a graph axis.
class ResultMeasure {
  const ResultMeasure(
    this.key,
    this.label,
    this._read, {
    this.isTime = true,
    this.allowZero = false,
  });

  final String key;
  final String label;
  final int? Function(RaceResult) _read;
  final bool isTime;
  final bool allowZero;

  String format(int value) => isTime ? formatDurationMs(value) : '$value';

  int? read(RaceResult result) {
    final value = _read(result);
    if (value == null || value < 0 || (!allowZero && value == 0)) return null;
    return value;
  }

  int? graphValue(RaceResult result) => result.isFinished ? read(result) : null;
}

/// Keep the table and the distribution selector in the same metric order.
/// Resolve an unavailable sort key before moving columns for mobile.
({List<ResultMeasure> measures, ResultMeasure? selected}) biathlonMeasures(
  Iterable<RaceResult> results,
  String sortKey,
) {
  final ranges = <int>{
    for (final result in results)
      for (final pass in result.biathlon?.passes ?? const <ShootingPass>[])
        if (pass.rangeMs != null) pass.index,
  }.toList()..sort();
  final measures = [
    ResultMeasure('ski', 'Skitid', (r) => r.biathlon?.skiTimeMs),
    ResultMeasure('shooting', 'Skytetid', (r) => r.biathlon?.shootingTimeMs),
    ResultMeasure(
      'penalty',
      'Straff',
      (r) => r.biathlon?.penaltyTimeMs,
      allowZero: true,
    ),
    ResultMeasure(
      'misses',
      'Bom',
      (r) => r.biathlon?.missesTotal,
      isTime: false,
      allowZero: true,
    ),
    for (final index in ranges)
      ResultMeasure(
        'range:$index',
        'S$index',
        (r) => r.biathlon?.passAt(index)?.rangeMs,
      ),
  ];
  final available = measures
      .where((metric) => results.any((r) => metric.read(r) != null))
      .toList();
  final selected =
      available.where((metric) => metric.key == sortKey).firstOrNull ??
      available.firstOrNull;
  return (measures: available, selected: selected);
}
