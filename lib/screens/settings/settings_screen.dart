import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/export_service.dart';
import '../../core/services/pay_calculator.dart';
import '../../models/pay_settings.dart';
import '../../models/shop_item.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shift_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/wh_design.dart';
import '../onboarding/onboarding_screen.dart';
import '../privacy_policy_screen.dart';
import '../shop/shop_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final shop = context.watch<ShopProvider>();
    final pay = settings.settings;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.t(context, 'settings'), style: const TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w300)),
            const SizedBox(height: 20),
            if (!shop.hasRemoveAds) _ProCard(shop: shop),
            const SizedBox(height: 20),
            const WhSectionLabel('PAY'),
            const SizedBox(height: 8),
            WhCard(
              child: Column(
                children: [
                  _SettingTile(
                    title: AppStrings.t(context, 'hourlyRateSetting'),
                    value: PayCalculator.formatCurrency(pay.hourlyRate, pay.currencyCode),
                    onTap: () => _editRate(context, pay),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingTile(
                    title: AppStrings.t(context, 'overtimeSetting'),
                    value: pay.overtimeEnabled ? 'After ${pay.overtimeThresholdHours.toInt()}h • ${pay.overtimeMultiplier}x' : 'Off',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen())),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingTile(title: AppStrings.t(context, 'currency'), value: pay.currencyCode, onTap: () {}),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const WhSectionLabel('DATA'),
            const SizedBox(height: 8),
            WhCard(
              child: Column(
                children: [
                  _SettingTile(
                    title: AppStrings.t(context, 'exportCsv'),
                    icon: Icons.table_chart_outlined,
                    onTap: () => _exportCsv(context, shop),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingTile(
                    title: AppStrings.t(context, 'exportPdf'),
                    icon: Icons.picture_as_pdf_outlined,
                    onTap: () => _exportPdf(context, shop),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingTile(
                    title: AppStrings.t(context, 'backupFile'),
                    icon: Icons.backup_outlined,
                    onTap: () => _backup(context, shop),
                  ),
                  if (shop.hasBackup) ...[
                    const Divider(color: AppColors.border, height: 1),
                    _SettingTile(
                      title: AppStrings.t(context, 'restoreFile'),
                      icon: Icons.restore_outlined,
                      onTap: () => _restore(context),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            const WhSectionLabel('APPEARANCE'),
            const SizedBox(height: 8),
            WhCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopScreen(initialTab: ShopRewardsTab.themes)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.palette_outlined, color: AppColors.gold),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.t(context, 'appearance'), style: const TextStyle(color: AppColors.textPrimary)),
                        Text(AppStrings.t(context, 'changeTheme'), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(_activeThemeLabel(context, shop), style: const TextStyle(color: AppColors.gold, fontSize: 12)),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const WhSectionLabel('TAGS'),
            const SizedBox(height: 8),
            _TagsSection(settings: settings, shop: shop),
            if (shop.hasReminders) ...[
              const SizedBox(height: 20),
              const WhSectionLabel('REMINDERS'),
              const SizedBox(height: 8),
              _RemindersSection(settings: settings),
            ],
            const SizedBox(height: 20),
            const WhSectionLabel('SHOP'),
            const SizedBox(height: 8),
            WhCard(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())),
              child: Row(
                children: [
                  const Icon(Icons.storefront_outlined, color: AppColors.gold),
                  const SizedBox(width: 12),
                  Expanded(child: Text(AppStrings.t(context, 'navShop'), style: const TextStyle(color: AppColors.textPrimary))),
                  Text('${shop.coins}', style: const TextStyle(color: AppColors.gold)),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhCard(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
              child: Row(
                children: [
                  const Icon(Icons.privacy_tip_outlined, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(AppStrings.t(context, 'privacyPolicy'), style: const TextStyle(color: AppColors.textPrimary))),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(AppStrings.t(context, 'version', {'version': '1.0.0'}), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Future<void> _editRate(BuildContext context, PaySettings pay) async {
    final controller = TextEditingController(text: pay.hourlyRate.toStringAsFixed(2));
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: Text(AppStrings.t(context, 'hourlyRateSetting'), style: const TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppColors.gold, fontSize: 24),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t(context, 'cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(controller.text)),
            child: Text(AppStrings.t(context, 'save')),
          ),
        ],
      ),
    );
    if (result != null && context.mounted) {
      await context.read<SettingsProvider>().updateSettings(pay.copyWith(hourlyRate: result));
    }
  }

  Future<void> _exportCsv(BuildContext context, ShopProvider shop) async {
    if (!shop.hasExportCsv) {
      AppToast.show(context, title: AppStrings.t(context, 'exportLocked'));
      return;
    }
    final settings = context.read<SettingsProvider>();
    final shifts = context.read<ShiftProvider>().shifts;
    final tagNames = {for (final t in settings.tags) t.id: t.name};
    await ExportService.exportCsv(shifts: shifts, settings: settings.settings, tagNames: tagNames);
  }

  Future<void> _exportPdf(BuildContext context, ShopProvider shop) async {
    if (!shop.hasExportPdf) {
      AppToast.show(context, title: AppStrings.t(context, 'exportPdfLocked'));
      return;
    }
    final settings = context.read<SettingsProvider>();
    final shifts = context.read<ShiftProvider>().shifts;
    final tagNames = {for (final t in settings.tags) t.id: t.name};
    await ExportService.exportPdfText(shifts: shifts, settings: settings.settings, tagNames: tagNames, title: 'All Shifts');
  }

  Future<void> _backup(BuildContext context, ShopProvider shop) async {
    if (!shop.hasBackup) {
      AppToast.show(context, title: AppStrings.t(context, 'backupLocked'));
      return;
    }
    await ExportService.backupData(context.read<ShiftProvider>().backupJson());
  }

  Future<void> _restore(BuildContext context) async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: Text(AppStrings.t(context, 'restoreFile'), style: const TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(hintText: AppStrings.t(context, 'pasteBackupJson')),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t(context, 'cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );
    if (raw == null || raw.isEmpty || !context.mounted) return;
    try {
      await context.read<ShiftProvider>().restoreFromJson(raw);
      if (context.mounted) AppToast.show(context, title: AppStrings.t(context, 'restoreSuccess'));
    } catch (_) {
      if (context.mounted) AppToast.show(context, title: AppStrings.t(context, 'restoreFailed'));
    }
  }

  String _activeThemeLabel(BuildContext context, ShopProvider shop) {
    for (final item in ShopCatalog.items) {
      if (item.id == shop.activeThemeId) return AppStrings.t(context, item.nameKey);
    }
    return AppStrings.t(context, 'active');
  }
}

class _SettingTile extends StatelessWidget {
  final String title;
  final String? value;
  final IconData? icon;
  final VoidCallback onTap;

  const _SettingTile({required this.title, this.value, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icon != null ? Icon(icon, color: AppColors.textSecondary, size: 20) : null,
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) Text(value!, style: const TextStyle(color: AppColors.textMuted)),
          const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _ProCard extends StatelessWidget {
  final ShopProvider shop;

  const _ProCard({required this.shop});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [AppColors.gold.withValues(alpha: 0.15), AppColors.darkCard],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.t(context, 'workHoursPro'), style: const TextStyle(color: AppColors.gold, fontSize: 11, letterSpacing: 1.5)),
                const SizedBox(height: 4),
                Text(AppStrings.t(context, 'removeAdsForever'), style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                Text(AppStrings.t(context, 'oneTimePayment'), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          if (!shop.isBillingDisabled && shop.billing.removeAdsProduct != null)
            WhGoldButton(
              label: shop.billing.removeAdsProduct!.price,
              expanded: false,
              onPressed: shop.isPurchasing ? null : () => shop.buyRemoveAdsViaBilling(),
            )
          else
            WhGoldButton(
              label: '500',
              expanded: false,
              onPressed: shop.isPurchasing
                  ? null
                  : () {
                      final result = shop.buyWithCoins('remove_ads');
                      if (result != ShopPurchaseResult.success && context.mounted) {
                        AppToast.show(context, title: AppStrings.t(context, 'insufficientCoins'));
                      }
                    },
            ),
        ],
      ),
    );
  }
}

class _TagsSection extends StatelessWidget {
  final SettingsProvider settings;
  final ShopProvider shop;

  const _TagsSection({required this.settings, required this.shop});

  @override
  Widget build(BuildContext context) {
    final limit = settings.tagLimit(shop.hasUnlimitedTags);
    final canAdd = settings.tags.length < limit;

    return WhCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(AppStrings.t(context, 'locationTags'), style: const TextStyle(color: AppColors.textPrimary))),
              Text('${settings.tags.length}/$limit', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in settings.tags)
                InputChip(
                  label: Text(tag.name),
                  deleteIcon: settings.tags.length > 1 ? const Icon(Icons.close, size: 16) : null,
                  onDeleted: settings.tags.length > 1 ? () => settings.removeTag(tag.id) : null,
                  backgroundColor: AppColors.darkBackground,
                  side: BorderSide(color: settings.activeTagId == tag.id ? AppColors.gold : AppColors.border),
                  labelStyle: TextStyle(color: settings.activeTagId == tag.id ? AppColors.gold : AppColors.textPrimary),
                ),
              if (canAdd)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16, color: AppColors.gold),
                  label: Text(AppStrings.t(context, 'addTag'), style: const TextStyle(color: AppColors.gold)),
                  backgroundColor: AppColors.darkBackground,
                  side: const BorderSide(color: AppColors.border),
                  onPressed: () => _addTag(context),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _addTag(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        title: Text(AppStrings.t(context, 'addTag'), style: const TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t(context, 'cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    final ok = await context.read<SettingsProvider>().addTag(name, maxTags: settings.tagLimit(shop.hasUnlimitedTags));
    if (!ok && context.mounted) {
      AppToast.show(context, title: AppStrings.t(context, 'tagLimitReached'));
    }
  }
}

class _RemindersSection extends StatelessWidget {
  final SettingsProvider settings;

  const _RemindersSection({required this.settings});

  @override
  Widget build(BuildContext context) {
    final reminderTime = settings.clockInReminderTime;
    final timeLabel = '${reminderTime.hour.toString().padLeft(2, '0')}:${reminderTime.minute.toString().padLeft(2, '0')}';

    return WhCard(
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(AppStrings.t(context, 'clockInReminder'), style: const TextStyle(color: AppColors.textPrimary)),
            subtitle: settings.clockInReminderEnabled ? Text(timeLabel, style: const TextStyle(color: AppColors.gold)) : null,
            value: settings.clockInReminderEnabled,
            activeThumbColor: AppColors.gold,
            onChanged: (v) async {
              await settings.setClockInReminderEnabled(v);
              if (v && context.mounted) {
                final picked = await showTimePicker(context: context, initialTime: settings.clockInReminderTime);
                if (picked != null) await settings.setClockInReminderTime(picked);
              }
            },
          ),
          if (settings.clockInReminderEnabled)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(timeLabel, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
              trailing: const Icon(Icons.schedule, color: AppColors.textMuted, size: 18),
              onTap: () async {
                final picked = await showTimePicker(context: context, initialTime: settings.clockInReminderTime);
                if (picked != null) await settings.setClockInReminderTime(picked);
              },
            ),
          const Divider(color: AppColors.border, height: 1),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(AppStrings.t(context, 'forgotClockOut'), style: const TextStyle(color: AppColors.textPrimary)),
            value: settings.forgotClockOutReminderEnabled,
            activeThumbColor: AppColors.gold,
            onChanged: settings.setForgotClockOutReminderEnabled,
          ),
        ],
      ),
    );
  }
}
