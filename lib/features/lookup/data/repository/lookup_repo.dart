import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_consumer.dart';
import '../../../../core/network/end_points.dart';
import '../../../home/data/models/banks_data_model.dart';
import '../models/accounts_tree_model.dart';
import '../models/assistant_code_light_model.dart';
import '../models/assistant_code_tree_model.dart';
import '../models/chart_of_account_light_model.dart';
import '../models/cash_voucher_light_model.dart';
import '../models/category_light_model.dart';
import '../models/cost_center_light_model.dart';
import '../models/currency_data_light_model.dart';
import '../models/customer_datum_light_model.dart';

abstract interface class LookupRepo {
  Future<Either<Failure, CategoryLightResponse>> getAccountCategoriesLight({
    required String languageCode,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  });

  Future<Either<Failure, CategoryLightResponse>> getCenterCategories({
    required String languageCode,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  });

  Future<Either<Failure, AssistantCodeLightResponse>> getAssistantCode({
    required String languageCode,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  });

  Future<Either<Failure, AssistantCodesTreeResponse>> getAssistantCodesTree({
    required String languageCode,
    int? assCode,
    int? mainAccountNo,
    String? assName,
    int? accountType,
    int? accountLevel,
    int page = 1,
    int pageSize = 10,
  });

  Future<Either<Failure, ChartOfAccountLightResponse>> getChartOfAccountLight({
    required String languageCode,
    num? fromAccountNo,
    num? toAccountNo,
    int? accountType,

    int? accountLevel,
    bool includeAccountRangeFields = true,
    bool? includeAccountsHasCostCenters = true,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  });

  /// Loads the chart-of-accounts hierarchy used by the organization page.
  ///
  /// The API accepts the filters below and returns a flat page that the
  /// repository/model converts into a tree.
  Future<Either<Failure, AccountsTreeResponse>> getAccountsTree({
    required String languageCode,
    int? accountNo,
    String? accountName,
    int? accountType,
    int? accountLevel,
    int page = 1,
    int pageSize = 10,
  });

  Future<Either<Failure, CustomerDatumLightResponse>> getCustomerDatumLight({
    required String languageCode,
    required int custSuppType, // 1 = customers, 2 = suppliers
    String? searchWord,
    int page = 1,
    int pageSize = 50,
  });

  Future<Either<Failure, CurrencyDataLightResponse>> getCurrencyDataLight({
    required String languageCode,
  });

  Future<Either<Failure, CostCenterLightResponse>> getCostCenterLight({
    required String languageCode,
    int? centerType,
    int? centerKind,
    int? centerLevel,
    int? accountType,
    String? idAsString,
    String? searchWord,
    int page = 1,
    int pageSize = 20,
  });

  /// Loads the flat cost-center rows used to build the cost-center tree on the
  /// Accounts page. Mirrors the `CostCenter/Get` request shape.
  Future<Either<Failure, CostCentersTreeResponse>> getCostCentersTree({
    required String languageCode,
    int? costCenterNo,
    String? centerName,
    int? centerType,
    int? centerLevel,
    int centerKind = 0,
    int page = 1,
    int pageSize = 10,
  });

  Future<Either<Failure, CashVoucherLightResponse>> getCashVoucherLight({
    required String languageCode,
    required int voucherType,
    String? idAsString,
    String? searchWord,
    bool? withApproval,
    int page = 1,
    int? pageSize,
  });

  Future<Either<Failure, List<BANKSDATAModel>>> getBanksDataLight({
    required String languageCode,
    String? idAsString,
    String? searchWord,
    int page = 1,
    int pageSize = 3,
  });

  Future<Either<Failure, List<BANKSDATAModel>>> getBanksData({
    required String languageCode,
    int? bankCode,
    String? bankName,
    int page = 1,
    int pageSize = 10,
  });
}

class LookupRepoImpl implements LookupRepo {
  final ApiConsumer apiConsumer;

  LookupRepoImpl(this.apiConsumer);

  @override
  Future<Either<Failure, CategoryLightResponse>> getAccountCategoriesLight({
    required String languageCode,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  }) => _getCategories(
    endpoint: EndPoints.accountCategoryLight,
    languageCode: languageCode,
    searchWord: searchWord,
    page: page,
    pageSize: pageSize,
  );

