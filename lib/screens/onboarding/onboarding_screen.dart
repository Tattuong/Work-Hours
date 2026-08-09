import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/pay_settings.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/wh_design.dart';
import '../main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _rateController = TextEditingController(text: '22.50');
  PayPeriodType _payPeriod = PayPeriodType.weekly;
  bool _overtimeEnabled = true;
  double _multiplier = 1.5;
  String _currency = 'USD';

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WhScaffold(
      extendBody: false,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.gold, width: 2)),
                  ),
                  const SizedBox(width: 8),
                  Text('WORK HOURS', style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 12, letterSpacing: 3)),
                ],
              ),
              const SizedBox(height: 32),
              Text(AppStrings.t(context, 'onboardingTitle'), style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w300)),
              const SizedBox(height: 8),
              Text(AppStrings.t(context, 'onboardingSubtitle'), style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 32),
              WhCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WhSectionLabel(AppStrings.t(context, 'hourlyRate')),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _rateController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
                            style: GoogleFonts.playfairDisplay(color: AppColors.gold, fontSize: 36),
                            decoration: const InputDecoration(
                              prefixText: '\$ ',
                              prefixStyle: TextStyle(color: AppColors.gold, fontSize: 36),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        _CurrencyDropdown(value: _currency, onChanged: (v) => setState(() => _currency = v)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WhCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WhSectionLabel(AppStrings.t(context, 'payPeriod')),
                    _RadioTile(title: AppStrings.t(context, 'payWeekly'), selected: _payPeriod == PayPeriodType.weekly, onTap: () => setState(() => _payPeriod = PayPeriodType.weekly)),
                    const Divider(color: AppColors.border, height: 1),
                    _RadioTile(title: AppStrings.t(context, 'payBiweekly'), selected: _payPeriod == PayPeriodType.biweekly, onTap: () => setState(() => _payPeriod = PayPeriodType.biweekly)),
                    const Divider(color: AppColors.border, height: 1),
                    _RadioTile(title: AppStrings.t(context, 'payMonthly'), selected: _payPeriod == PayPeriodType.monthly, onTap: () => setState(() => _payPeriod = PayPeriodType.monthly)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WhCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(AppStrings.t(context, 'overtimeAfter'), style: const TextStyle(color: AppColors.textPrimary)),
                      value: _overtimeEnabled,
                      activeTrackColor: AppColors.gold.withValues(alpha: 0.5),
                      activeThumbColor: AppColors.gold,
                      onChanged: (v) => setState(() => _overtimeEnabled = v),
                    ),
                    if (_overtimeEnabled) ...[
                      const Divider(color: AppColors.border, height: 1),
                      ListTile(
                        title: Text(AppStrings.t(context, 'multiplier'), style: const TextStyle(color: AppColors.textSecondary)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${_multiplier}x', style: const TextStyle(color: AppColors.textPrimary)),
                            const Icon(Icons.chevron_right, color: AppColors.textMuted),
                          ],
                        ),
                        onTap: () => _pickMultiplier(context),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 32),
              WhGoldButton(
                label: AppStrings.t(context, 'continueBtn'),
                onPressed: _continue,
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => _skip(context),
                  child: Text(AppStrings.t(context, 'skipForNow'), style: const TextStyle(color: AppColors.textMuted)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickMultiplier(BuildContext context) async {
    final options = [1.25, 1.5, 1.75, 2.0];
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkCard,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((m) {
          return ListTile(
            title: Text('${m}x', style: const TextStyle(color: AppColors.textPrimary)),
            onTap: () {
              setState(() => _multiplier = m);
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  Future<void> _continue() async {
    final rate = double.tryParse(_rateController.text) ?? 22.50;
    final settings = PaySettings(
      hourlyRate: rate,
      currencyCode: _currency,
      payPeriod: _payPeriod,
      overtimeEnabled: _overtimeEnabled,
      overtimeMultiplier: _multiplier,
      onboardingComplete: true,
    );
    await context.read<SettingsProvider>().completeOnboarding(settings);
    if (context.mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
    }
  }

  Future<void> _skip(BuildContext context) async {
    await context.read<SettingsProvider>().completeOnboarding(context.read<SettingsProvider>().settings);
    if (context.mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
    }
  }
}

class _RadioTile extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _RadioTile({required this.title, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
      trailing: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: selected ? AppColors.gold : AppColors.textMuted, width: 2),
          color: selected ? AppColors.gold : Colors.transparent,
        ),
        child: selected ? const Icon(Icons.circle, size: 8, color: AppColors.onPrimary) : null,
      ),
      onTap: onTap,
    );
  }
}

class _CurrencyDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _CurrencyDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButton<String>(
        value: value,
        dropdownColor: AppColors.darkCard,
        underline: const SizedBox.shrink(),
        style: const TextStyle(color: AppColors.textPrimary),
        items: ['USD', 'EUR', 'GBP', 'VND'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) { if (v != null) onChanged(v); },
      ),
    );
  }
}
