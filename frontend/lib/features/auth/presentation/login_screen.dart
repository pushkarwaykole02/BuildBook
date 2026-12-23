import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buildbook_app_bar.dart';
import '../../../core/widgets/cold_start_banner.dart';
import '../../../core/widgets/tactile_card.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _pinController = TextEditingController();
  bool _obscurePin = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(authControllerProvider.notifier)
        .login(
          identifier: _identifierController.text,
          pin: _pinController.text,
        );
  }

  String? _localizedError(AppLocalizations l10n, AuthState authState) {
    final code = authState.errorCode;
    if (code == null) return null;
    switch (code) {
      case 'INVALID_CREDENTIALS':
        return l10n.invalidCredentialsError;
      case 'NETWORK_ERROR':
        return l10n.networkError;
      case 'TOKEN_EXPIRED':
        return l10n.sessionExpired;
      default:
        return authState.errorMessage ?? l10n.somethingWentWrong;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);
    final errorText = _localizedError(l10n, authState);

    return Scaffold(
      body: Column(
        children: [
          BuildBookHeader(
            title: l10n.appName,
            subtitle: l10n.appTagline,
            showSettingsButton: true,
          ),
          const ColdStartBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.gutterMd),
                  TactileCard(
                    borderRadius: AppRadius.xl,
                    padding: const EdgeInsets.all(AppSpacing.gutterXl),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: AppRadius.mdAll,
                                ),
                                child: const Icon(
                                  Icons.lock_person_rounded,
                                  color: AppColors.onPrimaryContainer,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.gutterMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.loginTitle,
                                      style: AppTypography.headlineLg,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.loginSubtitle,
                                      style: AppTypography.bodyMd,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.gutterXl),
                          Text(
                            l10n.phoneOrUsername,
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _identifierController,
                            textInputAction: TextInputAction.next,
                            style: AppTypography.bodyLg,
                            decoration: InputDecoration(
                              hintText: l10n.phoneOrUsernameHint,
                              prefixIcon: const Icon(
                                Icons.person_outline_rounded,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return l10n.invalidIdentifierError;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Text(l10n.pinLabel, style: AppTypography.titleMd),
                          const SizedBox(height: AppSpacing.gutterSm),
                          TextFormField(
                            controller: _pinController,
                            obscureText: _obscurePin,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            style: AppTypography.headlineMd.copyWith(
                              letterSpacing: 6,
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.pinHint,
                              prefixIcon: const Icon(Icons.pin_outlined),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() => _obscurePin = !_obscurePin);
                                },
                                icon: Icon(
                                  _obscurePin
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded,
                                ),
                              ),
                            ),
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) {
                              final trimmed = v?.trim() ?? '';
                              if (!RegExp(r'^\d{4,6}$').hasMatch(trimmed)) {
                                return l10n.invalidPinError;
                              }
                              return null;
                            },
                          ),
                          if (errorText != null) ...[
                            const SizedBox(height: AppSpacing.gutterLg),
                            Container(
                              padding: const EdgeInsets.all(
                                AppSpacing.gutterMd,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.errorContainer,
                                borderRadius: AppRadius.mdAll,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.onErrorContainer,
                                  ),
                                  const SizedBox(width: AppSpacing.gutterSm),
                                  Expanded(
                                    child: Text(
                                      errorText,
                                      style: AppTypography.labelLg.copyWith(
                                        color: AppColors.onErrorContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.gutterXl),
                          ElevatedButton(
                            onPressed: authState.isSubmitting ? null : _submit,
                            child: authState.isSubmitting
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: AppColors.onSecondary,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterMd,
                                      ),
                                      Text(l10n.loggingIn),
                                    ],
                                  )
                                : Text(l10n.loginButton),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