  @override
  Future<Either<Failure, CategoryLightResponse>> getCenterCategories({
    required String languageCode,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  }) => _getCategories(
    endpoint: EndPoints.centerCategory,
    languageCode: languageCode,
    searchWord: searchWord,
    page: page,
    pageSize: pageSize,
  );

  Future<Either<Failure, CategoryLightResponse>> _getCategories({
    required String endpoint,
    required String languageCode,
    required String? searchWord,
    required int page,
    required int pageSize,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          endpoint,
          body: {
            'idAsString': null,
            'SearchWord': searchWord,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return CategoryLightResponse.fromJson(response);
      },
    );
  }

  @override
  Future<Either<Failure, AssistantCodeLightResponse>> getAssistantCode({
    required String languageCode,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.assistantCode,
          body: {
            'idAsString': null,
            'SearchWord': searchWord,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return AssistantCodeLightResponse.fromJson(response);
      },
    );
  }

  @override
  Future<Either<Failure, AssistantCodesTreeResponse>> getAssistantCodesTree({
    required String languageCode,
    int? assCode,
    int? mainAccountNo,
    String? assName,
    int? accountType,
    int? accountLevel,
    int page = 1,
    int pageSize = 10,
  }) {
    return handleDioRequest(
      request: () async {
        final trimmedName = assName?.trim();
        final response = await apiConsumer.post(
          EndPoints.assistantCode,
          body: <String, dynamic>{
            'AssCode': assCode,
            'MainAccountNo': mainAccountNo,
            'AssName': (trimmedName != null && trimmedName.isNotEmpty)
                ? trimmedName
                : null,
            'AccountType': accountType,
            'AccountLevel': accountLevel,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return AssistantCodesTreeResponse.fromJson(response);
      },
    );
  }

  @override
  Future<Either<Failure, ChartOfAccountLightResponse>> getChartOfAccountLight({
    required String languageCode,
    num? fromAccountNo,
    num? toAccountNo,
    int? accountType,
    int? accountLevel,
    bool includeAccountRangeFields = true,
    bool? includeAccountsHasCostCenters = true,
    String? searchWord,
    int page = 1,
    int pageSize = 100,
  }) {
    return handleDioRequest(
      request: () async {
        // Single source of truth for account-to-account selection across every
        // report: always `ChartOfAccount/GetLight`, never a report endpoint.
        final body = <String, dynamic>{
          'idAsString': null,
          'SearchWord': searchWord,
          'page': page.toString(),
          'pageSize': pageSize.toString(),
        };
        if (includeAccountRangeFields) {
          body['FromAccountNo'] = fromAccountNo;
          body['ToAccountNo'] = toAccountNo;
        }
        if (includeAccountsHasCostCenters != null) {
          body['IncludeAccountsHasCostCenters'] = includeAccountsHasCostCenters;
        }
        // Only include optional filters the caller selected.
        if (accountType != null) body['AccountType'] = accountType;
        if (accountLevel != null) body['AccountLevel'] = accountLevel;

        final response = await apiConsumer.post(
          EndPoints.chartOfAccountLight,
          body: body,
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return ChartOfAccountLightResponse.fromJson(
          response as Map<String, dynamic>,
        );
      },
    );
  }

  @override
  Future<Either<Failure, AccountsTreeResponse>> getAccountsTree({
    required String languageCode,
    int? accountNo,
    String? accountName,
    int? accountType,
    int? accountLevel,
    String? searchWord,
    String?EaccountName,
    int page = 1,
    int pageSize = 10,
  }) {
    // The API does not expose a dedicated `ChartOfAccount/AccountsTree` route
    // (it returns 404). The web chart is built from `ChartOfAccount/GetLight`,
    // so request the same flat rows here and build the hierarchy client-side.
    return handleDioRequest(
      request: () async {
        final trimmedName = accountName?.trim();
        final response = await apiConsumer.post(
          EndPoints.chartOfAccount,
          body: <String, dynamic>{
            'AccountNo': accountNo,
            'AccountName': (trimmedName != null && trimmedName.isNotEmpty)
                ? trimmedName
                : null,
            if (languageCode == 'en') 'EaccountName': null,
            'AccountType': accountType,
            'AccountLevel': accountLevel,
            'SearchWord': null,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
            'EaccountName': EaccountName,
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return AccountsTreeResponse.fromJson(response as Map<String, dynamic>);
      },
    );
  }

  @override
  Future<Either<Failure, CustomerDatumLightResponse>> getCustomerDatumLight({
    required String languageCode,
    required int custSuppType,
    String? searchWord,
    int page = 1,
    int pageSize = 50,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.customerDatumLight,
          body: {
            'CustSuppType': custSuppType,
            'idAsString': null,
            'SearchWord': searchWord,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return CustomerDatumLightResponse.fromJson(
          response as Map<String, dynamic>,
        );
      },
    );
  }

  @override
  Future<Either<Failure, CurrencyDataLightResponse>> getCurrencyDataLight({
    required String languageCode,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.currencyDataLight,
          body: {
            'idAsString': null,
            'SearchWord': null,
            'page': '1',
            'pageSize': '3',
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return CurrencyDataLightResponse.fromJson(response);
      },
    );
  }

  @override
  Future<Either<Failure, CostCenterLightResponse>> getCostCenterLight({
    required String languageCode,
    int? centerType,
    int? centerKind,
    int? centerLevel,
    int? accountType,
    String? idAsString,
    String? searchWord,
    int page = 1,
    int pageSize = 20,
  }) {
    return handleDioRequest(
      request: () async {
        final body = <String, dynamic>{
          'idAsString': idAsString,
          'SearchWord': searchWord,
          'page': page.toString(),
          'pageSize': pageSize.toString(),
        };
        // `centerType`/`centerKind` and the level/account filters are optional
        // and mutually independent, so only include what was requested.
        if (centerType != null) body['centerType'] = centerType;
        if (centerKind != null) body['centerKind'] = centerKind;
        if (centerLevel != null) body['CenterLevel'] = centerLevel;
        if (accountType != null) body['AccountType'] = accountType;

        final response = await apiConsumer.post(
          EndPoints.costCenterLight,
          body: body,
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return CostCenterLightResponse.fromJson(
          response as Map<String, dynamic>,
        );
      },
    );
  }

  @override
  Future<Either<Failure, CostCentersTreeResponse>> getCostCentersTree({
    required String languageCode,
    int? costCenterNo,
    String? centerName,
    int? centerType,
    int? centerLevel,
    int centerKind = 0,
    int page = 1,
    int pageSize = 10,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.costCenterLight,
          body: <String, dynamic>{
            'CostCenterNo': costCenterNo,
            'CenterName': centerName,
            'CenterType': centerType,
            'CenterLevel': centerLevel,
            'CenterKind': centerKind,
            'SearchWord': null,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return CostCentersTreeResponse.fromJson(
          response as Map<String, dynamic>,
        );
      },
    );
  }

  @override
  Future<Either<Failure, CashVoucherLightResponse>> getCashVoucherLight({
    required String languageCode,
    required int voucherType,
    String? idAsString,
    String? searchWord,
    bool? withApproval,
    int page = 1,
    int? pageSize,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.cashVoucherLight,
          body: {
            'VoucherType': voucherType,
            'idAsString': idAsString,
            'SearchWord': searchWord,
            'withApproval': withApproval,
            'page': page.toString(),
            'pageSize': (pageSize ?? (voucherType == 2 ? 10 : 30)).toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return CashVoucherLightResponse.fromJson(response);
      },
    );
  }

  @override
  Future<Either<Failure, List<BANKSDATAModel>>> getBanksDataLight({
    required String languageCode,
    String? idAsString,
    String? searchWord,
    int page = 1,
    int pageSize = 3,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.banksDataLight,
          body: {
            'idAsString': idAsString,
            'SearchWord': searchWord,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return BANKSDATAModel.listFromResponse(response);
      },
    );
  }

  @override
  Future<Either<Failure, List<BANKSDATAModel>>> getBanksData({
    required String languageCode,
    int? bankCode,
    String? bankName,
    int page = 1,
    int pageSize = 10,
  }) {
    return handleDioRequest(
      request: () async {
        final response = await apiConsumer.post(
          EndPoints.banksData,
          body: {
            'bankCode': bankCode,
            'bankName': bankName,
            'page': page.toString(),
            'pageSize': pageSize.toString(),
          },
          options: Options(
            headers: {'Accept-Language': languageCode == 'ar' ? 'ar' : 'en'},
          ),
        );
        return BANKSDATAModel.listFromResponse(response);
      },
    );
  }
}
