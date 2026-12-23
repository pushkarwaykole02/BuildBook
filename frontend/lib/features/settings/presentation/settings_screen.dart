import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/config/api_config.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/tactile_card.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _pinFormKey = GlobalKey<FormState>();
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  late final TextEditingController _serverUrlController;

  bool _changingPin = false;

  @override
  void initState() {
    super.initState();
    _serverUrlController = TextEditingController(
      text: ref.read(apiBaseUrlProvider),
    );
  }

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    _serverUrlController.dispose();
    super.dispose();
  }

  Future<void> _updatePin() async {
    if (!_pinFormKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _changingPin = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .changePin(
            currentPin: _currentPinController.text,
            newPin: _newPinController.text,
          );
      _currentPinController.clear();
      _newPinController.clear();
      _confirmPinController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(l10n.pinUpdatedSuccess),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _changingPin = false);
    }
  }

  Future<void> _confirmLogout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.logoutButton,
      message: l10n.logoutConfirmMessage,
      confirmLabel: l10n.logoutButton,
    );
    if (confirmed) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider).languageCode;
    final authState = ref.watch(authControllerProvider);
    final isLoggedIn = authState.status == AuthStatus.authenticated;

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.settingsTitle,
            subtitle: authState.user?.name,
            showBackButton: true,
            showSettingsButton: false,
          ),
          const ColdStartBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Language Section
                  TactileCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.languageSectionTitle,
                          style: AppTypography.titleLg,
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        _LanguageOptionTile(
                          label: l10n.languageEnglish,
                          code: 'en',
                          selected: currentLocale == 'en',
                          onTap: () => ref
                              .read(localeProvider.notifier)
                              .setLocale(const Locale('en')),
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        _LanguageOptionTile(
                          label: l10n.languageHindi,
                          code: 'hi',
                          selected: currentLocale == 'hi',
                          onTap: () => ref
                              .read(localeProvider.notifier)
                              .setLocale(const Locale('hi')),
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        _LanguageOptionTile(
                          label: l10n.languageMarathi,
                          code: 'mr',
                          selected: currentLocale == 'mr',
                          onTap: () => ref
                              .read(localeProvider.notifier)
                              .setLocale(const Locale('mr')),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutterLg),

                  // Server URL Config (handy for switching local <-> Render)
                  TactileCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.serverSectionTitle,
                          style: AppTypography.titleLg,
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        TextField(
                          controller: _serverUrlController,
                          style: AppTypography.bodyMd,
                          decoration: InputDecoration(
                            labelText: l10n.serverUrlLabel,
                            prefixIcon: const Icon(Icons.dns_rounded),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await ref
                                      .read(apiBaseUrlProvider.notifier)
                                      .resetToDefault();
                                  _serverUrlController.text = ref.read(
                                    apiBaseUrlProvider,
                                  );
                                },
                                child: Text(l10n.cancel),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                ),
                                onPressed: () async {
                                  final text = _serverUrlController.text.trim();
                                  if (text.isEmpty) return;
                                  await ref
                                      .read(apiBaseUrlProvider.notifier)
                                      .setUrl(text);
                                  _serverUrlController.text = ref.read(
                                    apiBaseUrlProvider,
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ref.read(apiBaseUrlProvider),
                                      ),
                                    ),
                                  );
                                },
                                child: Text(l10n.save),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (isLoggedIn) ...[
                    const SizedBox(height: AppSpacing.gutterLg),
                    // Change PIN
                    TactileCard(
                      child: Form(
                        key: _pinFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.changePinTitle,
                              style: AppTypography.titleLg,
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            TextFormField(
                              controller: _currentPinController,
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: InputDecoration(
                                labelText: l10n.currentPin,
                              ),
                              validator: (v) =>
                                  RegExp(r'^\d{4,6}$').hasMatch(v?.trim() ?? '')
                                  ? null
                                  : l10n.invalidPinError,
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            TextFormField(
                              controller: _newPinController,
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: InputDecoration(
                                labelText: l10n.newPin,
                              ),
                              validator: (v) =>
                                  RegExp(r'^\d{4,6}$').hasMatch(v?.trim() ?? '')
                                  ? null
                                  : l10n.invalidPinError,
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            TextFormField(
                              controller: _confirmPinController,
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              decoration: InputDecoration(
                                labelText: l10n.confirmNewPin,
                              ),
                              validator: (v) {
                                if (v?.trim() !=
                                    _newPinController.text.trim()) {
                                  return l10n.pinMismatchError;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),
                            ElevatedButton(
                              onPressed: _changingPin ? null : _updatePin,
                              child: _changingPin
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppColors.onSecondary,
                                      ),
                                    )
                                  : Text(l10n.updatePinButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXl),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: AppColors.onError,
                      ),
                      onPressed: _confirmLogout,
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.logoutButton),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.gutterXl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primaryContainer.withValues(alpha: 0.08)
          : AppColors.surfaceContainerLow,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterMd,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(
              color: selected ? AppColors.secondary : AppColors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? AppColors.secondary : AppColors.outline,
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.titleMd.copyWith(
                    color: selected ? AppColors.primary : AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
