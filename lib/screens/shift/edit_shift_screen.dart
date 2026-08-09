import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/pay_calculator.dart';
import '../../models/shift_entry.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shift_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/wh_design.dart';

class EditShiftScreen extends StatefulWidget {
  final DateTime date;
  final ShiftEntry? shift;

  const EditShiftScreen({super.key, required this.date, this.shift});

  @override
  State<EditShiftScreen> createState() => _EditShiftScreenState();
}

class _EditShiftScreenState extends State<EditShiftScreen> {
  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late int _breakMinutes;
  String? _tagId;
  String _note = '';
  late String _id;

  @override
  void initState() {
    super.initState();
    _date = widget.date;
    if (widget.shift != null) {
      final s = widget.shift!;
      _id = s.id;
      _start = TimeOfDay.fromDateTime(s.start);
      _end = TimeOfDay.fromDateTime(s.end);
      _breakMinutes = s.breakMinutes;
      _tagId = s.tagId;
      _note = s.note ?? '';
    } else {
      _id = const Uuid().v4();
      _start = const TimeOfDay(hour: 8, minute: 0);
      _end = const TimeOfDay(hour: 17, minute: 30);
      _breakMinutes = context.read<SettingsProvider>().settings.defaultBreakMinutes;
      _tagId = context.read<SettingsProvider>().activeTagId;
    }
  }

  ShiftEntry _buildShift() {
    final start = DateTime(_date.year, _date.month, _date.day, _start.hour, _start.minute);
    var end = DateTime(_date.year, _date.month, _date.day, _end.hour, _end.minute);
    if (end.isBefore(start)) end = end.add(const Duration(days: 1));
    return ShiftEntry(
      id: _id,
      date: DateTime(_date.year, _date.month, _date.day),
      start: start,
      end: end,
      breakMinutes: _breakMinutes,
      tagId: _tagId,
      note: _note.isEmpty ? null : _note,
      isManual: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pay = context.watch<SettingsProvider>().settings;
    final settingsProv = context.watch<SettingsProvider>();
    final tags = settingsProv.tags;
    final shop = context.watch<ShopProvider>();
    final tagLimit = settingsProv.tagLimit(shop.hasUnlimitedTags);
    final shift = _buildShift();
    final breakdown = PayCalculator.calculateShift(shift, pay);

    return WhScaffold(
      extendBody: false,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => Navigator.pop(context)),
        title: Text(AppStrings.t(context, 'editShift'), style: const TextStyle(fontSize: 14, letterSpacing: 2)),
        centerTitle: true,
        actions: [
          if (widget.shift != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await context.read<ShiftProvider>().deleteShift(_id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            WhCard(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2030));
                if (picked != null) setState(() => _date = picked);
              },
              child: Row(
                children: [
                  Text(AppStrings.t(context, 'date'), style: const TextStyle(color: AppColors.textSecondary)),
                  const Spacer(),
                  Text(DateFormat('EEEE, d MMMM').format(_date), style: const TextStyle(color: AppColors.textPrimary)),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhCard(
              child: Row(
                children: [
                  Expanded(child: _TimePicker(label: AppStrings.t(context, 'start'), time: _start, onPick: (t) => setState(() => _start = t))),
                  Container(width: 1, height: 60, color: AppColors.border),
                  Expanded(child: _TimePicker(label: AppStrings.t(context, 'end'), time: _end, onPick: (t) => setState(() => _end = t))),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhCard(
              onTap: () => _pickBreak(context),
              child: Row(
                children: [
                  Text(AppStrings.t(context, 'unpaidBreak'), style: const TextStyle(color: AppColors.textSecondary)),
                  const Spacer(),
                  Text(_breakStr(_breakMinutes), style: const TextStyle(color: AppColors.textPrimary)),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WhSectionLabel(AppStrings.t(context, 'summary')),
                  const SizedBox(height: 12),
                  _SummaryRow(label: AppStrings.t(context, 'regular'), value: PayCalculator.formatDurationShort(breakdown.regular)),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: AppStrings.t(context, 'overtimeLabel'),
                    value: PayCalculator.formatDurationShort(breakdown.overtime),
                    badge: breakdown.overtime.inMinutes > 0,
                  ),
                  const Divider(color: AppColors.border, height: 24),
                  _SummaryRow(
                    label: AppStrings.t(context, 'estimatedPay'),
                    value: PayCalculator.formatCurrency(breakdown.totalPay, pay.currencyCode),
                    gold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WhCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: (v) => _note = v,
                    controller: TextEditingController(text: _note),
                    decoration: InputDecoration(hintText: AppStrings.t(context, 'addNote'), border: InputBorder.none),
                    style: const TextStyle(color: AppColors.textPrimary),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in tags)
                        ChoiceChip(
                          label: Text(tag.name),
                          selected: _tagId == tag.id,
                          onSelected: (_) => setState(() => _tagId = tag.id),
                          selectedColor: AppColors.gold,
                          labelStyle: TextStyle(color: _tagId == tag.id ? AppColors.onPrimary : AppColors.textPrimary),
                          side: const BorderSide(color: AppColors.border),
                          backgroundColor: AppColors.darkBackground,
                        ),
                      if (tags.length < tagLimit)
                        ActionChip(
                          avatar: const Icon(Icons.add, size: 16, color: AppColors.gold),
                          label: Text(AppStrings.t(context, 'addTag'), style: const TextStyle(color: AppColors.gold)),
                          backgroundColor: AppColors.darkBackground,
                          side: const BorderSide(color: AppColors.border),
                          onPressed: () => _addTag(context, settingsProv, tagLimit),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            WhGoldButton(
              label: AppStrings.t(context, 'save'),
              onPressed: () async {
                await context.read<ShiftProvider>().saveShift(_buildShift());
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _breakStr(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '$h:${m.toString().padLeft(2, '0')}';
  }

  Future<void> _addTag(BuildContext context, SettingsProvider settingsProv, int maxTags) async {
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
    if (name == null || name.isEmpty || !mounted) return;
    final ok = await settingsProv.addTag(name, maxTags: maxTags);
    if (!ok && mounted) {
      AppToast.show(context, title: AppStrings.t(context, 'tagLimitReached'));
      return;
    }
    final newTag = settingsProv.tags.lastWhere((t) => t.name == name);
    setState(() => _tagId = newTag.id);
  }

  Future<void> _pickBreak(BuildContext context) async {
    final options = [0, 15, 30, 45, 60];
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkCard,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: options.map((m) {
          return ListTile(
            title: Text(_breakStr(m), style: const TextStyle(color: AppColors.textPrimary)),
            onTap: () {
              setState(() => _breakMinutes = m);
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }
}

class _TimePicker extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onPick;

  const _TimePicker({required this.label, required this.time, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time);
        if (picked != null) onPick(picked);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: GoogleFonts.playfairDisplay(color: AppColors.textPrimary, fontSize: 32),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool badge;
  final bool gold;

  const _SummaryRow({required this.label, required this.value, this.badge = false, this.gold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const Spacer(),
        if (badge) WhOtBadge(value) else Text(value, style: TextStyle(color: gold ? AppColors.gold : AppColors.textPrimary, fontSize: gold ? 20 : 14)),
      ],
    );
  }
}
