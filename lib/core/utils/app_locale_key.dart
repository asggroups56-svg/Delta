/// All translation keys used in the app.
/// Each key corresponds to an entry in [i18n/ar.json] and [i18n/en.json].
/// Usage:  AppLocaleKey.skip.tr()
class AppLocaleKey {
  AppLocaleKey._();
  // ── General / App ─────────────────────────────────────────────────────────
  static const String pleaseCheckYourConnectionAndTryAgain =
      'PleaseCheckYourConnectionAndTryAgain';
  static const String appName = 'appName';
  static const String appSubtitle = 'appSubtitle';
  static const String versionPoweredBy = 'versionPoweredBy';
  // ── Onboarding ────────────────────────────────────────────────────────────
  static const String skip = 'skip';
  static const String next = 'next';
  static const String startNow = 'startNow';
  static const String onboardingTitle1 = 'onboardingTitle1';
  static const String onboardingSubtitle1 = 'onboardingSubtitle1';
  static const String onboardingTitle2 = 'onboardingTitle2';
  static const String onboardingSubtitle2 = 'onboardingSubtitle2';
  static const String onboardingTitle3 = 'onboardingTitle3';
  static const String onboardingSubtitle3 = 'onboardingSubtitle3';
  // ── Modules ───────────────────────────────────────────────────────────────
  static const String sales = 'sales';
  static const String inventory = 'inventory';
  static const String accounting = 'accounting';
  static const String crm = 'crm';
  static const String invoicing = 'invoicing';
  static const String employees = 'employees';
  static const String pos = 'pos';
  static const String settingsModule = 'settings';
  static const String reports = 'reports';
  static const String purchases = 'purchases';
  // ── Dashboard KPIs ────────────────────────────────────────────────────────
  static const String weeklySales = 'weeklySales';
  static const String updatedNow = 'updatedNow';
  static const String totalProfit = 'totalProfit';
  static const String newPurchaseOrder = 'newPurchaseOrder';
  static const String receivedAutomatically = 'receivedAutomatically';
  static const String issueInvoiceUpdateStock = 'issueInvoiceUpdateStock';
  static const String realtimeProcessing = 'realtimeProcessing';
  static const String sendReportToCustomer = 'sendReportToCustomer';
  static const String sentSuccessfully = 'sentSuccessfully';
  // ── Language ──────────────────────────────────────────────────────────────
  static const String changeLanguage = 'changeLanguage';
  static const String arabic = 'arabic';
  static const String english = 'english';
  static const String appTheme = 'appTheme';
  static const String themeModeSubtitle = 'themeModeSubtitle';
  static const String darkMode = 'darkMode';
  static const String lightMode = 'lightMode';
  static const String langSwitchLabel = 'langSwitchLabel';
  static const String langSwitchShort = 'langSwitchShort';
  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String loginTitle = 'loginTitle';
  static const String loginSubtitle = 'loginSubtitle';
  static const String mobileOrEmail = 'mobileOrEmail';
  static const String password = 'password';
  static const String confirmPassword = 'confirmPassword';
  static const String fullName = 'fullName';
  static const String companyName = 'companyName';
  static const String accountType = 'accountType';
  static const String forgotPassword = 'forgotPassword';
  static const String forgotPasswordHeader = 'forgotPasswordHeader';
  static const String forgotPasswordHeaderSubtitle =
      'forgotPasswordHeaderSubtitle';
  static const String sendVerificationCode = 'sendVerificationCode';
  static const String verificationCode = 'verificationCode';
  static const String enterVerificationCode = 'enterVerificationCode';
  static const String newPassword = 'newPassword';
  static const String confirmNewPassword = 'confirmNewPassword';
  static const String resetPasswordBtn = 'resetPasswordBtn';
  static const String passwordResetSuccess = 'passwordResetSuccess';
  static const String backToLogin = 'backToLogin';
  static const String resendCode = 'resendCode';
  static const String loginBtn = 'loginBtn';
  // ── Home ──────────────────────────────────────────────────────────────────
  static const String welcomeUser = 'welcomeUser';
  static const String welcomeBack = 'welcomeBack';
  static const String searchApps = 'searchApps';
  static const String appsTitle = 'appsTitle';
  static const String quickActions = 'quickActions';
  static const String kpiOverview = 'kpiOverview';
  static const String totalRevenue = 'totalRevenue';
  static const String activeOrders = 'activeOrders';
  static const String pendingInvoices = 'pendingInvoices';
  static const String recentActivities = 'recentActivities';
  static const String newInvoiceIssued = 'newInvoiceIssued';
  static const String stockUpdated = 'stockUpdated';
  static const String newLeadAdded = 'newLeadAdded';
  static const String createInvoice = 'createInvoice';
  static const String addProduct = 'addProduct';
  static const String newCustomer = 'newCustomer';
  static const String viewReport = 'viewReport';
  static const String mainModules = 'mainModules';
  static const String dashboardTitle = 'dashboardTitle';
  static const String dashboardLabel = 'dashboardLabel';
  // ── Bottom Nav Tabs ───────────────────────────────────────────────────────
  static const String homeTab = 'homeTab';
  static const String appsTab = 'appsTab';
  static const String analyticsTab = 'analyticsTab';
  static const String profileTab = 'profileTab';
  // ── Grid Modules ──────────────────────────────────────────────────────────
  static const String moduleDiscuss = 'moduleDiscuss';
  static const String moduleKnowledge = 'moduleKnowledge';
  static const String moduleReports = 'moduleReports';
  static const String moduleAccounting = 'moduleAccounting';
  static const String moduleDocuments = 'moduleDocuments';
  static const String moduleApps = 'moduleApps';
  static const String moduleSettings = 'moduleSettings';
  // ── Document Folders ──────────────────────────────────────────────────────
  static const String folderInsurance = 'folderInsurance';
  static const String folderInsuranceCount = 'folderInsuranceCount';
  static const String folderLoans = 'folderLoans';
  static const String folderLoansCount = 'folderLoansCount';
  static const String folderRegistrations = 'folderRegistrations';
  static const String folderRegistrationsCount = 'folderRegistrationsCount';
  static const String folderContracts = 'folderContracts';
  static const String folderContractsCount = 'folderContractsCount';
  static const String foldersTitle = 'foldersTitle';
  static const String documentsAndFiles = 'documentsAndFiles';
  // ── Buttons / Labels ──────────────────────────────────────────────────────
  static const String newBtn = 'newBtn';
  static const String uploadBtn = 'uploadBtn';
  static const String orLabel = 'orLabel';
  static const String logout = 'logout';
  static const String logoutLabel = 'logoutLabel';
  static const String backToHome = 'backToHome';
  // ── Side Drawer ───────────────────────────────────────────────────────────
  static const String appsAndServices = 'appsAndServices';
  static const String allApps = 'allApps';
  static const String documentsFiles = 'documentsFiles';
  static const String financeLabel = 'financeLabel';
  static const String clientsLabel = 'clientsLabel';
  static const String aiAssistant = 'aiAssistant';
  static const String systemSettings = 'systemSettings';

