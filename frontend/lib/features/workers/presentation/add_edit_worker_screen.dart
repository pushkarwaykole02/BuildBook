import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../data/workers_repository.dart';
import '../domain/worker_models.dart';
import 'workers_providers.dart';

class AddEditWorkerScreen extends ConsumerStatefulWidget {
  const AddEditWorkerScreen({super.key, this.existingWorker});

  final WorkerModel? existingWorker;

  @override
  ConsumerState<AddEditWorkerScreen> createState() =>
      _AddEditWorkerScreenState();
}

class _AddEditWorkerScreenState extends ConsumerState<AddEditWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _roleController;
  late final TextEditingController _wageController;

  late bool _isActive;
  bool _saving = false;

  bool get _isEditing => widget.existingWorker != null;

  static const _presetRoles = [
    'Mason',
    'Helper',
    'Carpenter',
    'Painter',
    'Electrician',
    'Plumber',
  ];

  @override
  void initState() {
    super.initState();
    final w = widget.existingWorker;
    _nameController = TextEditingController(text: w?.name ?? '');
    _phoneController = TextEditingController(text: w?.phone ?? '');
    _roleController = TextEditingController(text: w?.role ?? 'Mason');
    _wageController = TextEditingController(
      text: w != null ? (w.dailyWagePaise ~/ 100).toString() : '',
    );
    _isActive = w?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  String _localizedRoleLabel(AppLocalizations l10n, String role) {
    switch (role) {
      case 'Mason':
        return l10n.roleMason;
      case 'Helper':
        return l10n.roleHelper;
      case 'Carpenter':
        return l10n.roleCarpenter;
      case 'Painter':
        return l10n.rolePainter;
      case 'Electrician':
        return l10n.roleElectrician;
      case 'Plumber':
        return l10n.rolePlumber;
      default:
        return role;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final wageRupees = int.tryParse(_wageController.text.trim()) ?? 0;

    setState(() => _saving = true);
    try {
      final repo = ref.read(workersRepositoryProvider);
      if (_isEditing) {
        await repo.updateWorker(
          workerId: widget.existingWorker!.id,
          name: _nameController.text,
          phone: _phoneController.text,
          role: _roleController.text,
          dailyWagePaise: wageRupees * 100,
          isActive: _isActive,
        );
        ref.invalidate(workerDetailProvider(widget.existingWorker!.id));
      } else {
        await repo.createWorker(
          name: _nameController.text,
          phone: _phoneController.text,
          role: _roleController.text,
          dailyWagePaise: wageRupees * 100,
          isActive: _isActive,
        );
      }
      ref.invalidate(workersListProvider);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.workerSavedSuccess),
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

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: _isEditing ? l10n.editWorkerTitle : l10n.newWorkerTitle,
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
                      Text(l10n.workerNameLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l10n.workerNameHint,
                          prefixIcon: const Icon(Icons.person_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.requiredFieldError
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.workerPhoneLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l10n.workerPhoneHint,
                          prefixIcon: const Icon(Icons.phone_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().length < 6)
                            ? l10n.requiredFieldError
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.workerRoleLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterSm,
                        children: _presetRoles.map((role) {
                          final selected = _roleController.text.trim() == role;
                          return ChoiceChip(
                            label: Text(_localizedRoleLabel(l10n, role)),
                            selected: selected,
                            selectedColor: AppColors.secondary,
                            labelStyle: AppTypography.labelMd.copyWith(
                              color: selected
                                  ? AppColors.onSecondary
                                  : AppColors.primary,
                            ),
                            onSelected: (_) => setState(() {
                              _roleController.text = role;
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _roleController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: l10n.workerRoleHint,
                          prefixIcon: const Icon(Icons.handyman_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.requiredFieldError
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(l10n.dailyWageLabel, style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextFormField(
                        controller: _wageController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTypography.headlineMd,
                        decoration: InputDecoration(
                          hintText: l10n.dailyWageHint,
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
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.workerActiveLabel,
                          style: AppTypography.titleMd,
                        ),
                        activeThumbColor: AppColors.secondary,
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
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
