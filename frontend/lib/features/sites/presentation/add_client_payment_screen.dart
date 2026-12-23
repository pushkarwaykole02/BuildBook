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
import '../data/sites_repository.dart';
import '../domain/site_models.dart';
import 'sites_providers.dart';

class AddClientPaymentScreen extends ConsumerStatefulWidget {
  const AddClientPaymentScreen({
    super.key,
    required this.siteId,
    this.site,
    this.existingPayment,
  });

  final int siteId;
  final SiteModel? site;
  final ClientPaymentModel? existingPayment;

  @override
  ConsumerState<AddClientPaymentScreen> createState() =>
      _AddClientPaymentScreenState();
}

class _AddClientPaymentScreenState
    extends ConsumerState<AddClientPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late String _date;
  late String _mode;
  bool _saving = false;

  bool get _isEditing => widget.existingPayment != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPayment;
    _amountController = TextEditingController(
      text: p != null ? (p.amountPaise ~/ 100).toString() : '',
    );
    _noteController = TextEditingController(text: p?.note ?? '');
    _date = p?.date ?? DateFormatter.toIsoDate(DateTime.now());
    _mode = p?.mode ?? 'UPI';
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
      final repo = ref.read(sitesRepositoryProvider);
      if (_isEditing) {
        await repo.updateClientPayment(
          paymentId: widget.existingPayment!.id,
          siteId: widget.siteId,
          amountPaise: rupees * 100,
          date: _date,
          mode: _mode,
          note: _noteController.text,
        );
      } else {
        await repo.createClientPayment(
          siteId: widget.siteId,
          amountPaise: rupees * 100,
          date: _date,
          mode: _mode,
          note: _noteController.text,
        );
      }
      ref.invalidate(siteSummaryProvider(widget.siteId));
      ref.invalidate(sitesListProvider);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.clientPaymentSavedSuccess),
        ),
      );
      context.pop();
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

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: _isEditing
                ? l10n.editClientPaymentTitle
                : l10n.newClientPaymentTitle,
            subtitle: widget.site?.clientName,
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
                        l10n.paymentAmountLabel,
                        style: AppTypography.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _amountController,
                        autofocus: !_isEditing,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTypography.headlineLg,
                        decoration: const InputDecoration(
                          hintText: '50000',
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
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.modeCheque,
                              selected: _mode == 'CHEQUE',
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 48,
                              onTap: () => setState(() => _mode = 'CHEQUE'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.noteLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _noteController,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: l10n.noteHint,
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
