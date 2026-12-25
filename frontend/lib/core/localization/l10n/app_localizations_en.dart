// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BuildBook';

  @override
  String get appTagline => 'Site, Worker & Profit Tracker';

  @override
  String get navHome => 'Home';

  @override
  String get navSites => 'Sites';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get navReport => 'Report';

  @override
  String get navWorkers => 'Workers';

  @override
  String get navSettings => 'Settings';

  @override
  String get wakingServerMessage => 'Waking up server, please wait...';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get confirmDeleteTitle => 'Confirm Delete';

  @override
  String get loading => 'Loading...';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get networkError =>
      'Unable to reach server. Check your internet connection.';

  @override
  String get sessionExpired => 'Session expired. Please log in again.';

  @override
  String get loginTitle => 'Owner Login';

  @override
  String get loginSubtitle =>
      'Enter your phone number or username and 4–6 digit PIN';

  @override
  String get phoneOrUsername => 'Phone Number or Username';

  @override
  String get phoneOrUsernameHint => 'e.g. 9876543210 or owner';

  @override
  String get pinLabel => '4–6 Digit PIN';

  @override
  String get pinHint => 'Enter PIN';

  @override
  String get loginButton => 'Login';

  @override
  String get loggingIn => 'Logging in...';

  @override
  String get invalidIdentifierError =>
      'Please enter your phone number or username';

  @override
  String get invalidPinError => 'PIN must be 4 to 6 digits';

  @override
  String get invalidCredentialsError => 'Wrong phone/username or PIN';

  @override
  String get thisMonthProfit => 'This Month\'s Profit';

  @override
  String get viewReport => 'Report';

  @override
  String get workersWorkingToday => 'Workers Working Today';

  @override
  String get pendingFromClients => 'Pending from Clients';

  @override
  String get owedToWorkers => 'Owed to Workers';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get addExpense => 'Add Expense';

  @override
  String acrossSites(int count) {
    return '$count Sites';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageMarathi => 'मराठी (Marathi)';

  @override
  String get changePinTitle => 'Change PIN';

  @override
  String get currentPin => 'Current PIN';

  @override
  String get newPin => 'New PIN (4–6 digits)';

  @override
  String get confirmNewPin => 'Confirm New PIN';

  @override
  String get pinMismatchError => 'New PINs do not match';

  @override
  String get updatePinButton => 'Update PIN';

  @override
  String get pinUpdatedSuccess => 'PIN updated successfully';

  @override
  String get serverSectionTitle => 'Server Connection';

  @override
  String get serverUrlLabel => 'API Server URL';

  @override
  String get logoutButton => 'Logout';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to log out?';

  @override
  String ownerGreeting(String name) {
    return 'Welcome, $name';
  }

  @override
  String get sitesTitle => 'Active Sites';

  @override
  String ongoingProjectsCount(int count) {
    return '$count ongoing renovation projects';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterOngoing => 'Ongoing';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get searchSitesHint => 'Search client or address...';

  @override
  String get addSiteButton => 'Add Site';

  @override
  String get editSiteTitle => 'Edit Site';

  @override
  String get newSiteTitle => 'Add New Site';

  @override
  String get noSitesTitle => 'No sites added yet';

  @override
  String get noSitesSubtitle =>
      'Tap \'Add Site\' to add your first renovation job';

  @override
  String get contractLabel => 'Contract';

  @override
  String get receivedLabel => 'Received';

  @override
  String get balanceLabel => 'Balance';

  @override
  String get viewPaymentsAndExpenses => 'View payments & expenses';

  @override
  String get statusOngoing => 'Ongoing';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get clientNameLabel => 'Client Name';

  @override
  String get clientNameHint => 'e.g. Suresh Kulkarni';

  @override
  String get clientPhoneLabel => 'Client Phone';

  @override
  String get clientPhoneHint => 'e.g. 9822011223';

  @override
  String get siteAddressLabel => 'Site Address';

  @override
  String get siteAddressHint => 'e.g. Flat 302, Kothrud, Pune';

  @override
  String get contractAmountLabel => 'Contract Amount (₹)';

  @override
  String get contractAmountHint => 'e.g. 450000';

  @override
  String get startDateLabel => 'Start Date';

  @override
  String get endDateLabel => 'End Date (Optional)';

  @override
  String get selectDate => 'Select Date';

  @override
  String get clearDate => 'Clear';

  @override
  String get siteStatusLabel => 'Site Status';

  @override
  String get requiredFieldError => 'This field is required';

  @override
  String get invalidAmountError => 'Enter a valid amount';

  @override
  String get siteSavedSuccess => 'Site saved successfully';

  @override
  String get siteDeletedSuccess => 'Site deleted';

  @override
  String get deleteSiteConfirm =>
      'Delete this site and all its payments, attendance, and expenses?';

  @override
  String get siteProfitLabel => 'Site Profit (Received - Expenses)';

  @override
  String get expectedProfitLabel => 'Expected Profit (Contract - Expenses)';

  @override
  String get profitBadge => 'Profit';

  @override
  String get lossBadge => 'Loss';

  @override
  String get totalExpensesLabel => 'Total Expenses';

  @override
  String get wagesLabel => 'Wages';

  @override
  String get materialsLabel => 'Materials';

  @override
  String get clientPaymentsHistory => 'Client Payments History';

  @override
  String get addClientPayment => '+ Add Payment';

  @override
  String get newClientPaymentTitle => 'Add Client Payment';

  @override
  String get editClientPaymentTitle => 'Edit Client Payment';

  @override
  String get noClientPayments => 'No client payments recorded yet';

  @override
  String get paymentAmountLabel => 'Amount Received (₹)';

  @override
  String get paymentDateLabel => 'Payment Date';

  @override
  String get paymentModeLabel => 'Payment Mode';

  @override
  String get modeCash => 'Cash';

  @override
  String get modeUpi => 'UPI';

  @override
  String get modeCheque => 'Cheque';

  @override
  String get noteLabel => 'Note (Optional)';

  @override
  String get noteHint => 'e.g. Tile work installment';

  @override
  String get clientPaymentSavedSuccess => 'Payment recorded';

  @override
  String get clientPaymentDeletedSuccess => 'Payment deleted';

  @override
  String get deletePaymentConfirm => 'Delete this payment entry?';

  @override
  String workersAssignedTitle(int count) {
    return 'Workers Assigned ($count)';
  }

  @override
  String get markAttendanceLink => 'Mark Attendance';

  @override
  String get noWorkersAssigned => 'No workers marked on this site yet';

  @override
  String daysWorkedCount(String days) {
    return '$days days';
  }

  @override
  String get materialExpensesTitle => 'Material Expenses';

  @override
  String get addExpenseLink => '+ Add Expense';

  @override
  String get noExpensesOnSite => 'No material expenses recorded yet';

  @override
  String get workersTitle => 'Workers';

  @override
  String activeWorkersCount(int count) {
    return '$count active workers';
  }

  @override
  String get searchWorkersHint => 'Search worker name, role or phone...';

  @override
  String get filterActive => 'Active';

  @override
  String get filterInactive => 'Inactive';

  @override
  String get addWorkerButton => 'Add Worker';

  @override
  String get newWorkerTitle => 'Add New Worker';

  @override
  String get editWorkerTitle => 'Edit Worker';

  @override
  String get noWorkersTitle => 'No workers added yet';

  @override
  String get noWorkersSubtitle =>
      'Tap \'Add Worker\' to add masons, helpers, and tradesmen';

  @override
  String get workerNameLabel => 'Worker Name';

  @override
  String get workerNameHint => 'e.g. Raju Mistri';

  @override
  String get workerPhoneLabel => 'Phone Number';

  @override
  String get workerPhoneHint => 'e.g. 9811001101';

  @override
  String get workerRoleLabel => 'Role / Trade';

  @override
  String get workerRoleHint => 'e.g. Mason';

  @override
  String get roleMason => 'Mason';

  @override
  String get roleHelper => 'Helper';

  @override
  String get roleCarpenter => 'Carpenter';

  @override
  String get rolePainter => 'Painter';

  @override
  String get roleElectrician => 'Electrician';

  @override
  String get rolePlumber => 'Plumber';

  @override
  String get dailyWageLabel => 'Daily Wage (₹)';

  @override
  String get dailyWageHint => 'e.g. 850';

  @override
  String get workerActiveLabel => 'Currently Active';

  @override
  String get workerSavedSuccess => 'Worker saved successfully';

  @override
  String get workerDeletedSuccess => 'Worker deleted';

  @override
  String get deleteWorkerConfirm =>
      'Delete this worker and all their attendance and payment records?';

  @override
  String get perDaySuffix => '/day';

  @override
  String get remainingToPay => 'Remaining Amount to Pay';

  @override
  String get advanceGivenLabel => 'Advance Given';

  @override
  String get dailyWageShort => 'Daily Wage';

  @override
  String get daysWorkedLabel => 'Days Worked';

  @override
  String get daysAbsentLabel => 'Days Absent';

  @override
  String get wagePaymentSummary => 'Wage & Payment Summary';

  @override
  String get totalEarnedLabel => 'Total Earned';

  @override
  String get totalPaidLabel => 'Total Paid';

  @override
  String get callWorker => 'Call Worker';

  @override
  String get recordPay => 'Record Pay';

  @override
  String get monthEndSettlement => 'Month-End Settlement';

  @override
  String get recentAttendanceTitle => 'Recent Attendance';

  @override
  String get noAttendanceHistory => 'No attendance marked yet';

  @override
  String get dailyAttendanceTitle => 'Daily Attendance';

  @override
  String todayAttendanceSummary(int present, int halfDay) {
    return 'Marked: $present Present, $halfDay Half-day';
  }

  @override
  String get statusPresent => 'Present';

  @override
  String get statusHalfDay => 'Half-day';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get fullDayAddButton => 'Full day +1';

  @override
  String get halfDayAddButton => 'Half day +0.5';

  @override
  String dayValueTotal(String days) {
    return '$days day';
  }

  @override
  String get dayValueTapHint => 'Tap buttons to add';

  @override
  String todayAttendanceDaysSummary(int workers, String days) {
    return 'Working: $workers • Total: $days day';
  }

  @override
  String get markAllPresent => 'Mark All Present';

  @override
  String get saveAttendance => 'Save Attendance';

  @override
  String attendanceSavedSuccess(int count) {
    return 'Attendance saved ($count workers)';
  }

  @override
  String siteWorkersCount(int count) {
    return '$count Workers';
  }

  @override
  String get selectSiteForWorker => 'Select Site';

  @override
  String get unassignedWorkersTitle => 'Assign to a Site';

  @override
  String get needSitesAndWorkers =>
      'Add at least one ongoing site and one active worker first to mark attendance.';

  @override
  String get changeSite => 'Site';

  @override
  String get payNow => 'Pay Now';

  @override
  String get recordPayTitle => 'Record Payment';

  @override
  String get editWorkerPaymentTitle => 'Edit Worker Payment';

  @override
  String get paymentAmountGiveLabel => 'Amount Paid (₹)';

  @override
  String get paymentTypeLabel => 'Payment Type';

  @override
  String get typeAdvance => 'Advance';

  @override
  String get typeSalary => 'Salary';

  @override
  String get typeBonus => 'Bonus';

  @override
  String get optionalSiteLabel => 'Site (Optional)';

  @override
  String get noSiteSelected => 'None / General';

  @override
  String get workerPaymentNoteHint => 'e.g. Weekly kharchi or April salary';

  @override
  String get workerPaymentSavedSuccess => 'Payment saved';

  @override
  String get workerPaymentDeletedSuccess => 'Payment deleted';

  @override
  String get deleteWorkerPaymentConfirm => 'Delete this worker payment entry?';

  @override
  String get paymentHistoryTitle => 'Payment History';

  @override
  String get noWorkerPayments => 'No payments recorded yet';

  @override
  String get viewSettlementButton => 'Month-End Settlement';

  @override
  String get settlementTitle => 'Month-End Settlement';

  @override
  String get previousMonth => 'Previous Month';

  @override
  String get nextMonth => 'Next Month';

  @override
  String presentHalfSummary(int present, int half) {
    return '$present Full, $half Half-day';
  }

  @override
  String get absentDatesLabel => 'Absent Dates';

  @override
  String get noAbsentDays => 'No absent days in this month';

  @override
  String get advanceCarriedForward => 'Advance Carried Forward';

  @override
  String get previousUnpaidBalance => 'Previous Month Balance';

  @override
  String get advancesTakenTitle => 'Advances Taken';

  @override
  String get otherPaymentsTitle => 'Salary & Bonus Paid';

  @override
  String get noAdvancesInMonth => 'No advances taken in this month';

  @override
  String get totalTakenLabel => 'Total Taken';

  @override
  String get salaryToPayToday => 'Salary to Pay Today';

  @override
  String get paySalaryNow => 'Pay Full Salary Now';

  @override
  String get settledZeroLabel => 'Settled — Balance is ₹0';

  @override
  String get shareStatementButton => 'Share Statement';

  @override
  String get sharePdfOption => 'Share PDF Statement';

  @override
  String get shareTextOption => 'Share WhatsApp / Text';

  @override
  String get statementHeading => 'Monthly Wage Statement';

  @override
  String get addExpenseSubtitle => 'Record material or hardware bill';

  @override
  String get editExpenseTitle => 'Edit Expense';

  @override
  String get itemNameLabel => 'Item Name';

  @override
  String get itemNameHint => 'e.g. Cement, Sand, Paint';

  @override
  String get expenseAmountLabel => 'Amount (₹)';

  @override
  String get siteLabel => 'Site';

  @override
  String get dateLabel => 'Date';

  @override
  String get shopNameLabel => 'Shop Name';

  @override
  String get shopNameHint => 'e.g. Mahalaxmi Traders';

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryHint => 'e.g. Cement & Sand';

  @override
  String get billPhotoUrlLabel => 'Bill Photo URL (Optional)';

  @override
  String get saveExpenseButton => 'Save Expense';

  @override
  String get expenseSavedSuccess => 'Expense saved';

  @override
  String get expenseDeletedSuccess => 'Expense deleted';

  @override
  String get deleteExpenseConfirm => 'Delete this expense entry?';

  @override
  String get needSiteForExpense =>
      'Please add a site first before recording an expense.';

  @override
  String get profitReportTitle => 'Profit Report';

  @override
  String get profitReportSubtitle => 'Received minus all expenses';

  @override
  String get overallNetProfit => 'Overall Net Profit';

  @override
  String get totalReceivedLabel => 'Total Received';

  @override
  String get allTimeFilter => 'All Time';

  @override
  String get thisMonthFilter => 'This Month';

  @override
  String get profitBySiteTitle => 'Profit by Site';

  @override
  String get netMarginLabel => 'Net Margin';

  @override
  String get perSiteBreakdownTitle => 'Per-Site Breakdown';

  @override
  String get spentLabel => 'Spent';

  @override
  String get noProfitDataTitle => 'No sites in report yet';

  @override
  String get noProfitDataSubtitle =>
      'Add sites, client payments, attendance, and expenses to see profit.';
}
