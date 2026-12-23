import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:buildbook/app.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import 'package:buildbook/core/localization/locale_provider.dart';
import 'package:buildbook/core/network/dio_client.dart';
import 'package:buildbook/core/utils/indian_currency.dart';
import 'package:buildbook/features/reports/domain/profit_report_model.dart';
import 'package:buildbook/features/reports/presentation/reports_providers.dart';
import 'package:buildbook/features/reports/presentation/reports_screen.dart';
import 'package:buildbook/features/sites/domain/site_models.dart';
import 'package:buildbook/features/sites/presentation/sites_providers.dart';
import 'package:buildbook/features/sites/presentation/sites_screen.dart';
import 'package:buildbook/features/workers/domain/worker_models.dart';

class _InMemoryTokenStorage implements TokenStorage {
  String? _token;

  @override
  Future<void> deleteToken() async => _token = null;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async => _token = token;
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  test('formats paise in Indian currency style', () {
    expect(formatIndianRupees(14250000), '₹1,42,500');
    expect(formatIndianRupees(50000000), '₹5,00,000');
    expect(formatIndianRupees(-150000), '-₹1,500');
    expect(formatIndianRupees(27750), '₹277.50');
    expect(formatIndianRupees(0), '₹0');
  });

  testWidgets(
    'BuildBook renders login screen and switches EN/HI/MR while keeping app name BuildBook',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(_InMemoryTokenStorage()),
          ],
          child: const BuildBookApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BuildBook'), findsOneWidget);
      expect(find.text('Owner Login'), findsOneWidget);

      // Switch to Hindi
      await tester.tap(find.text('हिं'));
      await tester.pumpAndSettle();
      expect(find.text('BuildBook'), findsOneWidget);
      expect(find.text('मालिक लॉग इन'), findsOneWidget);

