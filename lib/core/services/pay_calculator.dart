import '../../models/pay_settings.dart';
import '../../models/shift_entry.dart';

class ShiftPayBreakdown {
  final Duration regular;
  final Duration overtime;
  final double regularPay;
  final double overtimePay;

  const ShiftPayBreakdown({
    required this.regular,
    required this.overtime,
    required this.regularPay,
    required this.overtimePay,
  });

  Duration get total => regular + overtime;
  double get totalPay => regularPay + overtimePay;
}

class PayCalculator {
  PayCalculator._();

  static Duration minutesToDuration(int minutes) => Duration(minutes: minutes);

  static String formatDuration(Duration d, {bool compact = false}) {
    final totalMinutes = d.inMinutes;
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (compact) {
      if (hours > 0 && mins > 0) return '${hours}h ${mins.toString().padLeft(2, '0')}m';
      if (hours > 0) return '${hours}h';
      return '${mins}m';
    }
    if (hours > 0) return '${hours}h ${mins.toString().padLeft(2, '0')}m';
    return '${mins}m';
  }

  static String formatDurationShort(Duration d) {
    final totalMinutes = d.inMinutes;
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    return '${hours}h ${mins.toString().padLeft(2, '0')}m';
  }

  static String formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatCurrency(double amount, String currencyCode) {
    final symbol = _currencySymbol(currencyCode);
    final formatted = amount.toStringAsFixed(2);
    if (symbol == currencyCode) return '$currencyCode $formatted';
    return '$symbol$formatted';
  }

  static String _currencySymbol(String code) {
    return switch (code) {
      'USD' => '\$',
      'EUR' => '€',
      'GBP' => '£',
      'VND' => '₫',
      'JPY' => '¥',
      _ => code,
    };
  }

  static ShiftPayBreakdown calculateShift(ShiftEntry shift, PaySettings settings) {
    final net = shift.netDuration;
    return _splitDuration(net, settings);
  }

  static ShiftPayBreakdown _splitDuration(Duration net, PaySettings settings) {
    if (!settings.overtimeEnabled || settings.overtimeRule == OvertimeRule.disabled) {
      final pay = _hoursFromDuration(net) * settings.hourlyRate;
      return ShiftPayBreakdown(
        regular: net,
        overtime: Duration.zero,
        regularPay: pay,
        overtimePay: 0,
      );
    }

    final threshold = Duration(minutes: (settings.overtimeThresholdHours * 60).round());
    if (net <= threshold) {
      final pay = _hoursFromDuration(net) * settings.hourlyRate;
      return ShiftPayBreakdown(
        regular: net,
        overtime: Duration.zero,
        regularPay: pay,
        overtimePay: 0,
      );
    }

    final regular = threshold;
    final overtime = net - threshold;
    final regularPay = _hoursFromDuration(regular) * settings.hourlyRate;
    final overtimePay = _hoursFromDuration(overtime) * settings.hourlyRate * settings.overtimeMultiplier;
    return ShiftPayBreakdown(
      regular: regular,
      overtime: overtime,
      regularPay: regularPay,
      overtimePay: overtimePay,
    );
  }

  static double _hoursFromDuration(Duration d) => d.inMinutes / 60.0;

  static ShiftPayBreakdown aggregate(List<ShiftEntry> shifts, PaySettings settings) {
    var regular = Duration.zero;
    var overtime = Duration.zero;
    var regularPay = 0.0;
    var overtimePay = 0.0;

    for (final shift in shifts) {
      final b = calculateShift(shift, settings);
      regular += b.regular;
      overtime += b.overtime;
      regularPay += b.regularPay;
      overtimePay += b.overtimePay;
    }

    return ShiftPayBreakdown(
      regular: regular,
      overtime: overtime,
      regularPay: regularPay,
      overtimePay: overtimePay,
    );
  }

  static DateTime startOfWeek(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return d.subtract(Duration(days: d.weekday - 1));
  }

  static DateTime endOfWeek(DateTime date) => startOfWeek(date).add(const Duration(days: 6));

  static List<ShiftEntry> shiftsForWeek(List<ShiftEntry> all, DateTime weekDate) {
    final start = startOfWeek(weekDate);
    final end = endOfWeek(weekDate).add(const Duration(hours: 23, minutes: 59, seconds: 59));
    return all.where((s) => !s.date.isBefore(start) && !s.date.isAfter(end)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static (DateTime, DateTime) payPeriodRange(PaySettings settings, DateTime reference) {
    return switch (settings.payPeriod) {
      PayPeriodType.weekly => (startOfWeek(reference), endOfWeek(reference)),
      PayPeriodType.biweekly => _biweeklyRange(reference),
      PayPeriodType.monthly => (
          DateTime(reference.year, reference.month, 1),
          DateTime(reference.year, reference.month + 1, 0, 23, 59, 59),
        ),
    };
  }

  static (DateTime, DateTime) _biweeklyRange(DateTime reference) {
    final monthStart = DateTime(reference.year, reference.month, 1);
    final day = reference.day;
    if (day <= 15) {
      return (monthStart, DateTime(reference.year, reference.month, 15, 23, 59, 59));
    }
    return (
      DateTime(reference.year, reference.month, 16),
      DateTime(reference.year, reference.month + 1, 0, 23, 59, 59),
    );
  }
}
