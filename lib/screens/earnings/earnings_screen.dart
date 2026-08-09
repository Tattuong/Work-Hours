import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/export_service.dart';
import '../../core/services/pay_calculator.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shift_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/wh_design.dart';
import '../shop/shop_screen.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  @override
  Widget build(BuildContext context) {
    final settingsProv = context.watch<SettingsProvider>();
    final pay = settingsProv.settings;
    final shifts = context.watch<ShiftProvider>();
    final shop = context.watch<ShopProvider>();

    final (periodStart, periodEnd) = PayCalculator.payPeriodRange(pay, DateTime.now());

    final periodShifts = shifts.shiftsForRange(periodStart, periodEnd);
    final agg = PayCalculator.aggregate(periodShifts, pay);
    final totalHours = agg.total.inMinutes / 60.0;
    final regularHours = agg.regular.inMinutes / 60.0;
    final otHours = agg.overtime.inMinutes / 60.0;
    final barRegular = totalHours > 0 ? regularHours / totalHours : 1.0;

    final tagNames = {for (final t in settingsProv.tags) t.id: t.name};

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.t(context, 'earnings'), style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w300)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Text('${periodStart.day} — ${periodEnd.day} ${DateFormat('MMM').format(periodEnd)}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                      const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(AppStrings.t(context, 'estimatedPayTitle'), style: const TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 2)),
            const SizedBox(height: 8),
            Text(
              PayCalculator.formatCurrency(agg.totalPay, pay.currencyCode),
              style: GoogleFonts.playfairDisplay(color: AppColors.gold, fontSize: 48, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.t(context, 'hoursWorked', {
                'hours': PayCalculator.formatDurationShort(agg.total),
                'shifts': '${periodShifts.length}',
              }),
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 6,
                child: Row(
                  children: [
                    Expanded(flex: (barRegular * 100).round().clamp(1, 100), child: Container(color: AppColors.textPrimary)),
                    if (otHours > 0)
                      Expanded(flex: ((1 - barRegular) * 100).round().clamp(1, 100), child: Container(color: AppColors.gold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.t(context, 'regularHours', {'hours': PayCalculator.formatDuration(agg.regular, compact: true)}), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                if (otHours > 0)
                  Text(AppStrings.t(context, 'overtimeHours', {'hours': PayCalculator.formatDuration(agg.overtime, compact: true)}), style: const TextStyle(color: AppColors.gold, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 24),
            WhCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.t(context, 'dailyHours'), style: const TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 2)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 120,
                    child: _DailyChart(shifts: periodShifts, pay: pay, threshold: pay.overtimeThresholdHours),
                  ),
                ],
              ),
            ),
            if (shop.hasOvertimeInsights && otHours > 0) ...[
              const SizedBox(height: 16),
              _OvertimeInsightsCard(agg: agg, pay: pay, shifts: periodShifts),
            ],
            const SizedBox(height: 16),
            WhCard(
              onTap: () => _export(context, shop, periodShifts, pay, tagNames, periodStart, periodEnd),
              child: Row(
                children: [
                  const Icon(Icons.download_outlined, color: AppColors.textPrimary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(AppStrings.t(context, 'exportTimesheet'), style: const TextStyle(color: AppColors.textPrimary))),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, ShopProvider shop, shifts, pay, tagNames, DateTime periodStart, DateTime periodEnd) async {
    if (!shop.hasExportCsv && !shop.hasExportPdf) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.features)),
      );
      return;
    }
    if (shop.hasExportCsv) {
      await ExportService.exportCsv(shifts: shifts, settings: pay, tagNames: tagNames);
    } else if (shop.hasExportPdf) {
      await ExportService.exportPdfText(
        shifts: shifts,
        settings: pay,
        tagNames: tagNames,
        title: '${periodStart.day} — ${periodEnd.day} ${DateFormat('MMM').format(periodEnd)}',
      );
    }
  }
}

class _OvertimeInsightsCard extends StatelessWidget {
  final dynamic agg;
  final dynamic pay;
  final List shifts;

  const _OvertimeInsightsCard({required this.agg, required this.pay, required this.shifts});

  @override
  Widget build(BuildContext context) {
    final otShifts = shifts.where((s) => PayCalculator.calculateShift(s, pay).overtime.inMinutes > 0).toList();
    final otCount = otShifts.length;
    final avgOt = otCount > 0
        ? Duration(minutes: (agg.overtime.inMinutes / otCount).round())
        : Duration.zero;
    final otRate = agg.overtime.inMinutes > 0
        ? agg.overtimePay / (agg.overtime.inMinutes / 60.0)
        : 0.0;

    return WhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.t(context, 'overtimeInsights'), style: const TextStyle(color: AppColors.gold, fontSize: 11, letterSpacing: 2)),
          const SizedBox(height: 16),
          _InsightRow(
            label: AppStrings.t(context, 'otPayBreakdown'),
            value: '${PayCalculator.formatCurrency(agg.regularPay, pay.currencyCode)} / ${PayCalculator.formatCurrency(agg.overtimePay, pay.currencyCode)}',
          ),
          const SizedBox(height: 8),
          _InsightRow(
            label: AppStrings.t(context, 'otShiftsCount', {'count': '$otCount'}),
            value: PayCalculator.formatDurationShort(agg.overtime),
          ),
          const SizedBox(height: 8),
          _InsightRow(
            label: AppStrings.t(context, 'avgOtPerShift'),
            value: PayCalculator.formatDurationShort(avgOt),
          ),
          const SizedBox(height: 8),
          _InsightRow(
            label: AppStrings.t(context, 'otEffectiveRate'),
            value: PayCalculator.formatCurrency(otRate, pay.currencyCode) + '/hr',
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final String label;
  final String value;

  const _InsightRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
      ],
    );
  }
}

class _DailyChart extends StatelessWidget {
  final List shifts;
  final dynamic pay;
  final double threshold;

  const _DailyChart({required this.shifts, required this.pay, required this.threshold});

  @override
  Widget build(BuildContext context) {
    if (shifts.isEmpty) {
      return const Center(child: Text('—', style: TextStyle(color: AppColors.textMuted)));
    }

    final maxDay = shifts.map((s) => s.date.day).reduce((a, b) => a > b ? a : b);
    final days = maxDay.clamp(1, 15);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(days, (i) {
        final day = i + 1;
        final dayShifts = shifts.where((s) => s.date.day == day).toList();
        final hours = dayShifts.isEmpty
            ? 0.0
            : dayShifts.map((s) => PayCalculator.calculateShift(s, pay).total.inMinutes / 60.0).reduce((a, b) => a + b);
        final hasOt = hours > threshold;
        final height = (hours / (threshold * 1.5)).clamp(0.05, 1.0);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: FractionallySizedBox(
                    heightFactor: height,
                    child: Container(
                      decoration: BoxDecoration(
                        color: hasOt ? AppColors.gold : AppColors.textMuted.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text('$day', style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ],
            ),
          ),
        );
      }),
    );
  }
}
