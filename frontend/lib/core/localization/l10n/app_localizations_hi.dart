// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'BuildBook';

  @override
  String get appTagline => 'साइट, कारीगर और मुनाफा हिसाब';

  @override
  String get navHome => 'होम';

  @override
  String get navSites => 'साइट्स';

  @override
  String get navAttendance => 'हाजिरी';

  @override
  String get navReport => 'रिपोर्ट';

  @override
  String get navWorkers => 'कारीगर';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get wakingServerMessage =>
      'सर्वर शुरू हो रहा है, कृपया प्रतीक्षा करें...';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get edit => 'बदलें';

  @override
  String get delete => 'हटाएं';

  @override
  String get confirmDeleteTitle => 'हटाने की पुष्टि करें';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हुई। कृपया फिर कोशिश करें।';

  @override
  String get networkError => 'सर्वर से संपर्क नहीं हो पा रहा। इंटरनेट जांचें।';

  @override
  String get sessionExpired => 'सत्र समाप्त हो गया। कृपया फिर लॉग इन करें।';

  @override
  String get loginTitle => 'मालिक लॉग इन';

  @override
  String get loginSubtitle =>
      'अपना फोन नंबर या यूज़रनेम और 4–6 अंकों का पिन डालें';

  @override
  String get phoneOrUsername => 'फोन नंबर या यूज़रनेम';

  @override
  String get phoneOrUsernameHint => 'जैसे 9876543210 या owner';

  @override
  String get pinLabel => '4–6 अंकों का पिन';

  @override
  String get pinHint => 'पिन डालें';

  @override
  String get loginButton => 'लॉग इन करें';

  @override
  String get loggingIn => 'लॉग इन हो रहा है...';

  @override
  String get invalidIdentifierError => 'कृपया फोन नंबर या यूज़रनेम डालें';

  @override
  String get invalidPinError => 'पिन 4 से 6 अंकों का होना चाहिए';

  @override
  String get invalidCredentialsError => 'गलत फोन/यूज़रनेम या पिन';

  @override
  String get thisMonthProfit => 'इस महीने का मुनाफा';

  @override
  String get viewReport => 'रिपोर्ट';

  @override
  String get workersWorkingToday => 'आज काम पर कारीगर';

  @override
  String get pendingFromClients => 'ग्राहकों से बकाया';

  @override
  String get owedToWorkers => 'कारीगरों को देना बाकी';

  @override
  String get quickActions => 'त्वरित कार्य';

  @override
  String get addExpense => 'खर्च जोड़ें';

  @override
  String acrossSites(int count) {
    return '$count साइट्स';
  }

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get languageSectionTitle => 'भाषा चुनें';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get changePinTitle => 'पिन बदलें';

  @override
  String get currentPin => 'मौजूदा पिन';

  @override
  String get newPin => 'नया पिन (4–6 अंक)';

  @override
  String get confirmNewPin => 'नया पिन दोबारा डालें';

  @override
  String get pinMismatchError => 'नया पिन मेल नहीं खा रहा';

  @override
  String get updatePinButton => 'पिन बदलें';

  @override
  String get pinUpdatedSuccess => 'पिन सफलतापूर्वक बदल गया';

  @override
  String get serverSectionTitle => 'सर्वर कनेक्शन';

  @override
  String get serverUrlLabel => 'API सर्वर URL';

  @override
  String get logoutButton => 'लॉग आउट';

  @override
  String get logoutConfirmMessage => 'क्या आप लॉग आउट करना चाहते हैं?';

  @override
  String ownerGreeting(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get sitesTitle => 'चालू साइट्स';

  @override
  String ongoingProjectsCount(int count) {
    return '$count चल रहे रिनोवेशन काम';
  }

  @override
  String get filterAll => 'सभी';

  @override
  String get filterOngoing => 'चालू';

  @override
  String get filterCompleted => 'पूर्ण';

  @override
  String get searchSitesHint => 'ग्राहक या पता खोजें...';

  @override
  String get addSiteButton => 'नई साइट';

  @override
  String get editSiteTitle => 'साइट बदलें';

  @override
  String get newSiteTitle => 'नई साइट जोड़ें';

  @override
  String get noSitesTitle => 'अभी कोई साइट नहीं है';

  @override
  String get noSitesSubtitle =>
      'अपना पहला रिनोवेशन काम जोड़ने के लिए \'नई साइट\' दबाएं';

  @override
  String get contractLabel => 'कुल ठेका';

  @override
  String get receivedLabel => 'प्राप्त राशि';

  @override
  String get balanceLabel => 'बाकी राशि';

  @override
  String get viewPaymentsAndExpenses => 'भुगतान और खर्चा देखें';

  @override
  String get statusOngoing => 'चालू';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get clientNameLabel => 'ग्राहक का नाम';

  @override
  String get clientNameHint => 'जैसे सुरेश कुलकर्णी';

  @override
  String get clientPhoneLabel => 'ग्राहक का फोन';

  @override
  String get clientPhoneHint => 'जैसे 9822011223';

  @override
  String get siteAddressLabel => 'साइट का पता';

  @override
  String get siteAddressHint => 'जैसे फ्लैट 302, कोथरूड, पुणे';

  @override
  String get contractAmountLabel => 'कुल ठेका राशि (₹)';

  @override
  String get contractAmountHint => 'जैसे 450000';

  @override
  String get startDateLabel => 'शुरू होने की तारीख';

  @override
  String get endDateLabel => 'समाप्ति तारीख (वैकल्पिक)';

  @override
  String get selectDate => 'तारीख चुनें';

  @override
  String get clearDate => 'हटाएं';

  @override
  String get siteStatusLabel => 'साइट की स्थिति';

  @override
  String get requiredFieldError => 'यह भरना ज़रूरी है';

  @override
  String get invalidAmountError => 'सही राशि डालें';

  @override
  String get siteSavedSuccess => 'साइट सेव हो गई';

  @override
  String get siteDeletedSuccess => 'साइट हटा दी गई';

  @override
  String get deleteSiteConfirm =>
      'क्या इस साइट और इसके सभी भुगतान, हाजिरी और खर्चे हटा दें?';

  @override
  String get siteProfitLabel => 'साइट मुनाफा (प्राप्त - खर्चा)';

  @override
  String get expectedProfitLabel => 'अनुमानित मुनाफा (ठेका - खर्चा)';

  @override
  String get profitBadge => 'मुनाफा';

  @override
  String get lossBadge => 'नुकसान';

  @override
  String get totalExpensesLabel => 'कुल खर्चा';

  @override
  String get wagesLabel => 'मजदूरी';

  @override
  String get materialsLabel => 'सामान';

  @override
  String get clientPaymentsHistory => 'ग्राहक भुगतान इतिहास';

  @override
  String get addClientPayment => '+ भुगतान जोड़ें';

  @override
  String get newClientPaymentTitle => 'ग्राहक भुगतान जोड़ें';

  @override
  String get editClientPaymentTitle => 'भुगतान बदलें';

  @override
  String get noClientPayments => 'अभी तक कोई भुगतान दर्ज नहीं हुआ';

  @override
  String get paymentAmountLabel => 'प्राप्त राशि (₹)';

  @override
  String get paymentDateLabel => 'भुगतान की तारीख';

  @override
  String get paymentModeLabel => 'भुगतान का तरीका';

  @override
  String get modeCash => 'नकद (Cash)';

  @override
  String get modeUpi => 'UPI';

  @override
  String get modeCheque => 'चेक (Cheque)';

  @override
  String get noteLabel => 'नोट (वैकल्पिक)';

  @override
  String get noteHint => 'जैसे टाइल काम की किस्त';

  @override
  String get clientPaymentSavedSuccess => 'भुगतान दर्ज हो गया';

  @override
  String get clientPaymentDeletedSuccess => 'भुगतान हटा दिया गया';

  @override
  String get deletePaymentConfirm => 'क्या यह भुगतान एंट्री हटा दें?';

  @override
  String workersAssignedTitle(int count) {
    return 'लगे हुए कारीगर ($count)';
  }

  @override
  String get markAttendanceLink => 'हाजिरी लगाएं';

  @override
  String get noWorkersAssigned => 'इस साइट पर अभी कोई कारीगर दर्ज नहीं है';

  @override
  String daysWorkedCount(String days) {
    return '$days दिन';
  }

  @override
  String get materialExpensesTitle => 'सामान का खर्चा';

  @override
  String get addExpenseLink => '+ खर्च जोड़ें';

  @override
  String get noExpensesOnSite => 'अभी कोई सामान खर्चा दर्ज नहीं हुआ';

  @override
  String get workersTitle => 'कारीगर';

  @override
  String activeWorkersCount(int count) {
    return '$count सक्रिय कारीगर';
  }

  @override
  String get searchWorkersHint => 'नाम, काम या फोन खोजें...';

  @override
  String get filterActive => 'सक्रिय';

  @override
  String get filterInactive => 'निष्क्रिय';

  @override
  String get addWorkerButton => 'नया कारीगर';

  @override
  String get newWorkerTitle => 'नया कारीगर जोड़ें';

  @override
  String get editWorkerTitle => 'कारीगर बदलें';

  @override
  String get noWorkersTitle => 'अभी कोई कारीगर नहीं है';

  @override
  String get noWorkersSubtitle =>
      'मिस्त्री, हेल्पर आदि जोड़ने के लिए \'नया कारीगर\' दबाएं';

  @override
  String get workerNameLabel => 'कारीगर का नाम';

  @override
  String get workerNameHint => 'जैसे राजू मिस्त्री';

  @override
  String get workerPhoneLabel => 'फोन नंबर';

  @override
  String get workerPhoneHint => 'जैसे 9811001101';

  @override
  String get workerRoleLabel => 'काम (Role)';

  @override
  String get workerRoleHint => 'जैसे मिस्त्री';

  @override
  String get roleMason => 'मिस्त्री (Mason)';

  @override
  String get roleHelper => 'हेल्पर (Helper)';

  @override
  String get roleCarpenter => 'बढ़ई (Carpenter)';

  @override
  String get rolePainter => 'पेंटर (Painter)';

  @override
  String get roleElectrician => 'इलेक्ट्रीशियन';

  @override
  String get rolePlumber => 'प्लंबर';

  @override
  String get dailyWageLabel => 'दैनिक मजदूरी (₹)';

  @override
  String get dailyWageHint => 'जैसे 850';

  @override
  String get workerActiveLabel => 'अभी काम पर सक्रिय';

  @override
  String get workerSavedSuccess => 'कारीगर सेव हो गया';

  @override
  String get workerDeletedSuccess => 'कारीगर हटा दिया गया';

  @override
  String get deleteWorkerConfirm =>
      'क्या इस कारीगर और उसकी सभी हाजिरी व भुगतान एंट्री हटा दें?';

  @override
  String get perDaySuffix => '/दिन';

  @override
  String get remainingToPay => 'बाकी भुगतान राशि';

  @override
  String get advanceGivenLabel => 'एडवांस दिया गया';

  @override
  String get dailyWageShort => 'दैनिक मजदूरी';

  @override
  String get daysWorkedLabel => 'काम के दिन';

  @override
  String get daysAbsentLabel => 'छुट्टी के दिन';

  @override
  String get wagePaymentSummary => 'मजदूरी और भुगतान हिसाब';

  @override
  String get totalEarnedLabel => 'कुल कमाई';

  @override
  String get totalPaidLabel => 'कुल भुगतान';

  @override
  String get callWorker => 'फोन करें';

  @override
  String get recordPay => 'भुगतान लिखें';

  @override
  String get monthEndSettlement => 'महीने का हिसाब';

  @override
  String get recentAttendanceTitle => 'हाल की हाजिरी';

  @override
  String get noAttendanceHistory => 'अभी कोई हाजिरी दर्ज नहीं है';

  @override
  String get dailyAttendanceTitle => 'दैनिक हाजिरी';

  @override
  String todayAttendanceSummary(int present, int halfDay) {
    return 'दर्ज: $present हाजिर, $halfDay आधा दिन';
  }

  @override
  String get statusPresent => 'हाजिर';

  @override
  String get statusHalfDay => 'आधा दिन';

  @override
  String get statusAbsent => 'गैरहाजिर';

  @override
  String get fullDayAddButton => 'पूरा दिन +1';

  @override
  String get halfDayAddButton => 'आधा दिन +0.5';

  @override
  String dayValueTotal(String days) {
    return '$days दिन';
  }

  @override
  String get dayValueTapHint => 'जोड़ने के लिए बटन दबाएं';

  @override
  String todayAttendanceDaysSummary(int workers, String days) {
    return 'काम पर: $workers • कुल: $days दिन';
  }

  @override
  String get markAllPresent => 'सभी को हाजिर करें';

  @override
  String get saveAttendance => 'हाजिरी सेव करें';

  @override
  String attendanceSavedSuccess(int count) {
    return 'हाजिरी सेव हो गई ($count कारीगर)';
  }

  @override
  String siteWorkersCount(int count) {
    return '$count कारीगर';
  }

  @override
  String get selectSiteForWorker => 'साइट चुनें';

  @override
  String get unassignedWorkersTitle => 'साइट चुनें';

  @override
  String get needSitesAndWorkers =>
      'हाजिरी लगाने के लिए कम से कम एक चालू साइट और एक सक्रिय कारीगर जोड़ें।';

  @override
  String get changeSite => 'साइट';

  @override
  String get payNow => 'अभी भुगतान करें';

  @override
  String get recordPayTitle => 'भुगतान दर्ज करें';

  @override
  String get editWorkerPaymentTitle => 'कारीगर भुगतान बदलें';

  @override
  String get paymentAmountGiveLabel => 'दी गई राशि (₹)';

  @override
  String get paymentTypeLabel => 'भुगतान प्रकार';

  @override
  String get typeAdvance => 'एडवांस';

  @override
  String get typeSalary => 'पगार (Salary)';

  @override
  String get typeBonus => 'बोनस';

  @override
  String get optionalSiteLabel => 'साइट (वैकल्पिक)';

  @override
  String get noSiteSelected => 'कोई नहीं / सामान्य';

  @override
  String get workerPaymentNoteHint => 'जैसे साप्ताहिक खर्ची या महीने की पगार';

  @override
  String get workerPaymentSavedSuccess => 'भुगतान सेव हो गया';

  @override
  String get workerPaymentDeletedSuccess => 'भुगतान हटा दिया गया';

  @override
  String get deleteWorkerPaymentConfirm => 'क्या यह भुगतान एंट्री हटा दें?';

  @override
  String get paymentHistoryTitle => 'भुगतान इतिहास';

  @override
  String get noWorkerPayments => 'अभी कोई भुगतान दर्ज नहीं है';

  @override
  String get viewSettlementButton => 'महीने का हिसाब';

  @override
  String get settlementTitle => 'महीने का हिसाब';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String presentHalfSummary(int present, int half) {
    return '$present पूरे, $half आधे दिन';
  }

  @override
  String get absentDatesLabel => 'छुट्टी की तारीखें';

  @override
  String get noAbsentDays => 'इस महीने कोई छुट्टी नहीं';

  @override
  String get advanceCarriedForward => 'पिछला एडवांस बाकी';

  @override
  String get previousUnpaidBalance => 'पिछले महीने का बकाया';

  @override
  String get advancesTakenTitle => 'लिए गए एडवांस';

  @override
  String get otherPaymentsTitle => 'दी गई पगार व बोनस';

  @override
  String get noAdvancesInMonth => 'इस महीने कोई एडवांस नहीं लिया';

  @override
  String get totalTakenLabel => 'कुल लिया गया';

  @override
  String get salaryToPayToday => 'आज देनी बाकी पगार';

  @override
  String get paySalaryNow => 'पूरी पगार अभी दर्ज करें';

  @override
  String get settledZeroLabel => 'हिसाब पूरा — बाकी ₹0';

  @override
  String get shareStatementButton => 'हिसाब शेयर करें';

  @override
  String get sharePdfOption => 'PDF स्टेटमेंट शेयर करें';

  @override
  String get shareTextOption => 'WhatsApp / टेक्स्ट शेयर करें';

  @override
  String get statementHeading => 'मासिक मजदूरी विवरण';

  @override
  String get addExpenseSubtitle => 'सामान या हार्डवेयर का बिल लिखें';

  @override
  String get editExpenseTitle => 'खर्च बदलें';

  @override
  String get itemNameLabel => 'सामान का नाम';

  @override
  String get itemNameHint => 'जैसे सीमेंट, रेत, पेंट';

  @override
  String get expenseAmountLabel => 'रकम (₹)';

  @override
  String get siteLabel => 'साइट';

  @override
  String get dateLabel => 'तारीख';

  @override
  String get shopNameLabel => 'दुकान का नाम';

  @override
  String get shopNameHint => 'जैसे महालक्ष्मी ट्रेडर्स';

  @override
  String get categoryLabel => 'श्रेणी (Category)';

  @override
  String get categoryHint => 'जैसे सीमेंट और रेत';

  @override
  String get billPhotoUrlLabel => 'बिल फोटो URL (वैकल्पिक)';

  @override
  String get saveExpenseButton => 'खर्च सेव करें';

  @override
  String get expenseSavedSuccess => 'खर्च सेव हो गया';

  @override
  String get expenseDeletedSuccess => 'खर्च हटा दिया गया';

  @override
  String get deleteExpenseConfirm => 'क्या यह खर्च एंट्री हटा दें?';

  @override
  String get needSiteForExpense =>
      'खर्च लिखने से पहले कम से कम एक साइट जोड़ें।';

  @override
  String get profitReportTitle => 'मुनाफा रिपोर्ट';

  @override
  String get profitReportSubtitle => 'प्राप्त राशि में से कुल खर्चा घटाकर';

  @override
  String get overallNetProfit => 'कुल शुद्ध मुनाफा';

  @override
  String get totalReceivedLabel => 'कुल प्राप्त';

  @override
  String get allTimeFilter => 'कुल (सभी)';

  @override
  String get thisMonthFilter => 'यह महीना';

  @override
  String get profitBySiteTitle => 'साइट के अनुसार मुनाफा';

  @override
  String get netMarginLabel => 'शुद्ध बचत';

  @override
  String get perSiteBreakdownTitle => 'हर साइट का हिसाब';

  @override
  String get spentLabel => 'खर्च';

  @override
  String get noProfitDataTitle => 'रिपोर्ट में अभी कोई साइट नहीं है';

  @override
  String get noProfitDataSubtitle =>
      'मुनाफा देखने के लिए साइट, भुगतान, हाजिरी और खर्च जोड़ें।';
}
