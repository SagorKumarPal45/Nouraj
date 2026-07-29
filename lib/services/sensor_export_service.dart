import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'nouraj_sensor_api.dart';

enum SensorExportFormat { csv, xlsx }

/// Builds CSV / XLSX from Nouraj sensor rows and opens the system share sheet.
class SensorExportService {
  SensorExportService({NourajSensorApi? api}) : _api = api ?? NourajSensorApi();

  final NourajSensorApi _api;

  static const csvHeader = [
    'id',
    'created_at',
    'project',
    'device_id',
    'temp',
    'hum',
    'rain',
    'soil_moisture',
    'pump_stat',
    'ph',
  ];

  Future<NourajSearchResult> fetchForSingleDate(DateTime date) {
    return _api.searchByDate(day: date.day, month: date.month, year: date.year);
  }

  Future<NourajSearchResult> fetchForRange(DateTime start, DateTime end) {
    final a = DateTime(start.year, start.month, start.day);
    final b = DateTime(end.year, end.month, end.day);
    if (b.isBefore(a)) {
      return _api.searchByDateRange(start: b, end: a);
    }
    return _api.searchByDateRange(start: a, end: b);
  }

  Future<File> writeFile({
    required List<NourajSensorRecord> records,
    required SensorExportFormat format,
    required String nameHint,
  }) async {
    final dir = await getTemporaryDirectory();
    final safe = nameHint.replaceAll(RegExp(r'[^\w\-.]'), '_');
    final file = File(
      p.join(dir.path, '$safe.${format == SensorExportFormat.csv ? 'csv' : 'xlsx'}'),
    );

    if (format == SensorExportFormat.csv) {
      await file.writeAsString(_toCsv(records), encoding: utf8);
    } else {
      await file.writeAsBytes(_toXlsx(records));
    }
    return file;
  }

  Future<void> shareFile(File file, {String? subject}) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: subject ?? 'Nouroj sensor export',
    );
  }

  String fileNameFor({
    required DateTime start,
    DateTime? end,
    required SensorExportFormat format,
  }) {
    final f = DateFormat('yyyy-MM-dd');
    final stamp = end == null || _sameDay(start, end)
        ? f.format(start)
        : '${f.format(start)}_to_${f.format(end)}';
    final ext = format == SensorExportFormat.csv ? 'csv' : 'xlsx';
    return 'nouroj_sensors_$stamp.$ext';
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _toCsv(List<NourajSensorRecord> records) {
    final buf = StringBuffer();
    buf.writeln(csvHeader.join(','));
    for (final r in records) {
      buf.writeln(r.toCsvCells().map(_escapeCsv).join(','));
    }
    return buf.toString();
  }

  String _escapeCsv(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }

  /// Minimal Office Open XML (.xlsx) — no third-party excel package needed.
  Uint8List _toXlsx(List<NourajSensorRecord> records) {
    final sheet = StringBuffer();
    sheet.writeln(
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<sheetData>',
    );

    void writeRow(int rowIndex, List<String> cells) {
      sheet.write('<row r="$rowIndex">');
      for (var i = 0; i < cells.length; i++) {
        final ref = '${_col(i)}$rowIndex';
        final v = _xmlEscape(cells[i]);
        sheet.write(
          '<c r="$ref" t="inlineStr"><is><t>$v</t></is></c>',
        );
      }
      sheet.writeln('</row>');
    }

    writeRow(1, csvHeader);
    for (var i = 0; i < records.length; i++) {
      writeRow(i + 2, records[i].toCsvCells());
    }
    sheet.write('</sheetData></worksheet>');

    final archive = Archive()
      ..addFile(
        ArchiveFile(
          '[Content_Types].xml',
          0,
          utf8.encode(_contentTypes),
        ),
      )
      ..addFile(ArchiveFile('_rels/.rels', 0, utf8.encode(_rels)))
      ..addFile(
        ArchiveFile('xl/workbook.xml', 0, utf8.encode(_workbook)),
      )
      ..addFile(
        ArchiveFile(
          'xl/_rels/workbook.xml.rels',
          0,
          utf8.encode(_workbookRels),
        ),
      )
      ..addFile(
        ArchiveFile(
          'xl/worksheets/sheet1.xml',
          0,
          utf8.encode(sheet.toString()),
        ),
      );

    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  String _col(int index) {
    var n = index;
    final chars = StringBuffer();
    do {
      chars.writeCharCode(65 + (n % 26));
      n = n ~/ 26 - 1;
    } while (n >= 0);
    return chars.toString().split('').reversed.join();
  }

  String _xmlEscape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static const _contentTypes = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>
''';

  static const _rels = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>
''';

  static const _workbook = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="Sensors" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>
''';

  static const _workbookRels = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>
''';
}