  // ── Accounting Drawer ─────────────────────────────────────────────────────
  static const String accountingAndFinance = 'accountingAndFinance';
  static const String dashboardDrawer = 'dashboardDrawer';
  static const String salesAndInvoices = 'salesAndInvoices';
  static const String purchasesLabel = 'purchasesLabel';
  static const String taxAndReturns = 'taxAndReturns';
  static const String bankAndCash = 'bankAndCash';

  // ── Category Filters ──────────────────────────────────────────────────────
  static const String catAll = 'catAll';
  static const String catLegal = 'catLegal';
  static const String catFinancial = 'catFinancial';
  static const String catContracts = 'catContracts';
  static const String catAdmin = 'catAdmin';

  // ── AI Chat ───────────────────────────────────────────────────────────────
  static const String aiWelcomeMessage = 'aiWelcomeMessage';
  static const String aiAssistantTitle = 'aiAssistantTitle';
  static const String aiAssistantSubtitle = 'aiAssistantSubtitle';
  static const String aiThinking = 'aiThinking';
  static const String aiInputHint = 'aiInputHint';

  // ── Accounting Dashboard Cards ────────────────────────────────────────────
  static const String salesCard = 'salesCard';
  static const String salesDesc = 'salesDesc';
  static const String purchasesCard = 'purchasesCard';
  static const String purchasesDesc = 'purchasesDesc';
  static const String createVendorBill = 'createVendorBill';
  static const String bankCard = 'bankCard';
  static const String bankDesc = 'bankDesc';
  static const String connectBank = 'connectBank';
  static const String importStatement = 'importStatement';
  static const String cashCard = 'cashCard';
  static const String cashDesc = 'cashDesc';
  static const String taxReturnsCard = 'taxReturnsCard';
  static const String taxReturnStep1 = 'taxReturnStep1';
  static const String taxReturnStep2 = 'taxReturnStep2';
  static const String taxReturnStep3 = 'taxReturnStep3';

