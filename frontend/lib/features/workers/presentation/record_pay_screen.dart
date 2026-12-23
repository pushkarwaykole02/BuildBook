import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/select_pill_button.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../sites/presentation/sites_providers.dart';
import '../data/worker_payments_repository.dart';
import '../domain/worker_models.dart';
import 'workers_providers.dart';

class RecordPayExtra {
  const RecordPayExtra({
    this.workerName,
    this.existingPayment,
    this.prefillAmountPaise,
    this.prefillType,
  });

  final String? workerName;
  final WorkerPaymentItemModel? existingPayment;
  final int? prefillAmountPaise;
  final String? prefillType;
}

class RecordPayScreen extends ConsumerStatefulWidget {
  const RecordPayScreen({super.key, required this.workerId, this.extra});

  final int workerId;
  final RecordPayExtra? extra;

  @override
  ConsumerState<RecordPayScreen> createState() => _RecordPayScreenState();
}

class _RecordPayScreenState extends ConsumerState<RecordPayScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late String _date;
  late String _type;
  late String _mode;
  int? _siteId;
  bool _saving = false;

  bool get _isEditing => widget.extra?.existingPayment != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.extra?.existingPayment;
    final prefillPaise = widget.extra?.prefillAmountPaise;

    if (existing != null) {
      _amountController = TextEditingController(
        text: (existing.amountPaise ~/ 100).toString(),
      );
      _noteController = TextEditingController(text: existing.note ?? '');
      _date = existing.date;
      _type = existing.type;
      _mode = existing.mode;
      _siteId = existing.siteId;
    } else {
      _amountController = TextEditingController(
        text: prefillPaise != null && prefillPaise > 0
            ? (prefillPaise ~/ 100).toString()
            : '',
      );
      _noteController = TextEditingController();
      _date = DateFormatter.toIsoDate(DateTime.now());
      _type = widget.extra?.prefillType ?? 'ADVANCE';
      _mode = 'CASH';
      _siteId = null;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_date) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = DateFormatter.toIsoDate(picked));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final rupees = int.tryParse(_amountController.text.trim()) ?? 0;

    setState(() => _saving = true);
    try {
      final repo = ref.read(workerPaymentsRepositoryProvider);
      if (_isEditing) {
        await repo.updatePayment(
          paymentId: widget.extra!.existingPayment!.id,
          workerId: widget.workerId,
          siteId: _siteId,
          amountPaise: rupees * 100,
          date: _date,
          type: _type,
          mode: _mode,
          note: _noteController.text,
        );
      } else {
        await repo.createPayment(
          workerId: widget.workerId,
          siteId: _siteId,
          amountPaise: rupees * 100,
          date: _date,
          type: _type,
          mode: _mode,
          note: _noteController.text,
        );
      }

      ref.invalidate(workerDetailProvider(widget.workerId));
      ref.invalidate(workerStatementProvider);
      ref.invalidate(workersListProvider);
      ref.invalidate(dashboardProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.workerPaymentSavedSuccess),
        ),
      );
      context.pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = ref.watch(localeProvider).languageCode;
    final sitesAsync = ref.watch(sitesListProvider);

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: _isEditing
                ? l10n.editWorkerPaymentTitle
                : l10n.recordPayTitle,
            subtitle: widget.extra?.workerName,
            showBackButton: true,
            showSettingsButton: false,
          ),
          const ColdStartBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: TactileCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.paymentAmountGiveLabel,
                        style: AppTypography.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _amountController,
                        autofocus:
                            !_isEditing &&
                            widget.extra?.prefillAmountPaise == null,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTypography.headlineLg,
                        decoration: const InputDecoration(
                          hintText: '1000',
                          prefixIcon: Icon(Icons.currency_rupee_rounded),
                        ),
                        validator: (v) {
                          final val = int.tryParse(v?.trim() ?? '');
                          if (val == null || val <= 0) {
                            return l10n.invalidAmountError;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.paymentTypeLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        children: [
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.typeAdvance,
                              selected: _type == 'ADVANCE',
                              selectedColor: AppColors.primary,
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 48,
                              onTap: () => setState(() => _type = 'ADVANCE'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.typeSalary,
                              selected: _type == 'SALARY',
                              selectedColor: AppColors.success,
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 48,
                              onTap: () => setState(() => _type = 'SALARY'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.typeBonus,
                              selected: _type == 'BONUS',
                              selectedColor: AppColors.secondary,
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 48,
                              onTap: () => setState(() => _type = 'BONUS'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.paymentModeLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        children: [
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.modeCash,
                              selected: _mode == 'CASH',
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 48,
                              onTap: () => setState(() => _mode = 'CASH'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.modeUpi,
                              selected: _mode == 'UPI',
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 48,
                              onTap: () => setState(() => _mode = 'UPI'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.paymentDateLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_rounded),
                        label: Text(
                          DateFormatter.toDisplayDate(_date, localeCode),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(
                        l10n.optionalSiteLabel,
                        style: AppTypography.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      sitesAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, _) => const SizedBox.shrink(),
                        data: (sites) => DropdownButtonFormField<int?>(
                          initialValue: sites.any((s) => s.id == _siteId)
                              ? _siteId
                              : null,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.apartment_rounded),
                          ),
                          items: [
                            DropdownMenuItem<int?>(
                              value: null,
                              child: Text(l10n.noSiteSelected),
                            ),
                            ...sites.map(
                              (s) => DropdownMenuItem<int?>(
                                value: s.id,
                                child: Text(
                                  s.clientName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) => setState(() => _siteId = v),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.noteLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _noteController,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: l10n.workerPaymentNoteHint,
                          prefixIcon: const Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterXl),
                      ElevatedButton(
                        onPressed: _saving ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.onSecondary,
                                ),
                              )
                            : Text(l10n.save),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
