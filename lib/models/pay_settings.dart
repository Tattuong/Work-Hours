enum PayPeriodType { weekly, biweekly, monthly }

enum OvertimeRule { afterDailyHours, afterWeeklyHours, disabled }

class PaySettings {
  final double hourlyRate;
  final String currencyCode;
  final PayPeriodType payPeriod;
  final bool overtimeEnabled;
  final OvertimeRule overtimeRule;
  final double overtimeThresholdHours;
  final double overtimeMultiplier;
  final int defaultBreakMinutes;
  final bool onboardingComplete;

  const PaySettings({
    this.hourlyRate = 22.50,
    this.currencyCode = 'USD',
    this.payPeriod = PayPeriodType.weekly,
    this.overtimeEnabled = true,
    this.overtimeRule = OvertimeRule.afterDailyHours,
    this.overtimeThresholdHours = 8,
    this.overtimeMultiplier = 1.5,
    this.defaultBreakMinutes = 30,
    this.onboardingComplete = false,
  });

  PaySettings copyWith({
    double? hourlyRate,
    String? currencyCode,
    PayPeriodType? payPeriod,
    bool? overtimeEnabled,
    OvertimeRule? overtimeRule,
    double? overtimeThresholdHours,
    double? overtimeMultiplier,
    int? defaultBreakMinutes,
    bool? onboardingComplete,
  }) {
    return PaySettings(
      hourlyRate: hourlyRate ?? this.hourlyRate,
      currencyCode: currencyCode ?? this.currencyCode,
      payPeriod: payPeriod ?? this.payPeriod,
      overtimeEnabled: overtimeEnabled ?? this.overtimeEnabled,
      overtimeRule: overtimeRule ?? this.overtimeRule,
      overtimeThresholdHours: overtimeThresholdHours ?? this.overtimeThresholdHours,
      overtimeMultiplier: overtimeMultiplier ?? this.overtimeMultiplier,
      defaultBreakMinutes: defaultBreakMinutes ?? this.defaultBreakMinutes,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  Map<String, dynamic> toJson() => {
        'hourlyRate': hourlyRate,
        'currencyCode': currencyCode,
        'payPeriod': payPeriod.index,
        'overtimeEnabled': overtimeEnabled,
        'overtimeRule': overtimeRule.index,
        'overtimeThresholdHours': overtimeThresholdHours,
        'overtimeMultiplier': overtimeMultiplier,
        'defaultBreakMinutes': defaultBreakMinutes,
        'onboardingComplete': onboardingComplete,
      };

  factory PaySettings.fromJson(Map<String, dynamic> json) => PaySettings(
        hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 22.50,
        currencyCode: json['currencyCode'] as String? ?? 'USD',
        payPeriod: PayPeriodType.values[json['payPeriod'] as int? ?? 0],
        overtimeEnabled: json['overtimeEnabled'] as bool? ?? true,
        overtimeRule: OvertimeRule.values[json['overtimeRule'] as int? ?? 0],
        overtimeThresholdHours: (json['overtimeThresholdHours'] as num?)?.toDouble() ?? 8,
        overtimeMultiplier: (json['overtimeMultiplier'] as num?)?.toDouble() ?? 1.5,
        defaultBreakMinutes: json['defaultBreakMinutes'] as int? ?? 30,
        onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      );
}

class LocationTag {
  final String id;
  final String name;
  final int colorIndex;

  const LocationTag({
    required this.id,
    required this.name,
    this.colorIndex = 0,
  });

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'colorIndex': colorIndex};

  factory LocationTag.fromJson(Map<String, dynamic> json) => LocationTag(
        id: json['id'] as String,
        name: json['name'] as String,
        colorIndex: json['colorIndex'] as int? ?? 0,
      );
}
