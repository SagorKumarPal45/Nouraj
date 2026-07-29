import 'package:equatable/equatable.dart';

class HistoryPoint extends Equatable {
  const HistoryPoint({required this.time, required this.value});

  final DateTime time;
  final double value;

  @override
  List<Object?> get props => [time, value];
}

class HistoryStats {
  const HistoryStats({
    required this.min,
    required this.max,
    required this.avg,
  });

  final double min;
  final double max;
  final double avg;

  static HistoryStats from(List<HistoryPoint> points) {
    if (points.isEmpty) {
      return const HistoryStats(min: 0, max: 0, avg: 0);
    }
    final values = points.map((e) => e.value);
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final avg = values.reduce((a, b) => a + b) / values.length;
    return HistoryStats(min: min, max: max, avg: avg);
  }
}

enum HistoryRange { h24, d7, d30 }
