import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/pay_calculator.dart';
import '../../models/pay_settings.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shift_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/wh_design.dart';

class TimerScreen extends StatefulWidget {
  final bool isActive;

  const TimerScreen({super.key, this.isActive = true});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && context.read<ShiftProvider>().isClockedIn) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final shifts = context.watch<ShiftProvider>();
    final shop = context.watch<ShopProvider>();
    final pay = settings.settings;
    final tag = settings.activeTag;
    final now = DateTime.now();
    final elapsed = shifts.elapsed;
    final progress = pay.overtimeThresholdHours > 0
        ? (elapsed.inMinutes / (pay.overtimeThresholdHours * 60)).clamp(0.0, 1.0)
        : 0.0;

    final weekShifts = shifts.shiftsForWeek(now);
    final weekAgg = PayCalculator.aggregate(weekShifts, pay);
    final (periodStart, periodEnd) = PayCalculator.payPeriodRange(pay, now);
    final periodShifts = shifts.shiftsForRange(periodStart, periodEnd);
    final periodAgg = PayCalculator.aggregate(periodShifts, pay);

    final todayShift = shifts.shiftForDate(now);

    double earnedToday = 0;
    if (shifts.isClockedIn) {
      earnedToday = _livePay(elapsed, pay);
    } else if (todayShift != null) {
      earnedToday = PayCalculator.calculateShift(todayShift, pay).totalPay;
    }

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  if (_reminderText(context, settings, shifts, shop, pay, now) case final reminder?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.gold.withValues(alpha: 0.12),
                          border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.notifications_active_outlined, color: AppColors.gold, size: 18),
                            const SizedBox(width: 10),
                            Expanded(child: Text(reminder, style: const TextStyle(color: AppColors.gold, fontSize: 13))),
                          ],
                        ),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, d MMMM').format(now).toUpperCase(),
                        style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13, letterSpacing: 0.5),
                      ),
                      if (tag != null)
                        Row(
                          children: [
                            Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(tag.name.toUpperCase(), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  WhProgressRing(
                    progress: progress,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatElapsed(elapsed),
                          style: GoogleFonts.playfairDisplay(
                            color: AppColors.textPrimary,
                            fontSize: 42,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 2,
                          ),
                        ),
                        if (shifts.isClockedIn)
                          Text(
                            AppStrings.t(context, 'startedAt', {'time': PayCalculator.formatTime(shifts.activeSession!.start)}),
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(AppStrings.t(context, 'earnedToday'), style: const TextStyle(color: AppColors.gold, fontSize: 11, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(
                    PayCalculator.formatCurrency(earnedToday, pay.currencyCode),
                    style: GoogleFonts.playfairDisplay(color: AppColors.gold, fontSize: 36, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: WhGoldButton(
                          label: shifts.isClockedIn ? AppStrings.t(context, 'clockOut') : AppStrings.t(context, 'clockIn'),
                          onPressed: () => _toggleClock(context, pay),
                        ),
                      ),
                      if (shifts.isClockedIn) ...[
                        const SizedBox(width: 12),
                        _PauseButton(
                          isPaused: shifts.activeSession?.isPaused ?? false,
                          onTap: () => context.read<ShiftProvider>().togglePause(),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),
                  WhCard(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppStrings.t(context, 'thisWeek'), style: const TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.5)),
                              const SizedBox(height: 4),
                              Text(PayCalculator.formatDurationShort(weekAgg.total), style: const TextStyle(color: AppColors.textPrimary, fontSize: 20)),
                            ],
                          ),
                        ),
                        Container(width: 1, height: 40, color: AppColors.border),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(AppStrings.t(context, 'payPeriodLabel'), style: const TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.5)),
                                const SizedBox(height: 4),
                                Text(
                                  PayCalculator.formatCurrency(periodAgg.totalPay, pay.currencyCode),
                                  style: const TextStyle(color: AppColors.gold, fontSize: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _reminderText(BuildContext context, SettingsProvider settings, ShiftProvider shifts, ShopProvider shop, PaySettings pay, DateTime now) {
    if (!shop.hasReminders) return null;

    if (settings.clockInReminderEnabled && !shifts.isClockedIn) {
      final reminder = DateTime(now.year, now.month, now.day, settings.clockInReminderTime.hour, settings.clockInReminderTime.minute);
      if (!now.isBefore(reminder) && shifts.shiftForDate(now) == null) {
        return AppStrings.t(context, 'clockInReminder');
      }
    }

    if (settings.forgotClockOutReminderEnabled && shifts.isClockedIn && pay.overtimeEnabled) {
      final thresholdMinutes = (pay.overtimeThresholdHours * 60).round();
      if (shifts.elapsed.inMinutes >= thresholdMinutes) {
        return AppStrings.t(context, 'forgotClockOut');
      }
    }

    return null;
  }

  double _livePay(Duration elapsed, PaySettings pay) {
    final hours = elapsed.inMinutes / 60.0;
    if (!pay.overtimeEnabled) return hours * pay.hourlyRate;
    if (hours <= pay.overtimeThresholdHours) return hours * pay.hourlyRate;
    final regular = pay.overtimeThresholdHours * pay.hourlyRate;
    final ot = (hours - pay.overtimeThresholdHours) * pay.hourlyRate * pay.overtimeMultiplier;
    return regular + ot;
  }

  String _formatElapsed(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _toggleClock(BuildContext context, PaySettings pay) async {
    final shiftProv = context.read<ShiftProvider>();
    final settings = context.read<SettingsProvider>();
    final shop = context.read<ShopProvider>();

    if (shiftProv.isClockedIn) {
      final shift = await shiftProv.clockOut(breakMinutes: pay.defaultBreakMinutes);
      if (shift != null) {
        await shop.rewardForShiftComplete();
      }
    } else {
      await shiftProv.clockIn(tagId: settings.activeTagId);
    }
    if (mounted) setState(() {});
  }
}

class _PauseButton extends StatelessWidget {
  final bool isPaused;
  final VoidCallback onTap;

  const _PauseButton({required this.isPaused, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.gold),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 56,
          height: 52,
          child: Icon(isPaused ? Icons.play_arrow : Icons.pause, color: AppColors.gold),
        ),
      ),
    );
  }
}