  // ── Accounting Forms & Actions ──────────────────────────────────────────────
  static const String newRecord = 'newRecord';
  static const String customerPartner = 'customerPartner';
  static const String customerPartnerHint = 'customerPartnerHint';
  static const String refInvoiceNo = 'refInvoiceNo';
  static const String refInvoiceHint = 'refInvoiceHint';
  static const String totalAmountSar = 'totalAmountSar';
  static const String notesAndDesc = 'notesAndDesc';
  static const String notesHint = 'notesHint';
  static const String saveDraft = 'saveDraft';
  static const String recordAddedSuccess = 'recordAddedSuccess';
  static const String confirmAndSave = 'confirmAndSave';
  static const String vendorName = 'vendorName';
  static const String selectVendorHint = 'selectVendorHint';
  static const String billNumber = 'billNumber';
  static const String billNumberHint = 'billNumberHint';
  static const String taxRate = 'taxRate';
  static const String totalBillAmount = 'totalBillAmount';
  static const String itemsDescription = 'itemsDescription';
  static const String itemsDescHint = 'itemsDescHint';
  static const String draft = 'draft';
  static const String vendorBillCreated = 'vendorBillCreated';
  static const String postBill = 'postBill';
  static const String uploadInvoiceDoc = 'uploadInvoiceDoc';
  static const String tapToSelectFile = 'tapToSelectFile';
  static const String maxSize10Mb = 'maxSize10Mb';
  static const String aiScanningDoc = 'aiScanningDoc';
  static const String scanAndUpload = 'scanAndUpload';
  static const String taxAdjustments = 'taxAdjustments';
  static const String ifrs16Asset = 'ifrs16Asset';
  static const String zakatLabel = 'zakatLabel';
  static const String accountingDashboard = 'accountingDashboard';
  static const String integratedBusinessManagementSystem =
      'integratedBusinessManagementSystem';

