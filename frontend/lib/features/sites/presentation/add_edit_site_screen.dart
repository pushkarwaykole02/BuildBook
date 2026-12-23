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

class AddEditSiteScreen extends ConsumerStatefulWidget {
  const AddEditSiteScreen({super.key, this.existingSite});

  final SiteModel? existingSite;

  @override
  ConsumerState<AddEditSiteScreen> createState() => _AddEditSiteScreenState();
}

class _AddEditSiteScreenState extends ConsumerState<AddEditSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _clientNameController;
  late final TextEditingController _clientPhoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _contractController;

  late String _startDate;
  String? _endDate;
  late String _status;
  bool _saving = false;

  bool get _isEditing => widget.existingSite != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existingSite;
    _clientNameController = TextEditingController(text: s?.clientName ?? '');
    _clientPhoneController = TextEditingController(text: s?.clientPhone ?? '');
    _addressController = TextEditingController(text: s?.address ?? '');
    _contractController = TextEditingController(
      text: s != null ? (s.contractAmountPaise ~/ 100).toString() : '',
    );
    _startDate = s?.startDate ?? DateFormatter.toIsoDate(DateTime.now());
    _endDate = s?.endDate;
    _status = s?.status ?? 'ONGOING';
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientPhoneController.dispose();
    _addressController.dispose();
    _contractController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isEndDate}) async {
    final initial =
        DateTime.tryParse(isEndDate ? (_endDate ?? _startDate) : _startDate) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isEndDate) {
        _endDate = DateFormatter.toIsoDate(picked);
      } else {
        _startDate = DateFormatter.toIsoDate(picked);
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final rupees = int.tryParse(_contractController.text.trim()) ?? 0;

    setState(() => _saving = true);
    try {
      final repo = ref.read(sitesRepositoryProvider);
      if (_isEditing) {
        await repo.updateSite(
          siteId: widget.existingSite!.id,
          clientName: _clientNameController.text,
          clientPhone: _clientPhoneController.text,
          address: _addressController.text,
          contractAmountPaise: rupees * 100,
          startDate: _startDate,
          endDate: _endDate,
          status: _status,
        );
        ref.invalidate(siteSummaryProvider(widget.existingSite!.id));
      } else {
        await repo.createSite(
          clientName: _clientNameController.text,
          clientPhone: _clientPhoneController.text,
          address: _addressController.text,
          contractAmountPaise: rupees * 100,
          startDate: _startDate,
          endDate: _endDate,
          status: _status,
        );
      }
      ref.invalidate(sitesListProvider);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.siteSavedSuccess),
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
            title: _isEditing ? l10n.editSiteTitle : l10n.newSiteTitle,
            subtitle: l10n.appName,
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
                      Text(l10n.clientNameLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _clientNameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l10n.clientNameHint,
                          prefixIcon: const Icon(Icons.person_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.requiredFieldError
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.clientPhoneLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _clientPhoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l10n.clientPhoneHint,
                          prefixIcon: const Icon(Icons.phone_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? l10n.requiredFieldError
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.siteAddressLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l10n.siteAddressHint,
                          prefixIcon: const Icon(Icons.location_on_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.requiredFieldError
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(
                        l10n.contractAmountLabel,
                        style: AppTypography.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _contractController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTypography.headlineMd,
                        decoration: InputDecoration(
                          hintText: l10n.contractAmountHint,
                          prefixIcon: const Icon(Icons.currency_rupee_rounded),
                        ),
                        validator: (v) {
                          final val = int.tryParse(v?.trim() ?? '');
                          if (val == null || val < 0) {
                            return l10n.invalidAmountError;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.startDateLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      OutlinedButton.icon(
                        onPressed: () => _pickDate(isEndDate: false),
                        icon: const Icon(Icons.calendar_today_rounded),
                        label: Text(
                          DateFormatter.toDisplayDate(_startDate, localeCode),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.endDateLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickDate(isEndDate: true),
                              icon: const Icon(Icons.event_available_rounded),
                              label: Text(
                                _endDate != null
                                    ? DateFormatter.toDisplayDate(
                                        _endDate!,
                                        localeCode,
                                      )
                                    : l10n.selectDate,
                              ),
                            ),
                          ),
                          if (_endDate != null) ...[
                            const SizedBox(width: AppSpacing.gutterSm),
                            TextButton(
                              onPressed: () => setState(() => _endDate = null),
                              child: Text(l10n.clearDate),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.siteStatusLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        children: [
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.statusOngoing,
                              selected: _status == 'ONGOING',
                              selectedColor: AppColors.primary,
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 50,
                              onTap: () => setState(() => _status = 'ONGOING'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: SelectPillButton(
                              label: l10n.statusCompleted,
                              selected: _status == 'COMPLETED',
                              selectedColor: AppColors.primary,
                              unselectedColor: AppColors.surfaceContainerLow,
                              unselectedTextColor: AppColors.onSurface,
                              borderRadius: AppRadius.md,
                              minHeight: 50,
                              onTap: () =>
                                  setState(() => _status = 'COMPLETED'),
                            ),
                          ),
                        ],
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