      // Switch to Marathi
      await tester.tap(find.text('म'));
      await tester.pumpAndSettle();
      expect(find.text('BuildBook'), findsOneWidget);
      expect(find.text('मालक लॉग इन'), findsOneWidget);
    },
  );

  test('SiteSummaryModel parses API JSON accurately', () {
    final summary = SiteSummaryModel.fromJson({
      'site': {
        'id': 1,
        'clientName': 'Suresh Kulkarni',
        'clientPhone': '9822011223',
        'address': 'Kothrud, Pune',
        'contractAmountPaise': 45000000,
        'startDate': '2026-11-24',
        'endDate': null,
        'status': 'ONGOING',
      },
      'contractAmountPaise': 45000000,
      'receivedPaise': 27500000,
      'balancePaise': 17500000,
      'totalMaterialExpensesPaise': 6490000,
      'totalWagesPaise': 1250000,
      'actualProfitPaise': 19760000,
      'expectedProfitPaise': 37260000,
      'workersAssignedCount': 3,
      'workersAssigned': [],
      'clientPayments': [
        {
          'id': 1,
          'siteId': 1,
          'amountPaise': 15000000,
          'date': '2026-11-25',
          'mode': 'UPI',
          'note': 'Booking advance',
        },
      ],
      'expenses': [],
    });

    expect(summary.site.clientName, 'Suresh Kulkarni');
    expect(summary.balancePaise, 17500000);
    expect(summary.totalOutflowPaise, 7740000);
    expect(summary.clientPayments.single.mode, 'UPI');
  });

  test('WorkerDetailModel parses advance-given state accurately', () {
    final detail = WorkerDetailModel.fromJson({
      'id': 2,
      'name': 'Mahesh Sutar',
      'phone': '9811001103',
      'role': 'Carpenter',
      'dailyWagePaise': 95000,
      'isActive': true,
      'presentDays': 4,
      'halfDays': 1,
      'absentDays': 1,
      'totalDaysWorked': 4.5,
      'totalEarnedPaise': 427500,
      'totalPaidPaise': 600000,
      'remainingPaise': -172500,
      'isAdvanceGiven': true,
      'salaryToPayPaise': 0,
      'advanceGivenPaise': 172500,
      'payments': [],
      'recentAttendance': [
        {
          'id': 11,
          'workerId': 2,
          'siteId': 1,
          'siteName': 'Sharma Villa',
          'date': '2026-12-18',
          'status': 'PRESENT',
        },
      ],
    });

    expect(detail.worker.isAdvanceGiven, true);
    expect(detail.worker.advanceGivenPaise, 172500);
    expect(detail.recentAttendance.single.siteName, 'Sharma Villa');
  });

  test('WorkerStatementModel parses settlement JSON accurately', () {
    final statement = WorkerStatementModel.fromJson({
      'worker': {
        'id': 1,
        'name': 'Raju Mistri',
        'phone': '9811001101',
        'role': 'Mason',
        'dailyWagePaise': 85000,
        'isActive': true,
      },
      'month': '2026-12',
      'presentDays': 20,
      'halfDays': 2,
      'absentDays': 1,
      'totalDaysWorked': 21,
      'absentDates': ['2026-12-10'],
      'openingBalancePaise': -100000,
      'carryForwardAdvancePaise': 100000,
      'previousUnpaidPaise': 0,
      'earnedPaise': 1785000,
      'totalAdvancesPaise': 300000,
      'totalSalaryPaise': 0,
      'totalBonusPaise': 0,
      'totalPaidPaise': 300000,
      'advances': [
        {
          'id': 5,
          'workerId': 1,
          'siteId': 1,
          'siteName': 'Sharma Villa',
          'amountPaise': 300000,
          'date': '2026-12-08',
          'type': 'ADVANCE',
          'mode': 'CASH',
          'note': 'Weekly kharchi',
        },
      ],
      'payments': [
        {
          'id': 5,
          'workerId': 1,
          'siteId': 1,
          'siteName': 'Sharma Villa',
          'amountPaise': 300000,
          'date': '2026-12-08',
          'type': 'ADVANCE',
          'mode': 'CASH',
          'note': 'Weekly kharchi',
        },
      ],
      'remainingPaise': 1385000,
      'isAdvanceGiven': false,
      'salaryToPayPaise': 1385000,
      'advanceGivenPaise': 0,
    });

    expect(statement.carryForwardAdvancePaise, 100000);
    expect(statement.absentDates, ['2026-12-10']);
    expect(statement.salaryToPayPaise, 1385000);
    expect(statement.advances.single.note, 'Weekly kharchi');
  });

  test('ProfitReportModel parses per-site breakdown and margin', () {
    final report = ProfitReportModel.fromJson({
      'from': '2026-12-01',
      'to': '2026-12-31',
      'totalContractPaise': 100000000,
      'totalReceivedPaise': 50000000,
      'totalWagesPaise': 10000000,
      'totalExpensesPaise': 15000000,
      'overallActualProfitPaise': 25000000,
      'overallExpectedProfitPaise': 75000000,
      'sites': [
        {
          'siteId': 1,
          'clientName': 'Sharma Villa',
          'address': 'Kothrud',
          'status': 'ONGOING',
          'contractAmountPaise': 100000000,
          'receivedPaise': 50000000,
          'wagesPaise': 10000000,
          'expensesPaise': 15000000,
          'actualProfitPaise': 25000000,
          'expectedProfitPaise': 75000000,
          'balancePaise': 50000000,
        },
      ],
    });

    expect(report.totalOutflowPaise, 25000000);
    expect(report.marginPercent, 50.0);
    expect(report.sites.single.totalSpentPaise, 25000000);
  });

  testWidgets('SitesScreen and ReportsScreen in IndexedStack have unique FAB heroTags',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          sitesListProvider.overrideWith((ref) async => const []),
          profitReportProvider.overrideWith(
            (ref) async => const ProfitReportModel(
              totalContractPaise: 0,
              totalReceivedPaise: 0,
              totalWagesPaise: 0,
              totalExpensesPaise: 0,
              overallActualProfitPaise: 0,
              overallExpectedProfitPaise: 0,
              sites: [],
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: LocaleNotifier.supportedLocales,
          home: Scaffold(
            body: IndexedStack(
              index: 0,
              children: const [
                SitesScreen(),
                ReportsScreen(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