  // ── Reports & Analytics ───────────────────────────────────────────────────
  static const String reportsDashboardTitle = 'reportsDashboardTitle';
  static const String reportsDashboardSubtitle = 'reportsDashboardSubtitle';
  static const String exportReport = 'exportReport';
  static const String exportPdf = 'exportPdf';
  static const String exportExcel = 'exportExcel';
  static const String shareReport = 'shareReport';
  static const String periodToday = 'periodToday';
  static const String periodThisWeek = 'periodThisWeek';
  static const String periodThisMonth = 'periodThisMonth';
  static const String periodThisQuarter = 'periodThisQuarter';
  static const String periodThisYear = 'periodThisYear';
  static const String tabOverview = 'tabOverview';
  static const String tabFinancials = 'tabFinancials';
  static const String tabSales = 'tabSales';
  static const String tabInventory = 'tabInventory';
  static const String tabTax = 'tabTax';
  static const String aiExecutiveInsightTitle = 'aiExecutiveInsightTitle';
  static const String aiExecutiveInsightBody = 'aiExecutiveInsightBody';
  static const String kpiTotalRevenue = 'kpiTotalRevenue';
  static const String kpiNetProfit = 'kpiNetProfit';
  static const String kpiOperatingExpenses = 'kpiOperatingExpenses';
  static const String kpiCashFlow = 'kpiCashFlow';
  static const String vsLastPeriod = 'vsLastPeriod';
  static const String revenueExpensesTrend = 'revenueExpensesTrend';
  static const String revenueLegend = 'revenueLegend';
  static const String expensesLegend = 'expensesLegend';
  static const String salesByCategoryTitle = 'salesByCategoryTitle';
  static const String topReportsListTitle = 'topReportsListTitle';
  static const String searchReports = 'searchReports';
  static const String allReports = 'allReports';
  static const String quickSearch = 'quickSearch';
  static const String searchResultsFor = 'searchResultsFor';
  static const String clearSearch = 'clearSearch';
  static const String reportsLibraryTitle = 'reportsLibraryTitle';
  static const String reportsLibrarySubtitle = 'reportsLibrarySubtitle';
  static const String insightsSectionTitle = 'insightsSectionTitle';
  static const String insightsSectionSubtitle = 'insightsSectionSubtitle';
  static const String reportsCount = 'reportsCount';
  static const String sectionsCount = 'sectionsCount';
  static const String statementChartOfAccount = 'statementChartOfAccount';
  static const String statementChartOfAccountDesc =
      'statementChartOfAccountDesc';
  static const String statementIncome = 'statementIncome';
  static const String statementIncomeDesc = 'statementIncomeDesc';
  static const String statementIncomeStatement = 'statementIncomeStatement';
  static const String statementIncomeStatementDesc =
      'statementIncomeStatementDesc';
  static const String statementMonthlyIncome = 'statementMonthlyIncome';
  static const String statementMonthlyIncomeDesc = 'statementMonthlyIncomeDesc';
  static const String statementMultiMonthIncome = 'statementMultiMonthIncome';
  static const String statementMultiMonthIncomeDesc =
      'statementMultiMonthIncomeDesc';
  static const String statementQuarterlyIncome = 'statementQuarterlyIncome';
  static const String statementQuarterlyIncomeDesc =
      'statementQuarterlyIncomeDesc';
  static const String statementCostCenterIncome = 'statementCostCenterIncome';
  static const String statementCostCenterIncomeDesc =
      'statementCostCenterIncomeDesc';
  static const String statementMonthlyExpenses = 'statementMonthlyExpenses';
  static const String statementMonthlyExpensesDesc =
      'statementMonthlyExpensesDesc';
  static const String statementDailyIncome = 'statementDailyIncome';
  static const String statementDailyIncomeDesc = 'statementDailyIncomeDesc';
  static const String statementExpensesWithVat = 'statementExpensesWithVat';
  static const String statementExpensesWithVatDesc =
      'statementExpensesWithVatDesc';
  static const String statementLedger = 'statementLedger';
  static const String statementLedgerDesc = 'statementLedgerDesc';
  static const String statementAccountStatement = 'statementAccountStatement';
  static const String statementAccountStatementDesc =
      'statementAccountStatementDesc';
  static const String statementSalesWithVat = 'statementSalesWithVat';
  static const String statementSalesWithVatDesc = 'statementSalesWithVatDesc';
  static const String statementPurchasesWithVat = 'statementPurchasesWithVat';
  static const String statementPurchasesWithVatDesc =
      'statementPurchasesWithVatDesc';
  static const String viewTaxReturns = 'viewTaxReturns';
  static const String statementTrialBalanceByCategories =
      'statementTrialBalanceByCategories';
  static const String statementTrialBalanceByCategoriesDesc =
      'statementTrialBalanceByCategoriesDesc';
  static const String statementStandardIndicatorData =
      'statementStandardIndicatorData';
  static const String statementStandardIndicatorDataDesc =
      'statementStandardIndicatorDataDesc';
  static const String statementAdditionalIndicatorData =
      'statementAdditionalIndicatorData';
  static const String statementAdditionalIndicatorDataDesc =
      'statementAdditionalIndicatorDataDesc';
  static const String statementWithdrawalAndDeposit =
      'statementWithdrawalAndDeposit';
  static const String statementWithdrawalAndDepositDesc =
      'statementWithdrawalAndDepositDesc';
  static const String statementCheckVerification = 'statementCheckVerification';
  static const String statementCheckVerificationDesc =
      'statementCheckVerificationDesc';
  static const String statementActivityReports = 'statementActivityReports';
  static const String statementActivityReportsDesc =
      'statementActivityReportsDesc';
  static const String statementActivityCenterData =
      'statementActivityCenterData';
  static const String statementActivityCenterDataDesc =
      'statementActivityCenterDataDesc';
  static const String statementCostCenters = 'statementCostCenters';
  static const String statementCostCentersDesc = 'statementCostCentersDesc';
  static const String statementCostCentersProjects =
      'statementCostCentersProjects';
  static const String statementCostCentersProjectsDesc =
      'statementCostCentersProjectsDesc';
  static const String statementMonthlyAccountsComparison =
      'statementMonthlyAccountsComparison';
  static const String statementMonthlyAccountsComparisonDesc =
      'statementMonthlyAccountsComparisonDesc';
  static const String statementMonthlyCostCentersComparison =
      'statementMonthlyCostCentersComparison';
  static const String statementMonthlyCostCentersComparisonDesc =
      'statementMonthlyCostCentersComparisonDesc';
  static const String selectCostCenterType = 'selectCostCenterType';
  static const String selectAccountType = 'selectAccountType';
  static const String allCostCenters = 'allCostCenters';
  static const String mainCostCenters = 'mainCostCenters';
  static const String subCostCenters = 'subCostCenters';
  static const String allAccounts = 'allAccounts';
  static const String mainAccounts = 'mainAccounts';
  static const String subAccounts = 'subAccounts';
  static const String comparisonReportType = 'comparisonReportType';
  static const String chartBar = 'chartBar';
  static const String chartLine = 'chartLine';
  static const String chartPie = 'chartPie';
  static const String selectMonthRange = 'selectMonthRange';
  static const String selectDateRange = 'selectDateRange';
  static const String fromMonth = 'fromMonth';
  static const String toMonth = 'toMonth';
  static const String fromDate = 'fromDate';
  static const String toDate = 'toDate';
  static const String allDates = 'allDates';
  static const String allMonths = 'allMonths';
  static const String chooseBothMonths = 'chooseBothMonths';
  static const String invalidMonthRange = 'invalidMonthRange';
  static const String invalidDateRange = 'invalidDateRange';
  static const String selectBothDates = 'selectBothDates';
  static const String cancelAction = 'cancelAction';
  static const String monthJanuary = 'monthJanuary';
  static const String monthFebruary = 'monthFebruary';
  static const String monthMarch = 'monthMarch';
  static const String monthApril = 'monthApril';
  static const String monthMay = 'monthMay';
  static const String monthJune = 'monthJune';
  static const String monthJuly = 'monthJuly';
  static const String monthAugust = 'monthAugust';
  static const String monthSeptember = 'monthSeptember';
  static const String monthOctober = 'monthOctober';
  static const String monthNovember = 'monthNovember';
  static const String monthDecember = 'monthDecember';
  static const String statementBalanceSheet = 'statementBalanceSheet';
  static const String statementBalanceSheetDesc = 'statementBalanceSheetDesc';
  static const String statementCashFlow = 'statementCashFlow';
  static const String statementCashFlowDesc = 'statementCashFlowDesc';
  static const String statementTaxVat = 'statementTaxVat';
  static const String statementTaxVatDesc = 'statementTaxVatDesc';
  static const String statementAging = 'statementAging';
  static const String statementAgingDesc = 'statementAgingDesc';
  static const String statementStockValuation = 'statementStockValuation';
  static const String statementStockValuationDesc =
      'statementStockValuationDesc';
  static const String statusAudited = 'statusAudited';
  static const String statusDraft = 'statusDraft';
  static const String statusPendingAudit = 'statusPendingAudit';
  static const String previewReport = 'previewReport';
  static const String downloadingPdf = 'downloadingPdf';
  static const String exportingExcel = 'exportingExcel';
  static const String reportExportSuccess = 'reportExportSuccess';

