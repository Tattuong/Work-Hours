import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/pay_settings.dart';
import '../../models/shift_entry.dart';
import 'pay_calculator.dart';

class ExportService {
  ExportService._();

  static Future<void> exportCsv({
    required List<ShiftEntry> shifts,
    required PaySettings settings,
    required Map<String, String> tagNames,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln('Date,Start,End,Break (min),Regular Hours,Overtime Hours,Pay,Tag,Note');
    for (final shift in shifts) {
      final b = PayCalculator.calculateShift(shift, settings);
      final tag = shift.tagId != null ? tagNames[shift.tagId!] ?? '' : '';
      buffer.writeln([
        '${shift.date.year}-${shift.date.month.toString().padLeft(2, '0')}-${shift.date.day.toString().padLeft(2, '0')}',
        PayCalculator.formatTime(shift.start),
        PayCalculator.formatTime(shift.end),
        shift.breakMinutes,
        PayCalculator.formatDuration(b.regular),
        PayCalculator.formatDuration(b.overtime),
        b.totalPay.toStringAsFixed(2),
        tag,
        shift.note ?? '',
      ].map((e) => _csvEscape(e.toString())).join(','));
    }
    await _shareText(buffer.toString(), 'work_hours_timesheet.csv', 'text/csv');
  }

  static Future<void> exportPdfText({
    required List<ShiftEntry> shifts,
    required PaySettings settings,
    required Map<String, String> tagNames,
    required String title,
  }) async {
    final agg = PayCalculator.aggregate(shifts, settings);
    final buffer = StringBuffer();
    buffer.writeln('WORK HOURS — $title');
    buffer.writeln('=' * 40);
    buffer.writeln('Total: ${PayCalculator.formatDurationShort(agg.total)}');
    buffer.writeln('Regular: ${PayCalculator.formatDurationShort(agg.regular)}');
    buffer.writeln('Overtime: ${PayCalculator.formatDurationShort(agg.overtime)}');
    buffer.writeln('Estimated Pay: ${PayCalculator.formatCurrency(agg.totalPay, settings.currencyCode)}');
    buffer.writeln('');
    buffer.writeln('SHIFTS');
    buffer.writeln('-' * 40);
    for (final shift in shifts) {
      final b = PayCalculator.calculateShift(shift, settings);
      final tag = shift.tagId != null ? tagNames[shift.tagId!] ?? '' : '';
      buffer.writeln('${shift.date.day}/${shift.date.month}/${shift.date.year}  '
          '${PayCalculator.formatTime(shift.start)} — ${PayCalculator.formatTime(shift.end)}  '
          '${PayCalculator.formatCurrency(b.totalPay, settings.currencyCode)}  $tag');
    }
    await _shareText(buffer.toString(), 'work_hours_report.txt', 'text/plain');
  }

  static Future<void> backupData(String jsonContent) async {
    await _shareText(jsonContent, 'work_hours_backup.json', 'application/json');
  }

  static String _csvEscape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static Future<void> _shareText(String content, String filename, String mimeType) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(content);
    await Share.shareXFiles([XFile(file.path, mimeType: mimeType)], subject: 'Work Hours Export');
  }
}
