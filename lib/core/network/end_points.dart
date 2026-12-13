class EndPoints {
  static const String login = 'auth/login';
  static const String refreshToken = 'auth/refreshtoken';
  static const String logout = 'auth/logout';
  static const String users = 'users';
  static const String company = 'Company';
  static const String incomeAndExpensesChart =
      'Dashboard/IncomeAndExpensesChart';
  static const String salesAndReturnsChart = 'Dashboard/SalesAndReturnsChart';
  static const String chartOfAccountReport = 'Report/ChartOfAccountReport';
  static const String chartOfAccountMonthlyBalancesOrStatementReport =
      'Report/ChartOfAccountMonthlyBalancesOrStatementReport';
  static const String incomeAndExpenseSituationReport =
      'Report/IncomeAndExpenseSituationReport';
  static const String journalReport = 'Report/JournalReport';
  static const String journalSummarizedReport = 'Report/JournalSummarizedReport';
  static const String operationTracingReport = 'Report/OperationTracingReport';
  static const String generalJournalForLevelReport =
      'Report/GeneralJournalForLevelReport';
  static const String cashInCashOutVoucherReport =
      'Report/CashInCashOutVoucherReport';
  static const String checksDataReport = 'Report/ChecksDataReport';
  static const String checkVerificationReport =
      'Report/CheckVerificationReport';
  static const String indicatorDataStandardReport =
      'Report/IndicatorDataStandardReport';
  static const String indicatorDataAdditionReport =
      'Report/IndicatorDataAdditionReport';
  static const String withdrawAndDepositingVoucherReport =
      'Report/WithdrawandDepositingVoucherReport';
  static const String activityReport = 'Report/VigorReport';
  static const String masterAccountsOrCentersReport =
      'Report/MasterAccountsOrCentersReport';
  static const String centerOnCenterAnalysisReport =
      'Report/CenterOnCenterAnalysisReport';
  static const String financialStatementsReport =
      'Report/FinancialStatementsReport';
  static const String additionalFinalReport = 'Report/AdditionalFinalReport';
  static const String expensesWithVatReport = 'Report/ExpensesWithVatReport';
  static const String ledgerReport = 'Report/LedgerReport';
  static const String ledgerReportForAllAccounts =
      'Report/LedgerReportForAllAccounts';
  static const String ledgerReportForAssistantAccounts =
      'Report/LedgerReportForAssistantAccounts';
  static const String accountCentersAnalyticalDetailsReport =
      'Report/AccountCentersAnalyticalDetailsReport';
  static const String accountCentersAnalyticalGroupsReport =
      'Report/AccountCentersAnalyticalGroupsReport';
  static const String integratedVouchersStatusReport =
      'Report/IntegratedVouchersStatusReport';
  static const String statusOfTheDailyTransacitionsReport =
      'Report/StatusOfTheDailyTransacitionsReport';
  static const String testIntegrationVoucherReport =
      'Report/TestIntegrationVoucherReport';
  static const String ledgerReportForMainAccounts =
      'Report/LedgerReportForMainAccounts';
  static const String ledgerReportPerUsers = 'Report/LedgerReportPerUsers';
  static const String trialBalanceByCategoriesReport =
      'Report/TrialBalanceByCategoriesReport';
  static const String trialBalanceReport = 'Report/TrialBalanceReport';
  static const String trialBalancesReportForPeriod =
      'Report/TrialBalancesReportForPeriod';
  static const String accountCentersTrialBalancesReport =
      'Report/AccountCentersTrialBalancesReport';
  static const String costCentersReport = 'Report/CostCentersReport';
  static const String centersMonthlyBalanceReport =
      'Report/CentersMonthlyBalanceReport';
  static const String costCentersTransactionReport =
      'Report/CostCentersTransactionReport';
  static const String costCentersTransactionAnnualReport =
      'Report/CostCentersTransactionAnnualReport';
  static const String costCentersProjectsReport =
      'Report/CostCentersProjectsReport';
  static const String purchaseOfProjectsReport = 'Report/PurchaseOfProjectsReport';
  static const String accountCentersSummaryForMainAccountsReport =
      'Report/AccountCentersSummaryForMainAccountsReport';
  static const String accountStatementReport = 'Report/AccountStatementReport';
  static const String salesWithVatReport = 'Report/SalesWithVatReport';
  static const String purchasesWithVatReport = 'Report/PurchasesWithVatReport';
  static const String customerSupplierNotificationsReport =
      'Report/CustomerSupplierNotificationsReport';
  static const String invoicesApprovedStatusReport =
      'Report/InvoicesApprovedStatusReport';
  static const String monthlyAccountComparisonReport =
      'Report/MonthlyAccountComparsionReport';
  static const String accountsComparsionReport =
      'Report/AccountsComparsionReport';
  static const String monthlyCostCentersComparisonReport =
      'Report/MonthlyCostCentersComparsionReport';
  static const String centersComparisonReport =
      'Report/CentersComparsionReport';
  static const String accountsCentersComparisonReport =
      'Report/AccountsCentersComparisonReport';
  static const String currenciesReport = 'Report/CurrenciesReport';
  static const String chartOfAccountLight = 'ChartOfAccount/GetLight';
  static const String chartOfAccount = 'ChartOfAccount/Get';
  static const String accountCategoryLight = 'AccCat/GetLight';
  static const String centerCategory = 'CenterCat/Get';
  static const String assistantCode = 'AssistantCode/Get';
  static const String currencyDataLight = 'CurrencyData/GetLight';
  static const String customerDatumLight = 'CustomerDatum/GetLight';
  static const String costCenterLight = 'CostCenter/Get';
  static const String cashVoucherLight = 'CashVoucher/GetLight';
  static const String banksData = 'BanksData/Get';
  static const String banksDataLight = 'BanksData/GetLight';
  static const String vatReturnGet = 'VatReturn/Get';
  static const String vatReturnReport = 'Report/VatReturnReport';
  static String detailsUser(int id) => '$users/$id';
}