  // ── Knowledge Base ────────────────────────────────────────────────────────
  static const String knowledgeBaseTitle = 'knowledgeBaseTitle';
  static const String knowledgeBaseSubtitle = 'knowledgeBaseSubtitle';
  static const String searchKnowledge = 'searchKnowledge';
  static const String kbTabAll = 'kbTabAll';
  static const String kbTabHR = 'kbTabHR';
  static const String kbTabIT = 'kbTabIT';
  static const String kbTabFinance = 'kbTabFinance';
  static const String kbTabOperations = 'kbTabOperations';
  static const String kbTabLegal = 'kbTabLegal';
  static const String readTime = 'readTime';
  static const String updatedAgo = 'updatedAgo';
  static const String kbStatsArticles = 'kbStatsArticles';
  static const String kbStatsCategories = 'kbStatsCategories';
  static const String kbStatsAuthors = 'kbStatsAuthors';
  static const String kbStatsUpdated = 'kbStatsUpdated';
  static const String kbFeaturedTag = 'kbFeaturedTag';
  static const String kbFeaturedTitle = 'kbFeaturedTitle';
  static const String kbFeaturedDesc = 'kbFeaturedDesc';
  static const String kbFeaturedReadTime = 'kbFeaturedReadTime';
  static const String kbReadMore = 'kbReadMore';

  static const String articleHrTitle = 'articleHrTitle';
  static const String articleHrDesc = 'articleHrDesc';
  static const String articleItTitle = 'articleItTitle';
  static const String articleItDesc = 'articleItDesc';
  static const String articleFinanceTitle = 'articleFinanceTitle';
  static const String articleFinanceDesc = 'articleFinanceDesc';
  static const String articleOpsTitle = 'articleOpsTitle';
  static const String articleOpsDesc = 'articleOpsDesc';
  static const String articleLegalTitle = 'articleLegalTitle';
  static const String articleLegalDesc = 'articleLegalDesc';
  static const String articleErpTitle = 'articleErpTitle';
  static const String articleErpDesc = 'articleErpDesc';
  static const String articleHrOnboardTitle = 'articleHrOnboardTitle';
  static const String articleHrOnboardDesc = 'articleHrOnboardDesc';
  static const String articleComplianceTitle = 'articleComplianceTitle';
  static const String articleComplianceDesc = 'articleComplianceDesc';
  static const String kbViewCount = 'kbViewCount';
  static const String kbBookmarkCount = 'kbBookmarkCount';
  static const String kbPopular = 'kbPopular';
  static const String kbNew = 'kbNew';
  static const String kbRecentlyUpdated = 'kbRecentlyUpdated';

