import '../../l10n/app_strings.dart';

String greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 12) return AppStrings.goodMorning;
  if (h < 17) return AppStrings.goodAfternoon;
  return AppStrings.goodEvening;
}

String relativeTime(DateTime time, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final diff = n.difference(time);
  if (diff.inSeconds < 5) return AppStrings.justNow;
  if (diff.inSeconds < 60) return '${diff.inSeconds}s';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  return '${diff.inDays}d';
}

String formatClock(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  final s = t.second.toString().padLeft(2, '0');
  return '$h:$m:$s';
}

String metricLabel(String key) {
  return switch (key) {
    'metricTemp' => AppStrings.metricTemp,
    'metricHumidity' => AppStrings.metricHumidity,
    'metricSoil' => AppStrings.metricSoil,
    'metricRain' => AppStrings.metricRain,
    'metricPump' => AppStrings.metricPump,
    'metricPh' => AppStrings.metricPh,
    'statusNormal' => AppStrings.statusNormal,
    'statusLow' => AppStrings.statusLow,
    'statusHigh' => AppStrings.statusHigh,
    'statusCritical' => AppStrings.statusCritical,
    _ => key,
  };
}
