import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/sensor_thresholds.dart';
import '../../../core/providers/core_providers.dart';
import '../../../models/history_point.dart';

class HistoryQuery {
  const HistoryQuery({
    this.metric = SensorMetric.temperature,
    this.range = HistoryRange.h24,
    this.jumpTo,
  });

  final SensorMetric metric;
  final HistoryRange range;
  final DateTime? jumpTo;

  HistoryQuery copyWith({
    SensorMetric? metric,
    HistoryRange? range,
    DateTime? jumpTo,
    bool clearJump = false,
  }) {
    return HistoryQuery(
      metric: metric ?? this.metric,
      range: range ?? this.range,
      jumpTo: clearJump ? null : (jumpTo ?? this.jumpTo),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HistoryQuery &&
      other.metric == metric &&
      other.range == range &&
      other.jumpTo == jumpTo;

  @override
  int get hashCode => Object.hash(metric, range, jumpTo);
}

final historyQueryProvider =
    StateProvider<HistoryQuery>((ref) => const HistoryQuery());

final historyPointsProvider =
    FutureProvider.autoDispose<List<HistoryPoint>>((ref) async {
  final q = ref.watch(historyQueryProvider);
  final repo = ref.watch(historyRepositoryProvider);
  return repo.fetchHistory(
    metric: q.metric,
    range: q.range,
    jumpTo: q.jumpTo,
  );
});