  static const loginUsername = 'login_username';
  static const loginUsernameHint = 'login_username_hint';
  static const loginUsernameRequired = 'login_username_required';
  static const loginPasswordHint = 'login_password_hint';
  static const loginPasswordRequired = 'login_password_required';
  static const loginConnectionName = 'login_connection_name';
  static const loginConnectionNameHint = 'login_connection_name_hint';
  static const loginConnectionNameRequired = 'login_connection_name_required';
  static const loginInvalidCredentials = 'login_invalid_credentials';
  static const loginOptional = 'login_optional';
  static const loginSecurePortal = 'login_secure_portal';
  static const loginDemoAccount = 'login_demo_account';
  static const loginWelcomeBack = 'login_welcome_back';

  static const loginPassword = 'login_password';
  static const loginTenantId = 'login_tenant_id';
  static const loginWelcomeTitle = 'login_welcome_title';
  static const loginAppTagline = 'login_app_tagline';
  static const loginOrganizationAccount = 'login_organization_account';
  static const loginDemoTab = 'login_demo_tab';
  static const loginWorkspaceSelected = 'login_workspace_selected';
  static const loginChange = 'login_change';
  static const loginEncryptedConnection = 'login_encrypted_connection';
  static const loginBiometric = 'login_biometric';
  static const loginDemoButton = 'login_demo_button';

  static const loginChangeWorkspace = 'login_change_workspace';
  static const workspaceTitle = 'workspace_title';
  static const workspaceSubtitle = 'workspace_subtitle';
  static const workspaceChooseTitle = 'workspace_choose_title';
  static const workspaceChooseSubtitle = 'workspace_choose_subtitle';
  static const workspaceSectionsCount = 'workspace_sections_count';
  static const workspaceChooseError = 'workspace_choose_error';
  static const workspaceContinue = 'workspace_continue';
  static const brandingStatus = 'branding_status';
  static const brandingTitle = 'branding_title';
  static const brandingDescription = 'branding_description';
  static const brandingInventory = 'branding_inventory';
  static const brandingFinance = 'branding_finance';
  static const brandingHr = 'branding_hr';
  static const brandingSupplyChain = 'branding_supply_chain';
  static const brandingAnalytics = 'branding_analytics';
  static const brandingUptime = 'branding_uptime';
  static const brandingEncryption = 'branding_encryption';
  static const brandingSupport = 'branding_support';

