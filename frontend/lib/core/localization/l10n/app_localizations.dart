import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BuildBook'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Site, Worker & Profit Tracker'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSites.
  ///
  /// In en, this message translates to:
  /// **'Sites'**
  String get navSites;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @navReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navReport;

  /// No description provided for @navWorkers.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get navWorkers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @wakingServerMessage.
  ///
  /// In en, this message translates to:
  /// **'Waking up server, please wait...'**
  String get wakingServerMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDeleteTitle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach server. Check your internet connection.'**
  String get networkError;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner Login'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number or username and 4–6 digit PIN'**
  String get loginSubtitle;

  /// No description provided for @phoneOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Phone Number or Username'**
  String get phoneOrUsername;

  /// No description provided for @phoneOrUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 9876543210 or owner'**
  String get phoneOrUsernameHint;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'4–6 Digit PIN'**
  String get pinLabel;

  /// No description provided for @pinHint.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get pinHint;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in...'**
  String get loggingIn;

  /// No description provided for @invalidIdentifierError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number or username'**
  String get invalidIdentifierError;

  /// No description provided for @invalidPinError.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4 to 6 digits'**
  String get invalidPinError;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Wrong phone/username or PIN'**
  String get invalidCredentialsError;

  /// No description provided for @thisMonthProfit.
  ///
  /// In en, this message translates to:
  /// **'This Month\'s Profit'**
  String get thisMonthProfit;

  /// No description provided for @viewReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get viewReport;

  /// No description provided for @workersWorkingToday.
  ///
  /// In en, this message translates to:
  /// **'Workers Working Today'**
  String get workersWorkingToday;

  /// No description provided for @pendingFromClients.
  ///
  /// In en, this message translates to:
  /// **'Pending from Clients'**
  String get pendingFromClients;

  /// No description provided for @owedToWorkers.
  ///
  /// In en, this message translates to:
  /// **'Owed to Workers'**
  String get owedToWorkers;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @acrossSites.
  ///
  /// In en, this message translates to:
  /// **'{count} Sites'**
  String acrossSites(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @languageMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी (Marathi)'**
  String get languageMarathi;

  /// No description provided for @changePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePinTitle;

  /// No description provided for @currentPin.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get currentPin;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN (4–6 digits)'**
  String get newPin;

  /// No description provided for @confirmNewPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm New PIN'**
  String get confirmNewPin;

  /// No description provided for @pinMismatchError.
  ///
  /// In en, this message translates to:
  /// **'New PINs do not match'**
  String get pinMismatchError;

  /// No description provided for @updatePinButton.
  ///
  /// In en, this message translates to:
  /// **'Update PIN'**
  String get updatePinButton;

  /// No description provided for @pinUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN updated successfully'**
  String get pinUpdatedSuccess;

  /// No description provided for @serverSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Server Connection'**
  String get serverSectionTitle;

  /// No description provided for @serverUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'API Server URL'**
  String get serverUrlLabel;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmMessage;

  /// No description provided for @ownerGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String ownerGreeting(String name);

  /// No description provided for @sitesTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Sites'**
  String get sitesTitle;

  /// No description provided for @ongoingProjectsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ongoing renovation projects'**
  String ongoingProjectsCount(int count);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get filterOngoing;

  /// No description provided for @filterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// No description provided for @searchSitesHint.
  ///
  /// In en, this message translates to:
  /// **'Search client or address...'**
  String get searchSitesHint;

  /// No description provided for @addSiteButton.
  ///
  /// In en, this message translates to:
  /// **'Add Site'**
  String get addSiteButton;

  /// No description provided for @editSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Site'**
  String get editSiteTitle;

  /// No description provided for @newSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Site'**
  String get newSiteTitle;

  /// No description provided for @noSitesTitle.
  ///
  /// In en, this message translates to:
  /// **'No sites added yet'**
  String get noSitesTitle;

  /// No description provided for @noSitesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Add Site\' to add your first renovation job'**
  String get noSitesSubtitle;

  /// No description provided for @contractLabel.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get contractLabel;

  /// No description provided for @receivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receivedLabel;

  /// No description provided for @balanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balanceLabel;

  /// No description provided for @viewPaymentsAndExpenses.
  ///
  /// In en, this message translates to:
  /// **'View payments & expenses'**
  String get viewPaymentsAndExpenses;

  /// No description provided for @statusOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get statusOngoing;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @clientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Client Name'**
  String get clientNameLabel;

  /// No description provided for @clientNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Suresh Kulkarni'**
  String get clientNameHint;

  /// No description provided for @clientPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Client Phone'**
  String get clientPhoneLabel;

  /// No description provided for @clientPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 9822011223'**
  String get clientPhoneHint;

  /// No description provided for @siteAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Site Address'**
  String get siteAddressLabel;

  /// No description provided for @siteAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Flat 302, Kothrud, Pune'**
  String get siteAddressHint;

  /// No description provided for @contractAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Contract Amount (₹)'**
  String get contractAmountLabel;

  /// No description provided for @contractAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 450000'**
  String get contractAmountHint;

  /// No description provided for @startDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDateLabel;

  /// No description provided for @endDateLabel.
  ///
  /// In en, this message translates to:
  /// **'End Date (Optional)'**
  String get endDateLabel;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearDate;

  /// No description provided for @siteStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Site Status'**
  String get siteStatusLabel;

  /// No description provided for @requiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredFieldError;

  /// No description provided for @invalidAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get invalidAmountError;

  /// No description provided for @siteSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Site saved successfully'**
  String get siteSavedSuccess;

  /// No description provided for @siteDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Site deleted'**
  String get siteDeletedSuccess;

  /// No description provided for @deleteSiteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this site and all its payments, attendance, and expenses?'**
  String get deleteSiteConfirm;

  /// No description provided for @siteProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Site Profit (Received - Expenses)'**
  String get siteProfitLabel;

  /// No description provided for @expectedProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected Profit (Contract - Expenses)'**
  String get expectedProfitLabel;

  /// No description provided for @profitBadge.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profitBadge;

  /// No description provided for @lossBadge.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get lossBadge;

  /// No description provided for @totalExpensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpensesLabel;

  /// No description provided for @wagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Wages'**
  String get wagesLabel;

  /// No description provided for @materialsLabel.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materialsLabel;

  /// No description provided for @clientPaymentsHistory.
  ///
  /// In en, this message translates to:
  /// **'Client Payments History'**
  String get clientPaymentsHistory;

  /// No description provided for @addClientPayment.
  ///
  /// In en, this message translates to:
  /// **'+ Add Payment'**
  String get addClientPayment;

  /// No description provided for @newClientPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Client Payment'**
  String get newClientPaymentTitle;

  /// No description provided for @editClientPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Client Payment'**
  String get editClientPaymentTitle;

  /// No description provided for @noClientPayments.
  ///
  /// In en, this message translates to:
  /// **'No client payments recorded yet'**
  String get noClientPayments;

  /// No description provided for @paymentAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount Received (₹)'**
  String get paymentAmountLabel;

  /// No description provided for @paymentDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get paymentDateLabel;

  /// No description provided for @paymentModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get paymentModeLabel;

  /// No description provided for @modeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get modeCash;

  /// No description provided for @modeUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get modeUpi;

  /// No description provided for @modeCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get modeCheque;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get noteLabel;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tile work installment'**
  String get noteHint;

  /// No description provided for @clientPaymentSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get clientPaymentSavedSuccess;

  /// No description provided for @clientPaymentDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get clientPaymentDeletedSuccess;

  /// No description provided for @deletePaymentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment entry?'**
  String get deletePaymentConfirm;

  /// No description provided for @workersAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Workers Assigned ({count})'**
  String workersAssignedTitle(int count);

  /// No description provided for @markAttendanceLink.
  ///
  /// In en, this message translates to:
  /// **'Mark Attendance'**
  String get markAttendanceLink;

  /// No description provided for @noWorkersAssigned.
  ///
  /// In en, this message translates to:
  /// **'No workers marked on this site yet'**
  String get noWorkersAssigned;

  /// No description provided for @daysWorkedCount.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String daysWorkedCount(String days);

  /// No description provided for @materialExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Material Expenses'**
  String get materialExpensesTitle;

  /// No description provided for @addExpenseLink.
  ///
  /// In en, this message translates to:
  /// **'+ Add Expense'**
  String get addExpenseLink;

  /// No description provided for @noExpensesOnSite.
  ///
  /// In en, this message translates to:
  /// **'No material expenses recorded yet'**
  String get noExpensesOnSite;

  /// No description provided for @workersTitle.
  ///
  /// In en, this message translates to:
  /// **'Workers'**
  String get workersTitle;

  /// No description provided for @activeWorkersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active workers'**
  String activeWorkersCount(int count);

  /// No description provided for @searchWorkersHint.
  ///
  /// In en, this message translates to:
  /// **'Search worker name, role or phone...'**
  String get searchWorkersHint;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @filterInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get filterInactive;

  /// No description provided for @addWorkerButton.
  ///
  /// In en, this message translates to:
  /// **'Add Worker'**
  String get addWorkerButton;

  /// No description provided for @newWorkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Worker'**
  String get newWorkerTitle;

  /// No description provided for @editWorkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Worker'**
  String get editWorkerTitle;

  /// No description provided for @noWorkersTitle.
  ///
  /// In en, this message translates to:
  /// **'No workers added yet'**
  String get noWorkersTitle;

  /// No description provided for @noWorkersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Add Worker\' to add masons, helpers, and tradesmen'**
  String get noWorkersSubtitle;

  /// No description provided for @workerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Worker Name'**
  String get workerNameLabel;

  /// No description provided for @workerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Raju Mistri'**
  String get workerNameHint;

  /// No description provided for @workerPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get workerPhoneLabel;

  /// No description provided for @workerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 9811001101'**
  String get workerPhoneHint;

  /// No description provided for @workerRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role / Trade'**
  String get workerRoleLabel;

  /// No description provided for @workerRoleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mason'**
  String get workerRoleHint;

  /// No description provided for @roleMason.
  ///
  /// In en, this message translates to:
  /// **'Mason'**
  String get roleMason;

  /// No description provided for @roleHelper.
  ///
  /// In en, this message translates to:
  /// **'Helper'**
  String get roleHelper;

  /// No description provided for @roleCarpenter.
  ///
  /// In en, this message translates to:
  /// **'Carpenter'**
  String get roleCarpenter;

  /// No description provided for @rolePainter.
  ///
  /// In en, this message translates to:
  /// **'Painter'**
  String get rolePainter;

  /// No description provided for @roleElectrician.
  ///
  /// In en, this message translates to:
  /// **'Electrician'**
  String get roleElectrician;

  /// No description provided for @rolePlumber.
  ///
  /// In en, this message translates to:
  /// **'Plumber'**
  String get rolePlumber;

  /// No description provided for @dailyWageLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Wage (₹)'**
  String get dailyWageLabel;

  /// No description provided for @dailyWageHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 850'**
  String get dailyWageHint;

  /// No description provided for @workerActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Currently Active'**
  String get workerActiveLabel;

  /// No description provided for @workerSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Worker saved successfully'**
  String get workerSavedSuccess;

  /// No description provided for @workerDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Worker deleted'**
  String get workerDeletedSuccess;

  /// No description provided for @deleteWorkerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this worker and all their attendance and payment records?'**
  String get deleteWorkerConfirm;

  /// No description provided for @perDaySuffix.
  ///
  /// In en, this message translates to:
  /// **'/day'**
  String get perDaySuffix;

  /// No description provided for @remainingToPay.
  ///
  /// In en, this message translates to:
  /// **'Remaining Amount to Pay'**
  String get remainingToPay;

  /// No description provided for @advanceGivenLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance Given'**
  String get advanceGivenLabel;

  /// No description provided for @dailyWageShort.
  ///
  /// In en, this message translates to:
  /// **'Daily Wage'**
  String get dailyWageShort;

  /// No description provided for @daysWorkedLabel.
  ///
  /// In en, this message translates to:
  /// **'Days Worked'**
  String get daysWorkedLabel;

  /// No description provided for @daysAbsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Days Absent'**
  String get daysAbsentLabel;

  /// No description provided for @wagePaymentSummary.
  ///
  /// In en, this message translates to:
  /// **'Wage & Payment Summary'**
  String get wagePaymentSummary;

  /// No description provided for @totalEarnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Earned'**
  String get totalEarnedLabel;

  /// No description provided for @totalPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaidLabel;

  /// No description provided for @callWorker.
  ///
  /// In en, this message translates to:
  /// **'Call Worker'**
  String get callWorker;

  /// No description provided for @recordPay.
  ///
  /// In en, this message translates to:
  /// **'Record Pay'**
  String get recordPay;

  /// No description provided for @monthEndSettlement.
  ///
  /// In en, this message translates to:
  /// **'Month-End Settlement'**
  String get monthEndSettlement;

  /// No description provided for @recentAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent Attendance'**
  String get recentAttendanceTitle;

  /// No description provided for @noAttendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'No attendance marked yet'**
  String get noAttendanceHistory;

  /// No description provided for @dailyAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Attendance'**
  String get dailyAttendanceTitle;

  /// No description provided for @todayAttendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Marked: {present} Present, {halfDay} Half-day'**
  String todayAttendanceSummary(int present, int halfDay);

  /// No description provided for @statusPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get statusPresent;

  /// No description provided for @statusHalfDay.
  ///
  /// In en, this message translates to:
  /// **'Half-day'**
  String get statusHalfDay;

  /// No description provided for @statusAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get statusAbsent;

  /// No description provided for @fullDayAddButton.
  ///
  /// In en, this message translates to:
  /// **'Full day +1'**
  String get fullDayAddButton;

  /// No description provided for @halfDayAddButton.
  ///
  /// In en, this message translates to:
  /// **'Half day +0.5'**
  String get halfDayAddButton;

  /// No description provided for @dayValueTotal.
  ///
  /// In en, this message translates to:
  /// **'{days} day'**
  String dayValueTotal(String days);

  /// No description provided for @dayValueTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap buttons to add'**
  String get dayValueTapHint;

  /// No description provided for @todayAttendanceDaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Working: {workers} • Total: {days} day'**
  String todayAttendanceDaysSummary(int workers, String days);

  /// No description provided for @markAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Mark All Present'**
  String get markAllPresent;

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save Attendance'**
  String get saveAttendance;

  /// No description provided for @attendanceSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved ({count} workers)'**
  String attendanceSavedSuccess(int count);

  /// No description provided for @siteWorkersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Workers'**
  String siteWorkersCount(int count);

  /// No description provided for @selectSiteForWorker.
  ///
  /// In en, this message translates to:
  /// **'Select Site'**
  String get selectSiteForWorker;

  /// No description provided for @unassignedWorkersTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign to a Site'**
  String get unassignedWorkersTitle;

  /// No description provided for @needSitesAndWorkers.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ongoing site and one active worker first to mark attendance.'**
  String get needSitesAndWorkers;

  /// No description provided for @changeSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get changeSite;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @recordPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayTitle;

  /// No description provided for @editWorkerPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Worker Payment'**
  String get editWorkerPaymentTitle;

  /// No description provided for @paymentAmountGiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount Paid (₹)'**
  String get paymentAmountGiveLabel;

  /// No description provided for @paymentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Type'**
  String get paymentTypeLabel;

  /// No description provided for @typeAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get typeAdvance;

  /// No description provided for @typeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get typeSalary;

  /// No description provided for @typeBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get typeBonus;

  /// No description provided for @optionalSiteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site (Optional)'**
  String get optionalSiteLabel;

  /// No description provided for @noSiteSelected.
  ///
  /// In en, this message translates to:
  /// **'None / General'**
  String get noSiteSelected;

  /// No description provided for @workerPaymentNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Weekly kharchi or April salary'**
  String get workerPaymentNoteHint;

  /// No description provided for @workerPaymentSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get workerPaymentSavedSuccess;

  /// No description provided for @workerPaymentDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get workerPaymentDeletedSuccess;

  /// No description provided for @deleteWorkerPaymentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this worker payment entry?'**
  String get deleteWorkerPaymentConfirm;

  /// No description provided for @paymentHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get paymentHistoryTitle;

  /// No description provided for @noWorkerPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet'**
  String get noWorkerPayments;

  /// No description provided for @viewSettlementButton.
  ///
  /// In en, this message translates to:
  /// **'Month-End Settlement'**
  String get viewSettlementButton;

  /// No description provided for @settlementTitle.
  ///
  /// In en, this message translates to:
  /// **'Month-End Settlement'**
  String get settlementTitle;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous Month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next Month'**
  String get nextMonth;

  /// No description provided for @presentHalfSummary.
  ///
  /// In en, this message translates to:
  /// **'{present} Full, {half} Half-day'**
  String presentHalfSummary(int present, int half);

  /// No description provided for @absentDatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Absent Dates'**
  String get absentDatesLabel;

  /// No description provided for @noAbsentDays.
  ///
  /// In en, this message translates to:
  /// **'No absent days in this month'**
  String get noAbsentDays;

  /// No description provided for @advanceCarriedForward.
  ///
  /// In en, this message translates to:
  /// **'Advance Carried Forward'**
  String get advanceCarriedForward;

  /// No description provided for @previousUnpaidBalance.
  ///
  /// In en, this message translates to:
  /// **'Previous Month Balance'**
  String get previousUnpaidBalance;

  /// No description provided for @advancesTakenTitle.
  ///
  /// In en, this message translates to:
  /// **'Advances Taken'**
  String get advancesTakenTitle;

  /// No description provided for @otherPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Salary & Bonus Paid'**
  String get otherPaymentsTitle;

  /// No description provided for @noAdvancesInMonth.
  ///
  /// In en, this message translates to:
  /// **'No advances taken in this month'**
  String get noAdvancesInMonth;

  /// No description provided for @totalTakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Taken'**
  String get totalTakenLabel;

  /// No description provided for @salaryToPayToday.
  ///
  /// In en, this message translates to:
  /// **'Salary to Pay Today'**
  String get salaryToPayToday;

  /// No description provided for @paySalaryNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Full Salary Now'**
  String get paySalaryNow;

  /// No description provided for @settledZeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Settled — Balance is ₹0'**
  String get settledZeroLabel;

  /// No description provided for @shareStatementButton.
  ///
  /// In en, this message translates to:
  /// **'Share Statement'**
  String get shareStatementButton;

  /// No description provided for @sharePdfOption.
  ///
  /// In en, this message translates to:
  /// **'Share PDF Statement'**
  String get sharePdfOption;

  /// No description provided for @shareTextOption.
  ///
  /// In en, this message translates to:
  /// **'Share WhatsApp / Text'**
  String get shareTextOption;

  /// No description provided for @statementHeading.
  ///
  /// In en, this message translates to:
  /// **'Monthly Wage Statement'**
  String get statementHeading;

  /// No description provided for @addExpenseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record material or hardware bill'**
  String get addExpenseSubtitle;

  /// No description provided for @editExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpenseTitle;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemNameLabel;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cement, Sand, Paint'**
  String get itemNameHint;

  /// No description provided for @expenseAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get expenseAmountLabel;

  /// No description provided for @siteLabel.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get siteLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopNameLabel;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mahalaxmi Traders'**
  String get shopNameHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @categoryHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Cement & Sand'**
  String get categoryHint;

  /// No description provided for @billPhotoUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill Photo URL (Optional)'**
  String get billPhotoUrlLabel;

  /// No description provided for @saveExpenseButton.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get saveExpenseButton;

  /// No description provided for @expenseSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSavedSuccess;

  /// No description provided for @expenseDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeletedSuccess;

  /// No description provided for @deleteExpenseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense entry?'**
  String get deleteExpenseConfirm;

  /// No description provided for @needSiteForExpense.
  ///
  /// In en, this message translates to:
  /// **'Please add a site first before recording an expense.'**
  String get needSiteForExpense;

  /// No description provided for @profitReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Profit Report'**
  String get profitReportTitle;

  /// No description provided for @profitReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Received minus all expenses'**
  String get profitReportSubtitle;

  /// No description provided for @overallNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Overall Net Profit'**
  String get overallNetProfit;

  /// No description provided for @totalReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Received'**
  String get totalReceivedLabel;

  /// No description provided for @allTimeFilter.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get allTimeFilter;

  /// No description provided for @thisMonthFilter.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonthFilter;

  /// No description provided for @profitBySiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Profit by Site'**
  String get profitBySiteTitle;

  /// No description provided for @netMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Margin'**
  String get netMarginLabel;

  /// No description provided for @perSiteBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Per-Site Breakdown'**
  String get perSiteBreakdownTitle;

  /// No description provided for @spentLabel.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spentLabel;

  /// No description provided for @noProfitDataTitle.
  ///
  /// In en, this message translates to:
  /// **'No sites in report yet'**
  String get noProfitDataTitle;

  /// No description provided for @noProfitDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add sites, client payments, attendance, and expenses to see profit.'**
  String get noProfitDataSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
