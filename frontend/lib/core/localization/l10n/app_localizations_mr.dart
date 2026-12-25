// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'BuildBook';

  @override
  String get appTagline => 'साइट, कामगार आणि नफा हिशोब';

  @override
  String get navHome => 'होम';

  @override
  String get navSites => 'साइट्स';

  @override
  String get navAttendance => 'हजेरी';

  @override
  String get navReport => 'रिपोर्ट';

  @override
  String get navWorkers => 'कामगार';

  @override
  String get navSettings => 'सेटिंग्ज';

  @override
  String get wakingServerMessage =>
      'सर्व्हर सुरू होत आहे, कृपया प्रतीक्षा करा...';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get save => 'सेव्ह करा';

  @override
  String get edit => 'बदला';

  @override
  String get delete => 'काढून टाका';

  @override
  String get confirmDeleteTitle => 'काढून टाकण्याची खात्री करा';

  @override
  String get loading => 'लोड होत आहे...';

  @override
  String get somethingWentWrong =>
      'काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get networkError => 'सर्व्हरशी संपर्क होऊ शकला नाही. इंटरनेट तपासा.';

  @override
  String get sessionExpired => 'सत्र संपले. कृपया पुन्हा लॉग इन करा.';

  @override
  String get loginTitle => 'मालक लॉग इन';

  @override
  String get loginSubtitle =>
      'तुमचा फोन नंबर किंवा युझरनेम आणि 4–6 अंकी पिन टाका';

  @override
  String get phoneOrUsername => 'फोन नंबर किंवा युझरनेम';

  @override
  String get phoneOrUsernameHint => 'उदा. 9876543210 किंवा owner';

  @override
  String get pinLabel => '4–6 अंकी पिन';

  @override
  String get pinHint => 'पिन टाका';

  @override
  String get loginButton => 'लॉग इन करा';

  @override
  String get loggingIn => 'लॉग इन होत आहे...';

  @override
  String get invalidIdentifierError => 'कृपया फोन नंबर किंवा युझरनेम टाका';

  @override
  String get invalidPinError => 'पिन 4 ते 6 अंकांचा असावा';

  @override
  String get invalidCredentialsError => 'चुकीचा फोन/युझरनेम किंवा पिन';

  @override
  String get thisMonthProfit => 'या महिन्याचा नफा';

  @override
  String get viewReport => 'रिपोर्ट';

  @override
  String get workersWorkingToday => 'आज कामावर असलेले कामगार';

  @override
  String get pendingFromClients => 'ग्राहकांकडून येणे बाकी';

  @override
  String get owedToWorkers => 'कामगारांना देणे बाकी';

  @override
  String get quickActions => 'त्वरित कृती';

  @override
  String get addExpense => 'खर्च जोडा';

  @override
  String acrossSites(int count) {
    return '$count साइट्स';
  }

  @override
  String get settingsTitle => 'सेटिंग्ज';

  @override
  String get languageSectionTitle => 'भाषा निवडा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get changePinTitle => 'पिन बदला';

  @override
  String get currentPin => 'सध्याचा पिन';

  @override
  String get newPin => 'नवीन पिन (4–6 अंक)';

  @override
  String get confirmNewPin => 'नवीन पिन पुन्हा टाका';

  @override
  String get pinMismatchError => 'नवीन पिन जुळत नाही';

  @override
  String get updatePinButton => 'पिन बदला';

  @override
  String get pinUpdatedSuccess => 'पिन यशस्वीरित्या बदलला';

  @override
  String get serverSectionTitle => 'सर्व्हर कनेक्शन';

  @override
  String get serverUrlLabel => 'API सर्व्हर URL';

  @override
  String get logoutButton => 'लॉग आऊट';

  @override
  String get logoutConfirmMessage => 'तुम्हाला लॉग आऊट करायचे आहे का?';

  @override
  String ownerGreeting(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String get sitesTitle => 'सुरू असलेल्या साइट्स';

  @override
  String ongoingProjectsCount(int count) {
    return '$count सुरू असलेले रिनोव्हेशन प्रकल्प';
  }

  @override
  String get filterAll => 'सर्व';

  @override
  String get filterOngoing => 'सुरू';

  @override
  String get filterCompleted => 'पूर्ण';

  @override
  String get searchSitesHint => 'ग्राहक किंवा पत्ता शोधा...';

  @override
  String get addSiteButton => 'नवीन साइट';

  @override
  String get editSiteTitle => 'साइट माहिती बदला';

  @override
  String get newSiteTitle => 'नवीन साइट जोडा';

  @override
  String get noSitesTitle => 'अजून कोणतीही साइट नाही';

  @override
  String get noSitesSubtitle =>
      'तुमचे पहिले काम जोडण्यासाठी \'नवीन साइट\' दाबा';

  @override
  String get contractLabel => 'एकूण करार';

  @override
  String get receivedLabel => 'मिळालेली रक्कम';

  @override
  String get balanceLabel => 'येणे बाकी';

  @override
  String get viewPaymentsAndExpenses => 'पेमेंट आणि खर्च पहा';

  @override
  String get statusOngoing => 'सुरू';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get clientNameLabel => 'ग्राहकाचे नाव';

  @override
  String get clientNameHint => 'उदा. सुरेश कुलकर्णी';

  @override
  String get clientPhoneLabel => 'ग्राहकाचा फोन';

  @override
  String get clientPhoneHint => 'उदा. 9822011223';

  @override
  String get siteAddressLabel => 'साइटचा पत्ता';

  @override
  String get siteAddressHint => 'उदा. फ्लॅट 302, कोथरूड, पुणे';

  @override
  String get contractAmountLabel => 'एकूण करार रक्कम (₹)';

  @override
  String get contractAmountHint => 'उदा. 450000';

  @override
  String get startDateLabel => 'सुरू होण्याची तारीख';

  @override
  String get endDateLabel => 'पूर्ण होण्याची तारीख (ऐच्छिक)';

  @override
  String get selectDate => 'तारीख निवडा';

  @override
  String get clearDate => 'काढा';

  @override
  String get siteStatusLabel => 'साइटची स्थिती';

  @override
  String get requiredFieldError => 'हे भरणे आवश्यक आहे';

  @override
  String get invalidAmountError => 'योग्य रक्कम टाका';

  @override
  String get siteSavedSuccess => 'साइट सेव्ह झाली';

  @override
  String get siteDeletedSuccess => 'साइट काढून टाकली';

  @override
  String get deleteSiteConfirm =>
      'ही साइट आणि तिचे सर्व पेमेंट, हजेरी व खर्च काढून टाकायचे का?';

  @override
  String get siteProfitLabel => 'साइट नफा (जमा - खर्च)';

  @override
  String get expectedProfitLabel => 'अपेक्षित नफा (करार - खर्च)';

  @override
  String get profitBadge => 'नफा';

  @override
  String get lossBadge => 'तोटा';

  @override
  String get totalExpensesLabel => 'एकूण खर्च';

  @override
  String get wagesLabel => 'मजुरी';

  @override
  String get materialsLabel => 'साहित्य';

  @override
  String get clientPaymentsHistory => 'ग्राहक पेमेंट इतिहास';

  @override
  String get addClientPayment => '+ पेमेंट जोडा';

  @override
  String get newClientPaymentTitle => 'ग्राहक पेमेंट जोडा';

  @override
  String get editClientPaymentTitle => 'पेमेंट बदला';

  @override
  String get noClientPayments => 'अजून कोणतेही पेमेंट नोंदवलेले नाही';

  @override
  String get paymentAmountLabel => 'मिळालेली रक्कम (₹)';

  @override
  String get paymentDateLabel => 'पेमेंट तारीख';

  @override
  String get paymentModeLabel => 'पेमेंट पद्धत';

  @override
  String get modeCash => 'रोख (Cash)';

  @override
  String get modeUpi => 'UPI';

  @override
  String get modeCheque => 'चेक (Cheque)';

  @override
  String get noteLabel => 'नोंद (ऐच्छिक)';

  @override
  String get noteHint => 'उदा. टाइल्स कामाचा हप्ता';

  @override
  String get clientPaymentSavedSuccess => 'पेमेंट नोंदवले गेले';

  @override
  String get clientPaymentDeletedSuccess => 'पेमेंट काढून टाकले';

  @override
  String get deletePaymentConfirm => 'ही पेमेंट नोंद काढून टाकायची का?';

  @override
  String workersAssignedTitle(int count) {
    return 'नेमलेले कामगार ($count)';
  }

  @override
  String get markAttendanceLink => 'हजेरी नोंदवा';

  @override
  String get noWorkersAssigned => 'या साइटवर अजून कामगार नोंदवलेले नाहीत';

  @override
  String daysWorkedCount(String days) {
    return '$days दिवस';
  }

  @override
  String get materialExpensesTitle => 'साहित्याचा खर्च';

  @override
  String get addExpenseLink => '+ खर्च जोडा';

  @override
  String get noExpensesOnSite => 'अजून कोणताही साहित्य खर्च नोंदवलेला नाही';

  @override
  String get workersTitle => 'कामगार';

  @override
  String activeWorkersCount(int count) {
    return '$count सक्रिय कामगार';
  }

  @override
  String get searchWorkersHint => 'नाव, काम किंवा फोन शोधा...';

  @override
  String get filterActive => 'सक्रिय';

  @override
  String get filterInactive => 'निष्क्रिय';

  @override
  String get addWorkerButton => 'नवीन कामगार';

  @override
  String get newWorkerTitle => 'नवीन कामगार जोडा';

  @override
  String get editWorkerTitle => 'कामगार माहिती बदला';

  @override
  String get noWorkersTitle => 'अजून कोणतेही कामगार नाहीत';

  @override
  String get noWorkersSubtitle =>
      'गवंडी, हेल्पर इ. जोडण्यासाठी \'नवीन कामगार\' दाबा';

  @override
  String get workerNameLabel => 'कामगाराचे नाव';

  @override
  String get workerNameHint => 'उदा. राजू मिस्त्री';

  @override
  String get workerPhoneLabel => 'फोन नंबर';

  @override
  String get workerPhoneHint => 'उदा. 9811001101';

  @override
  String get workerRoleLabel => 'काम (Role)';

  @override
  String get workerRoleHint => 'उदा. गवंडी';

  @override
  String get roleMason => 'गवंडी (Mason)';

  @override
  String get roleHelper => 'हेल्पर (Helper)';

  @override
  String get roleCarpenter => 'सुतार (Carpenter)';

  @override
  String get rolePainter => 'पेंटर (Painter)';

  @override
  String get roleElectrician => 'इलेक्ट्रिशियन';

  @override
  String get rolePlumber => 'प्लंबर';

  @override
  String get dailyWageLabel => 'रोजंदारी (₹)';

  @override
  String get dailyWageHint => 'उदा. 850';

  @override
  String get workerActiveLabel => 'सध्या कामावर सक्रिय';

  @override
  String get workerSavedSuccess => 'कामगार सेव्ह झाला';

  @override
  String get workerDeletedSuccess => 'कामगार काढून टाकला';

  @override
  String get deleteWorkerConfirm =>
      'हा कामगार आणि त्याची सर्व हजेरी व पेमेंट नोंदी काढून टाकायच्या का?';

  @override
  String get perDaySuffix => '/दिवस';

  @override
  String get remainingToPay => 'देणे बाकी रक्कम';

  @override
  String get advanceGivenLabel => 'ॲडव्हान्स दिलेले';

  @override
  String get dailyWageShort => 'रोजंदारी';

  @override
  String get daysWorkedLabel => 'कामाचे दिवस';

  @override
  String get daysAbsentLabel => 'गैरहजर दिवस';

  @override
  String get wagePaymentSummary => 'मजुरी आणि पेमेंट तपशील';

  @override
  String get totalEarnedLabel => 'एकूण कमाई';

  @override
  String get totalPaidLabel => 'एकूण दिलेले';

  @override
  String get callWorker => 'कॉल करा';

  @override
  String get recordPay => 'पेमेंट नोंदवा';

  @override
  String get monthEndSettlement => 'महिन्याचा हिशोब';

  @override
  String get recentAttendanceTitle => 'अलीकडील हजेरी';

  @override
  String get noAttendanceHistory => 'अजून हजेरी नोंदवलेली नाही';

  @override
  String get dailyAttendanceTitle => 'दैनिक हजेरी';

  @override
  String todayAttendanceSummary(int present, int halfDay) {
    return 'नोंद: $present हजर, $halfDay अर्धा दिवस';
  }

  @override
  String get statusPresent => 'हजर';

  @override
  String get statusHalfDay => 'अर्धा दिवस';

  @override
  String get statusAbsent => 'गैरहजर';

  @override
  String get fullDayAddButton => 'पूर्ण दिवस +1';

  @override
  String get halfDayAddButton => 'अर्धा दिवस +0.5';

  @override
  String dayValueTotal(String days) {
    return '$days दिवस';
  }

  @override
  String get dayValueTapHint => 'जोडण्यासाठी बटण दाबा';

  @override
  String todayAttendanceDaysSummary(int workers, String days) {
    return 'कामावर: $workers • एकूण: $days दिवस';
  }

  @override
  String get markAllPresent => 'सर्व हजर करा';

  @override
  String get saveAttendance => 'हजेरी सेव्ह करा';

  @override
  String attendanceSavedSuccess(int count) {
    return 'हजेरी सेव्ह झाली ($count कामगार)';
  }

  @override
  String siteWorkersCount(int count) {
    return '$count कामगार';
  }

  @override
  String get selectSiteForWorker => 'साइट निवडा';

  @override
  String get unassignedWorkersTitle => 'साइट निवडा';

  @override
  String get needSitesAndWorkers =>
      'हजेरी नोंदवण्यासाठी किमान एक सुरू साइट आणि एक सक्रिय कामगार जोडा.';

  @override
  String get changeSite => 'साइट';

  @override
  String get payNow => 'आत्ता पैसे द्या';

  @override
  String get recordPayTitle => 'पेमेंट नोंदवा';

  @override
  String get editWorkerPaymentTitle => 'कामगार पेमेंट बदला';

  @override
  String get paymentAmountGiveLabel => 'दिलेली रक्कम (₹)';

  @override
  String get paymentTypeLabel => 'पेमेंट प्रकार';

  @override
  String get typeAdvance => 'ॲडव्हान्स (उचल)';

  @override
  String get typeSalary => 'पगार (Salary)';

  @override
  String get typeBonus => 'बोनस';

  @override
  String get optionalSiteLabel => 'साइट (ऐच्छिक)';

  @override
  String get noSiteSelected => 'कोणतीही नाही / सामान्य';

  @override
  String get workerPaymentNoteHint => 'उदा. आठवडी खर्ची किंवा महिन्याचा पगार';

  @override
  String get workerPaymentSavedSuccess => 'पेमेंट सेव्ह झाले';

  @override
  String get workerPaymentDeletedSuccess => 'पेमेंट काढून टाकले';

  @override
  String get deleteWorkerPaymentConfirm => 'ही पेमेंट नोंद काढून टाकायची का?';

  @override
  String get paymentHistoryTitle => 'पेमेंट इतिहास';

  @override
  String get noWorkerPayments => 'अजून कोणतेही पेमेंट नोंदवलेले नाही';

  @override
  String get viewSettlementButton => 'महिन्याचा हिशोब';

  @override
  String get settlementTitle => 'महिन्याचा हिशोब';

  @override
  String get previousMonth => 'मागील महिना';

  @override
  String get nextMonth => 'पुढील महिना';

  @override
  String presentHalfSummary(int present, int half) {
    return '$present पूर्ण, $half अर्धे दिवस';
  }

  @override
  String get absentDatesLabel => 'गैरहजर तारखा';

  @override
  String get noAbsentDays => 'या महिन्यात गैरहजर दिवस नाहीत';

  @override
  String get advanceCarriedForward => 'मागील ॲडव्हान्स बाकी';

  @override
  String get previousUnpaidBalance => 'मागील महिन्याची बाकी';

  @override
  String get advancesTakenTitle => 'घेतलेले ॲडव्हान्स';

  @override
  String get otherPaymentsTitle => 'दिलेला पगार व बोनस';

  @override
  String get noAdvancesInMonth => 'या महिन्यात ॲडव्हान्स घेतलेला नाही';

  @override
  String get totalTakenLabel => 'एकूण घेतलेले';

  @override
  String get salaryToPayToday => 'आज द्यायचा पगार';

  @override
  String get paySalaryNow => 'पूर्ण पगार आत्ता नोंदवा';

  @override
  String get settledZeroLabel => 'हिशोब पूर्ण — बाकी ₹0';

  @override
  String get shareStatementButton => 'हिशोब शेअर करा';

  @override
  String get sharePdfOption => 'PDF स्टेटमेंट शेअर करा';

  @override
  String get shareTextOption => 'WhatsApp / मेसेज शेअर करा';

  @override
  String get statementHeading => 'मासिक मजुरी हिशोब';

  @override
  String get addExpenseSubtitle => 'साहित्य किंवा हार्डवेअरचे बिल नोंदवा';

  @override
  String get editExpenseTitle => 'खर्च बदला';

  @override
  String get itemNameLabel => 'साहित्याचे नाव';

  @override
  String get itemNameHint => 'उदा. सिमेंट, वाळू, पेंट';

  @override
  String get expenseAmountLabel => 'रक्कम (₹)';

  @override
  String get siteLabel => 'साइट';

  @override
  String get dateLabel => 'तारीख';

  @override
  String get shopNameLabel => 'दुकानाचे नाव';

  @override
  String get shopNameHint => 'उदा. महालक्ष्मी ट्रेडर्स';

  @override
  String get categoryLabel => 'प्रकार (Category)';

  @override
  String get categoryHint => 'उदा. सिमेंट व वाळू';

  @override
  String get billPhotoUrlLabel => 'बिल फोटो URL (ऐच्छिक)';

  @override
  String get saveExpenseButton => 'खर्च सेव्ह करा';

  @override
  String get expenseSavedSuccess => 'खर्च सेव्ह झाला';

  @override
  String get expenseDeletedSuccess => 'खर्च काढून टाकला';

  @override
  String get deleteExpenseConfirm => 'ही खर्च नोंद काढून टाकायची का?';

  @override
  String get needSiteForExpense => 'खर्च नोंदवण्यापूर्वी किमान एक साइट जोडा.';

  @override
  String get profitReportTitle => 'नफा अहवाल';

  @override
  String get profitReportSubtitle => 'मिळालेली रक्कम वजा एकूण खर्च';

  @override
  String get overallNetProfit => 'एकूण निव्वळ नफा';

  @override
  String get totalReceivedLabel => 'एकूण जमा';

  @override
  String get allTimeFilter => 'एकूण (सर्व)';

  @override
  String get thisMonthFilter => 'हा महिना';

  @override
  String get profitBySiteTitle => 'साइटनुसार नफा';

  @override
  String get netMarginLabel => 'निव्वळ नफा';

  @override
  String get perSiteBreakdownTitle => 'प्रत्येक साइटचा तपशील';

  @override
  String get spentLabel => 'खर्च';

  @override
  String get noProfitDataTitle => 'अहवालात अजून साइट्स नाहीत';

  @override
  String get noProfitDataSubtitle =>
      'नफा पाहण्यासाठी साइट्स, पेमेंट, हजेरी आणि खर्च जोडा.';
}