  // ── ERP Dark Screens ──────────────────────────────────────────────────────
  static const String erpNavHome = 'erpNavHome';
  static const String erpNavCompany = 'erpNavCompany';
  static const String erpNavDailyMovement = 'erpNavDailyMovement';
  static const String erpNavDailyInvoices = 'erpNavDailyInvoices';
  static const String erpNavReports = 'erpNavReports';
  static const String erpRefresh = 'erpRefresh';
  static const String erpExport = 'erpExport';
  static const String erpReportsCount = 'erpReportsCount';
  static const String erpDailyMovementTitle = 'erpDailyMovementTitle';
  static const String erpDailyMovementSubtitle = 'erpDailyMovementSubtitle';
  static const String erpQuickActionsTitle = 'erpQuickActionsTitle';
  static const String erpReceiptVoucher = 'erpReceiptVoucher';
  static const String erpPaymentVoucher = 'erpPaymentVoucher';
  static const String erpJournalEntry = 'erpJournalEntry';
  static const String erpCoreModules = 'erpCoreModules';
  static const String erpPurchasesDescription = 'erpPurchasesDescription';
  static const String erpTaxInvoice = 'erpTaxInvoice';
  static const String erpTaxInvoiceDesc = 'erpTaxInvoiceDesc';
  static const String erpUploadInvoice = 'erpUploadInvoice';
  static const String erpUploadInvoiceDesc = 'erpUploadInvoiceDesc';
  static const String erpPreliminaryInvoiceApproval =
      'erpPreliminaryInvoiceApproval';
  static const String erpPreliminaryInvoiceApprovalDesc =
      'erpPreliminaryInvoiceApprovalDesc';
  static const String erpInvoiceAiBanner = 'erpInvoiceAiBanner';
  static const String erpBankSubtitle = 'erpBankSubtitle';
  static const String erpBankSaadRajhi = 'erpBankSaadRajhi';
  static const String erpBankAlAhliHumaid = 'erpBankAlAhliHumaid';
  static const String erpAccountNumberPattern = 'erpAccountNumberPattern';
  static const String erpDailyInvoicesTitle = 'erpDailyInvoicesTitle';
  static const String erpDailyInvoicesSubtitle = 'erpDailyInvoicesSubtitle';
  static const String erpGroupPurchasesPartners = 'erpGroupPurchasesPartners';
  static const String erpGroupExpensesTax = 'erpGroupExpensesTax';
  static const String erpTaxPurchases = 'erpTaxPurchases';
  static const String erpTaxPurchasesDesc = 'erpTaxPurchasesDesc';
  static const String erpPreliminaryInvoices = 'erpPreliminaryInvoices';
  static const String erpPreliminaryInvoicesDesc = 'erpPreliminaryInvoicesDesc';
  static const String erpCustomers = 'erpCustomers';
  static const String erpCustomersDesc = 'erpCustomersDesc';
  static const String erpSupplierMovements = 'erpSupplierMovements';
  static const String erpSupplierMovementsDesc = 'erpSupplierMovementsDesc';
  static const String erpTaxableExpenses = 'erpTaxableExpenses';
  static const String erpTaxableExpensesDesc = 'erpTaxableExpensesDesc';
  static const String erpTaxReturns = 'erpTaxReturns';
  static const String erpTaxReturnsDesc = 'erpTaxReturnsDesc';
  static const String erpTaxReturn = 'erpTaxReturn';
  static const String erpTaxReturnDesc = 'erpTaxReturnDesc';
  static const String erpWithdrawDepositing = 'erpWithdrawDepositing';
  static const String erpWithdrawDepositingDesc = 'erpWithdrawDepositingDesc';
  static const String erpCheckSigning = 'erpCheckSigning';
  static const String erpCheckSigningDesc = 'erpCheckSigningDesc';
  static const String erpGeneralJournalWithApproval =
      'erpGeneralJournalWithApproval';
  static const String erpGeneralJournalWithApprovalDesc =
      'erpGeneralJournalWithApprovalDesc';
  static const String erpReceiptVoucherWithApproval =
      'erpReceiptVoucherWithApproval';
  static const String erpReceiptVoucherWithApprovalDesc =
      'erpReceiptVoucherWithApprovalDesc';
  static const String erpPaymentVoucherWithApproval =
      'erpPaymentVoucherWithApproval';
  static const String erpPaymentVoucherWithApprovalDesc =
      'erpPaymentVoucherWithApprovalDesc';
  static const String erpTaxableExpensesWithApproval =
      'erpTaxableExpensesWithApproval';
  static const String erpTaxableExpensesWithApprovalDesc =
      'erpTaxableExpensesWithApprovalDesc';
  static const String erpPeriodicPreparation = 'erpPeriodicPreparation';
  static const String erpJournalPosting = 'erpJournalPosting';
  static const String erpJournalPostingDesc = 'erpJournalPostingDesc';
  static const String erpCancelPosting = 'erpCancelPosting';
  static const String erpCancelPostingDesc = 'erpCancelPostingDesc';
  static const String erpTrialBalanceSetup = 'erpTrialBalanceSetup';
  static const String erpTrialBalanceSetupDesc = 'erpTrialBalanceSetupDesc';
  static const String erpReportsOverline = 'erpReportsOverline';
  static const String erpReportsTitle = 'erpReportsTitle';
  static const String erpReportsMetric = 'erpReportsMetric';
  static const String erpCategoriesMetric = 'erpCategoriesMetric';
  static const String erpSearchReportsHint = 'erpSearchReportsHint';
  static const String erpSearchNoResultsTitle = 'erpSearchNoResultsTitle';
  static const String erpSearchNoResultsSubtitle = 'erpSearchNoResultsSubtitle';
  static const String erpDownloadReport = 'erpDownloadReport';
  static const String erpReportsCatAccounts = 'erpReportsCatAccounts';
  static const String erpReportsCatCostCenters = 'erpReportsCatCostCenters';
  static const String erpReportsCatAccountComparisons =
      'erpReportsCatAccountComparisons';
  static const String erpReportsCatCentersComparison =
      'erpReportsCatCentersComparison';
  static const String erpReportsCatAccountCentersComparison =
      'erpReportsCatAccountCentersComparison';
  static const String erpReportsCatJournal = 'erpReportsCatJournal';
  static const String erpReportsCatActivity = 'erpReportsCatActivity';
  static const String erpReportsCatCashVouchers = 'erpReportsCatCashVouchers';
  static const String erpReportsCatMaster = 'erpReportsCatMaster';
  static const String erpReportsCatLedger = 'erpReportsCatLedger';
  static const String erpReportsCatTrialBalance = 'erpReportsCatTrialBalance';
  static const String erpReportsCatConcluding = 'erpReportsCatConcluding';
  static const String erpReportsCatOperations = 'erpReportsCatOperations';
  static const String erpReportsCatTax = 'erpReportsCatTax';
  static const String erpReportsCatAdditional = 'erpReportsCatAdditional';
  static const String erpCompanyProfileTitle = 'erpCompanyProfileTitle';
  static const String erpCompanyProfileSubtitle = 'erpCompanyProfileSubtitle';
  static const String erpCompanyName = 'erpCompanyName';
  static const String erpCompanyNameEn = 'erpCompanyNameEn';
  static const String erpCompanyLocation = 'erpCompanyLocation';
  static const String erpChipCr = 'erpChipCr';
  static const String erpChipVat = 'erpChipVat';
  static const String erpChipConfig = 'erpChipConfig';
  static const String erpStatFiscalYear = 'erpStatFiscalYear';
  static const String erpStatFiscalYearEnds = 'erpStatFiscalYearEnds';
  static const String erpStatCurrency = 'erpStatCurrency';
  static const String erpCurrencySar = 'erpCurrencySar';
  static const String erpCurrencyFraction = 'erpCurrencyFraction';
  static const String erpStatTaxRate = 'erpStatTaxRate';
  static const String erpStatTaxPrevious = 'erpStatTaxPrevious';
  static const String erpSectionFiscalYear = 'erpSectionFiscalYear';
  static const String erpSectionJournalSettings = 'erpSectionJournalSettings';
  static const String erpSectionNationalAddress = 'erpSectionNationalAddress';
  static const String erpSectionTaxCommercial = 'erpSectionTaxCommercial';
  static const String erpFiscalYearStart = 'erpFiscalYearStart';
  static const String erpFiscalYearEnd = 'erpFiscalYearEnd';
  static const String erpFiscalYearMonths = 'erpFiscalYearMonths';
  static const String erpValueMonths = 'erpValueMonths';
  static const String erpJournalCurrency = 'erpJournalCurrency';
  static const String erpJournalFraction = 'erpJournalFraction';
  static const String erpJournalAutoUpdate = 'erpJournalAutoUpdate';
  static const String erpJournalCostCenters = 'erpJournalCostCenters';
  static const String erpJournalCostCentersValue = 'erpJournalCostCentersValue';
  static const String erpJournalConfigId = 'erpJournalConfigId';
  static const String erpEnabled = 'erpEnabled';
  static const String erpDisabled = 'erpDisabled';
  static const String erpAddressCity = 'erpAddressCity';
  static const String erpAddressCountry = 'erpAddressCountry';
  static const String erpAddressDistrict = 'erpAddressDistrict';
  static const String erpAddressStreet = 'erpAddressStreet';
  static const String erpAddressBuilding = 'erpAddressBuilding';
  static const String erpAddressPostal = 'erpAddressPostal';
  static const String erpAddressExtra = 'erpAddressExtra';
  static const String erpContactPhone = 'erpContactPhone';
  static const String erpContactEmail = 'erpContactEmail';
  static const String erpTaxNumber = 'erpTaxNumber';
  static const String erpCommercialRegistration = 'erpCommercialRegistration';
  static const String erpTaxRateLabel = 'erpTaxRateLabel';
  static const String erpPreviousTaxRate = 'erpPreviousTaxRate';
  static const String erpTaxPeriod = 'erpTaxPeriod';
  static const String erpTaxPeriodQuarterly = 'erpTaxPeriodQuarterly';
  static const String erpCityRiyadh = 'erpCityRiyadh';
  static const String erpCountrySaudi = 'erpCountrySaudi';
  static const String erpDistrictAlOlaya = 'erpDistrictAlOlaya';
  static const String erpStreetKingFahd = 'erpStreetKingFahd';
  static const String erpExportFormatsTooltip = 'erpExportFormatsTooltip';
  static const String erpReportCodePattern = 'erpReportCodePattern';
  static const String erpFormatExcel = 'erpFormatExcel';
  static const String erpFormatWord = 'erpFormatWord';
  static const String erpFormatExcelPro = 'erpFormatExcelPro';
}
