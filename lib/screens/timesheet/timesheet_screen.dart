import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/pay_calculator.dart';
import '../../models/shift_entry.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shift_provider.dart';
import '../../widgets/wh_design.dart';
import '../shift/edit_shift_screen.dart';

class TimesheetScreen extends StatefulWidget {
  const TimesheetScreen({super.key});

  @override
  State<TimesheetScreen> createState() => _TimesheetScreenState();
}

class _TimesheetScreenState extends State<TimesheetScreen> {
  DateTime _weekDate = DateTime.now();

  void _prevWeek() => setState(() => _weekDate = _weekDate.subtract(const Duration(days: 7)));
  void _nextWeek() => setState(() => _weekDate = _weekDate.add(const Duration(days: 7)));

  @override
  Widget build(BuildContext context) {
    final pay = context.watch<SettingsProvider>().settings;
    final shifts = context.watch<ShiftProvider>();
    final weekStart = PayCalculator.startOfWeek(_weekDate);
    final weekEnd = PayCalculator.endOfWeek(_weekDate);
    final weekShifts = shifts.shiftsForWeek(_weekDate);
    final agg = PayCalculator.aggregate(weekShifts, pay);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Text(
              AppStrings.t(context, 'timesheet'),
              style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w300),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: _prevWeek, icon: const Icon(Icons.chevron_left, color: AppColors.textSecondary)),
                Text(
                  '${weekStart.day} — ${weekEnd.day} ${DateFormat('MMMM').format(weekEnd)}',
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
                ),
                IconButton(onPressed: _nextWeek, icon: const Icon(Icons.chevron_right, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              '${PayCalculator.formatDurationShort(agg.total)} • ${PayCalculator.formatCurrency(agg.totalPay, pay.currencyCode)}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: 7,
              itemBuilder: (context, i) {
                final day = weekStart.add(Duration(days: i));
                final shift = _findShift(weekShifts, day);
                return _DayRow(day: day, shift: shift, pay: pay, onTap: () => _openShift(context, day, shift));
              },
            ),
          ),
        ],
      ),
    );
  }

  ShiftEntry? _findShift(List<ShiftEntry> shifts, DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    for (final s in shifts) {
      final sd = DateTime(s.date.year, s.date.month, s.date.day);
      if (sd == d) return s;
    }
    return null;
  }

  Future<void> _openShift(BuildContext context, DateTime day, ShiftEntry? shift) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditShiftScreen(date: day, shift: shift)),
    );
  }
}

class _DayRow extends StatelessWidget {
  final DateTime day;
  final ShiftEntry? shift;
  final dynamic pay;
  final VoidCallback onTap;

  const _DayRow({required this.day, required this.shift, required this.pay, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRest = shift == null;
    final breakdown = shift != null ? PayCalculator.calculateShift(shift!, pay) : null;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5))),
        child: Row(
          children: [
            SizedBox(
              width: 48,
              child: Column(
                children: [
                  Text(DateFormat('EEE').format(day).toUpperCase(), style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  Text('${day.day.toString().padLeft(2, '0')}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 22)),
                ],
              ),
            ),
            Expanded(
              child: isRest
                  ? Text(AppStrings.t(context, 'restDay'), style: const TextStyle(color: AppColors.textMuted))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${PayCalculator.formatTime(shift!.start)} — ${PayCalculator.formatTime(shift!.end)}',
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                        if (shift!.breakMinutes > 0)
                          Text(
                            AppStrings.t(context, 'breakLabel', {'time': _breakStr(shift!.breakMinutes)}),
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                          ),
                      ],
                    ),
            ),
            if (breakdown != null && breakdown.overtime.inMinutes > 0)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: WhOtBadge('OT ${PayCalculator.formatDuration(breakdown.overtime, compact: true)}'),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isRest ? '0h 00m' : PayCalculator.formatDurationShort(breakdown!.total),
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                if (breakdown != null)
                  Text(
                    PayCalculator.formatCurrency(breakdown.totalPay, pay.currencyCode),
                    style: const TextStyle(color: AppColors.gold, fontSize: 13),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _breakStr(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0) return '$h:${m.toString().padLeft(2, '0')}';
    return '0:${m.toString().padLeft(2, '0')}';
  }
}
