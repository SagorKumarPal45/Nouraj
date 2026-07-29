import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_strings.dart';
import '../../../services/sensor_export_service.dart';
import '../../../theme/app_theme.dart';

/// Pick day/month/year (or range) → download CSV / XLSX from Nouraj API.
Future<void> showDownloadDataSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _DownloadDataSheet(),
  );
}

class _DownloadDataSheet extends StatefulWidget {
  const _DownloadDataSheet();

  @override
  State<_DownloadDataSheet> createState() => _DownloadDataSheetState();
}

class _DownloadDataSheetState extends State<_DownloadDataSheet> {
  final _export = SensorExportService();

  var _useRange = false;
  late DateTime _start;
  late DateTime _end;
  var _format = SensorExportFormat.csv;
  var _busy = false;
  String? _error;
  String? _status;

  @override
  void initState() {
    super.initState();
    // Server currently holds readings mainly around late July 2026.
    _start = DateTime(2026, 7, 25);
    _end = DateTime(2026, 7, 26);
  }

  Future<void> _pickDate({required bool isEnd}) async {
    final initial = isEnd ? _end : _start;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: isEnd ? AppStrings.endDate : AppStrings.startDate,
    );
    if (picked == null) return;
    setState(() {
      if (isEnd) {
        _end = picked;
      } else {
        _start = picked;
        if (!_useRange) _end = picked;
      }
      _error = null;
    });
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _status = AppStrings.fetchingSensorData;
    });

    try {
      final result = _useRange
          ? await _export.fetchForRange(_start, _end)
          : await _export.fetchForSingleDate(_start);

      if (result.records.isEmpty) {
        setState(() {
          _busy = false;
          _status = null;
          _error = AppStrings.noDataForDates;
        });
        return;
      }

      setState(() => _status = AppStrings.buildingFile);

      final name = _export.fileNameFor(
        start: _start,
        end: _useRange ? _end : null,
        format: _format,
      );
      final file = await _export.writeFile(
        records: result.records,
        format: _format,
        nameHint: name.replaceAll(RegExp(r'\.(csv|xlsx)$'), ''),
      );

      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = '${result.count} ${AppStrings.recordsReady}';
      });

      await _export.shareFile(file, subject: name);

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.exportSuccess}: ${result.count} rows → $name',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = null;
        _error = AppStrings.downloadFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final fmt = DateFormat('dd MMM yyyy');

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.lg,
        AppSpacing.xxl,
        AppSpacing.xxl + bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            AppStrings.downloadDataTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.downloadDataSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text(AppStrings.singleDate)),
              ButtonSegment(value: true, label: Text(AppStrings.dateRange)),
            ],
            selected: {_useRange},
            onSelectionChanged: _busy
                ? null
                : (s) => setState(() {
                      _useRange = s.first;
                      _error = null;
                    }),
          ),
          const SizedBox(height: AppSpacing.xl),
          _DateTile(
            label: _useRange ? AppStrings.startDate : AppStrings.pickDate,
            value: fmt.format(_start),
            onTap: _busy ? null : () => _pickDate(isEnd: false),
          ),
          if (_useRange) ...[
            const SizedBox(height: AppSpacing.md),
            _DateTile(
              label: AppStrings.endDate,
              value: fmt.format(_end),
              onTap: _busy ? null : () => _pickDate(isEnd: true),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(
            AppStrings.fileFormat,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<SensorExportFormat>(
            segments: const [
              ButtonSegment(
                value: SensorExportFormat.csv,
                label: Text('CSV'),
                icon: Icon(Icons.table_rows_outlined, size: 18),
              ),
              ButtonSegment(
                value: SensorExportFormat.xlsx,
                label: Text('XLSX'),
                icon: Icon(Icons.grid_on_outlined, size: 18),
              ),
            ],
            selected: {_format},
            onSelectionChanged: _busy
                ? null
                : (s) => setState(() => _format = s.first),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_status != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(_status!, style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: AppSpacing.xxl),
          FilledButton.icon(
            onPressed: _busy ? null : _download,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
            label: Text(
              _busy ? AppStrings.downloading : AppStrings.downloadAndShare,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.labelSmall),
                    Text(value, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
              const Icon(Icons.calendar_month_outlined),
            ],
          ),
        ),
      ),
    );
  }
}
