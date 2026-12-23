import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/widgets/state_views.dart';
import '../features/attendance/presentation/attendance_screen.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/expenses/presentation/add_edit_expense_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/sites/domain/site_models.dart';
import '../features/sites/presentation/add_client_payment_screen.dart';
import '../features/sites/presentation/add_edit_site_screen.dart';
import '../features/sites/presentation/site_detail_screen.dart';
import '../features/sites/presentation/sites_screen.dart';
import '../features/workers/domain/worker_models.dart';
import '../features/workers/presentation/add_edit_worker_screen.dart';
import '../features/workers/presentation/month_end_settlement_screen.dart';
import '../features/workers/presentation/record_pay_screen.dart';
import '../features/workers/presentation/worker_detail_screen.dart';
import '../features/workers/presentation/workers_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      if (authState.status == AuthStatus.initializing) {
        return location == '/splash' ? null : '/splash';
      }

      if (authState.status == AuthStatus.unauthenticated) {
        // Allow Settings while logged out so user can change language or server URL
        if (location == '/login' || location == '/settings') return null;
        return '/login';
      }

      // Authenticated
      if (location == '/login' || location == '/splash') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => const Scaffold(body: AppLoadingView()),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/workers', builder: (_, _) => const WorkersScreen()),
      GoRoute(
        path: '/workers/new',
        builder: (_, _) => const AddEditWorkerScreen(),
      ),
      GoRoute(
        path: '/workers/:id',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          return WorkerDetailScreen(workerId: id);
        },
      ),
      GoRoute(
        path: '/workers/:id/edit',
        builder: (_, state) {
          final worker = state.extra as WorkerModel?;
          return AddEditWorkerScreen(existingWorker: worker);
        },
      ),
      GoRoute(
        path: '/workers/:id/pay',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final extra = state.extra as RecordPayExtra?;
          return RecordPayScreen(workerId: id, extra: extra);
        },
      ),
      GoRoute(
        path: '/workers/:id/settlement',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          return MonthEndSettlementScreen(workerId: id);
        },
      ),
      GoRoute(
        path: '/expenses/new',
        builder: (_, state) {
          final extra = state.extra as AddEditExpenseExtra?;
          return AddEditExpenseScreen(extra: extra);
        },
      ),
      GoRoute(path: '/sites/new', builder: (_, _) => const AddEditSiteScreen()),
      GoRoute(
        path: '/sites/:id',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          return SiteDetailScreen(siteId: id);
        },
      ),
      GoRoute(
        path: '/sites/:id/edit',
        builder: (_, state) {
          final site = state.extra as SiteModel?;
          return AddEditSiteScreen(existingSite: site);
        },
      ),
      GoRoute(
        path: '/sites/:id/payment/new',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final site = state.extra as SiteModel?;
          return AddClientPaymentScreen(siteId: id, site: site);
        },
      ),
      GoRoute(
        path: '/sites/:id/payment/:paymentId/edit',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final extra =
              state.extra as ({SiteModel site, ClientPaymentModel payment})?;
          return AddClientPaymentScreen(
            siteId: id,
            site: extra?.site,
            existingPayment: extra?.payment,
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _BuildBookShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/sites', builder: (_, _) => const SitesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/attendance',
                builder: (_, _) => const AttendanceScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/report',
                builder: (_, _) => const ReportsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _BuildBookShell extends StatelessWidget {
  const _BuildBookShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentIndex = navigationShell.currentIndex;

    final items = [
      (icon: Icons.home_rounded, label: l10n.navHome),
      (icon: Icons.apartment_rounded, label: l10n.navSites),
      (icon: Icons.fact_check_rounded, label: l10n.navAttendance),
      (icon: Icons.bar_chart_rounded, label: l10n.navReport),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.3),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterSm,
            ),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final selected = index == currentIndex;
                return Expanded(
                  child: InkWell(
                    borderRadius: AppRadius.mdAll,
                    onTap: () => navigationShell.goBranch(
                      index,
                      initialLocation: index == currentIndex,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.gutterSm,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.secondary
                            : Colors.transparent,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 24,
                            color: selected
                                ? AppColors.onSecondary
                                : AppColors.onPrimaryContainer,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              color: selected
                                  ? AppColors.onSecondary
                                  : AppColors.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
