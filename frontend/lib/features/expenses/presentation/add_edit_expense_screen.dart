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
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../reports/presentation/reports_providers.dart';
import '../../sites/presentation/sites_providers.dart';
import '../data/expenses_repository.dart';
import '../domain/expense_model.dart';

class AddEditExpenseExtra {
  const AddEditExpenseExtra({this.initialSiteId, this.existingExpense});

  final int? initialSiteId;
  final ExpenseModel? existingExpense;
}

class AddEditExpenseScreen extends ConsumerStatefulWidget {
  const AddEditExpenseScreen({super.key, this.extra});

  final AddEditExpenseExtra? extra;

  @override
  ConsumerState<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _itemController;
  late final TextEditingController _amountController;
  late final TextEditingController _shopController;
  late final TextEditingController _categoryController;
  late final TextEditingController _billUrlController;

  int? _siteId;
  late String _date;
  bool _saving = false;

  bool get _isEditing => widget.extra?.existingExpense != null;

  static const _presetCategories = [
    'Cement & Sand',
    'Tiles & Marble',
    'Wood & Plywood',
    'Paint & Putty',
    'Electrical',
    'Plumbing',
    'Hardware',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.extra?.existingExpense;
    _itemController = TextEditingController(text: e?.itemName ?? '');
    _amountController = TextEditingController(
      text: e != null ? (e.amountPaise ~/ 100).toString() : '',
    );
    _shopController = TextEditingController(text: e?.shopName ?? '');
    _categoryController = TextEditingController(
      text: e?.category ?? 'Cement & Sand',
    );
    _billUrlController = TextEditingController(text: e?.billPhotoUrl ?? '');
    _siteId = e?.siteId ?? widget.extra?.initialSiteId;
    _date = e?.date ?? DateFormatter.toIsoDate(DateTime.now());
  }

  @override
  void dispose() {
    _itemController.dispose();
    _amountController.dispose();
    _shopController.dispose();
    _categoryController.dispose();
    _billUrlController.dispose();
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
    if (_siteId == null) return;

    final l10n = AppLocalizations.of(context);
    final rupees = int.tryParse(_amountController.text.trim()) ?? 0;

    setState(() => _saving = true);
    try {
      final repo = ref.read(expensesRepositoryProvider);
      if (_isEditing) {
        await repo.updateExpense(
          expenseId: widget.extra!.existingExpense!.id,
          siteId: _siteId!,
          itemName: _itemController.text,
          amountPaise: rupees * 100,
          date: _date,
          shopName: _shopController.text,
          category: _categoryController.text,
          billPhotoUrl: _billUrlController.text,
        );
      } else {
        await repo.createExpense(
          siteId: _siteId!,
          itemName: _itemController.text,
          amountPaise: rupees * 100,
          date: _date,
          shopName: _shopController.text,
          category: _categoryController.text,
          billPhotoUrl: _billUrlController.text,
        );
      }

      ref.invalidate(siteSummaryProvider(_siteId!));
      if (widget.extra?.existingExpense != null &&
          widget.extra!.existingExpense!.siteId != _siteId) {
        ref.invalidate(
          siteSummaryProvider(widget.extra!.existingExpense!.siteId),
        );
      }
      ref.invalidate(sitesListProvider);
      ref.invalidate(dashboardProvider);
      ref.invalidate(profitReportProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.expenseSavedSuccess),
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
            title: _isEditing ? l10n.editExpenseTitle : l10n.addExpense,
            subtitle: l10n.addExpenseSubtitle,
            showBackButton: true,
            showSettingsButton: false,
          ),
          const ColdStartBanner(),
          Expanded(
            child: sitesAsync.when(
              loading: () => const AppLoadingView(),
              error: (err, _) => AppErrorView(
                message: err.toString() == 'NETWORK_ERROR'
                    ? l10n.networkError
                    : err.toString(),
                onRetry: () => ref.invalidate(sitesListProvider),
              ),
              data: (sites) {
                if (sites.isEmpty) {
                  return AppEmptyView(
                    icon: Icons.apartment_rounded,
                    title: l10n.addExpense,
                    subtitle: l10n.needSiteForExpense,
                    action: SizedBox(
                      width: 210,
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/sites/new'),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.addSiteButton),
                      ),
                    ),
                  );
                }

                _siteId ??= sites.first.id;
                final validSiteId = sites.any((s) => s.id == _siteId)
                    ? _siteId!
                    : sites.first.id;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.pageMargin),
                  child: TactileCard(
                    borderRadius: AppRadius.xl,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.itemNameLabel,
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _itemController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: l10n.itemNameHint,
                              prefixIcon: const Icon(Icons.inventory_2_rounded),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.requiredFieldError
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Text(
                            l10n.expenseAmountLabel,
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: AppTypography.headlineMd,
                            decoration: const InputDecoration(
                              hintText: '0',
                              prefixIcon: Icon(
                                Icons.currency_rupee_rounded,
                                color: AppColors.secondary,
                              ),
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
                          Text(l10n.siteLabel, style: AppTypography.titleMd),
                          const SizedBox(height: AppSpacing.gutterSm),
                          DropdownButtonFormField<int>(
                            initialValue: validSiteId,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.apartment_rounded),
                            ),
                            items: sites
                                .map(
                                  (s) => DropdownMenuItem<int>(
                                    value: s.id,
                                    child: Text(
                                      s.clientName,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _siteId = v);
                            },
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Text(l10n.dateLabel, style: AppTypography.titleMd),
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
                            l10n.shopNameLabel,
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _shopController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: l10n.shopNameHint,
                              prefixIcon: const Icon(Icons.storefront_rounded),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.requiredFieldError
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Text(
                            l10n.categoryLabel,
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          Wrap(
                            spacing: AppSpacing.gutterSm,
                            runSpacing: AppSpacing.gutterSm,
                            children: _presetCategories.map((cat) {
                              final selected =
                                  _categoryController.text.trim() == cat;
                              return ChoiceChip(
                                label: Text(cat),
                                selected: selected,
                                selectedColor: AppColors.secondary,
                                labelStyle: AppTypography.labelSm.copyWith(
                                  color: selected
                                      ? AppColors.onSecondary
                                      : AppColors.primary,
                                ),
                                onSelected: (_) => setState(() {
                                  _categoryController.text = cat;
                                }),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _categoryController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: l10n.categoryHint,
                              prefixIcon: const Icon(Icons.category_rounded),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? l10n.requiredFieldError
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Text(
                            l10n.billPhotoUrlLabel,
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _billUrlController,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              hintText: 'https://...',
                              prefixIcon: Icon(Icons.link_rounded),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXl),
                          ElevatedButton.icon(
                            onPressed: _saving ? null : _submit,
                            icon: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: AppColors.onSecondary,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_rounded),
                            label: Text(l10n.saveExpenseButton),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
