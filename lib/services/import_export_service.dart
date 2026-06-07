import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';

import '../models/app_models.dart';
import '../state/trip_controller.dart';

class TripImportExportService {
  const TripImportExportService._();

  static const _headers = [
    'date',
    'city',
    'project',
    'allowance_rate',
    'allowance_amount',
    'reason',
    'transport',
    'has_accommodation',
    'has_overtime',
    'overtime_hours',
    'status',
    'note',
  ];

  static String toCsv(List<TripRecord> records) {
    final rows = [
      _headers,
      ...records.map((record) => [
            dateKey(record.date),
            record.city,
            record.project,
            record.allowanceRate,
            record.allowanceAmount,
            record.reason,
            record.transport,
            record.hasAccommodation ? '1' : '0',
            record.hasOvertime ? '1' : '0',
            record.overtimeHours,
            record.status.storageKey,
            record.note,
          ]),
    ];
    return const ListToCsvConverter().convert(rows);
  }

  static List<TripRecord> fromCsv(String text) {
    final rows =
        const CsvToListConverter(shouldParseNumbers: false).convert(text);
    if (rows.length <= 1) {
      return const [];
    }

    return rows.skip(1).where((row) => row.isNotEmpty).map((row) {
      String value(int index) =>
          index < row.length ? row[index].toString() : '';
      final rate = double.tryParse(value(3)) ?? 0;
      final amount = double.tryParse(value(4)) ?? rate;
      final overtimeHours = double.tryParse(value(9)) ?? 0;
      return TripRecord(
        date: DateTime.parse(value(0)),
        city: value(1),
        project: value(2),
        allowanceRate: rate,
        allowanceAmount: amount,
        reason: value(5),
        transport: value(6),
        hasAccommodation: value(7) == '1' || value(7).toLowerCase() == 'true',
        hasOvertime: value(8) == '1' || value(8).toLowerCase() == 'true',
        overtimeHours: overtimeHours,
        status: tripStatusFromStorage(value(10)),
        note: value(11),
      );
    }).toList();
  }

  static String toBackupJson(TripCalendarState state) =>
      prettyJson(state.toJson());

  static TripCalendarState fromBackupJson(String text) {
    final decoded = jsonDecode(text) as Map<String, dynamic>;
    return TripCalendarState.fromJson(decoded);
  }

  static Uint8List toExcelBytes(List<TripRecord> records) {
    final workbook = Excel.createExcel();
    const sheetName = '出差记录';
    final sheet = workbook[sheetName];
    workbook.setDefaultSheet(sheetName);
    sheet.appendRow(
        _headers.map<CellValue?>((header) => TextCellValue(header)).toList());
    for (final record in records) {
      sheet.appendRow([
        TextCellValue(dateKey(record.date)),
        TextCellValue(record.city),
        TextCellValue(record.project),
        TextCellValue(record.allowanceRate.toStringAsFixed(0)),
        TextCellValue(record.allowanceAmount.toStringAsFixed(0)),
        TextCellValue(record.reason),
        TextCellValue(record.transport),
        TextCellValue(record.hasAccommodation ? '1' : '0'),
        TextCellValue(record.hasOvertime ? '1' : '0'),
        TextCellValue(record.overtimeHours.toString()),
        TextCellValue(record.status.storageKey),
        TextCellValue(record.note),
      ]);
    }
    return Uint8List.fromList(workbook.save() ?? const []);
  }

  static List<TripRecord> fromExcelBytes(Uint8List bytes) {
    final workbook = Excel.decodeBytes(bytes);
    final sheets =
        workbook.tables.values.where((sheet) => sheet.rows.isNotEmpty);
    if (sheets.isEmpty) {
      return const [];
    }
    final sheet = sheets.first;
    final rows = <List<String>>[];
    for (final row in sheet.rows.skip(1)) {
      rows.add([
        for (final cell in row) cell?.value?.toString() ?? '',
      ]);
    }
    final csvText = const ListToCsvConverter().convert([_headers, ...rows]);
    return fromCsv(csvText);
  }
}
