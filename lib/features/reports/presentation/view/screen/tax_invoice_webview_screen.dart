import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/custom_widgets/in_app_web_view.dart';
import 'package:my_template/core/theme/app_colors.dart';

class TaxInvoiceWebViewScreen extends StatelessWidget {
  const TaxInvoiceWebViewScreen({super.key});

  static String _getCleanToken() {
    final storedToken = CacheHelper.sharedPreferences
        .getString(CacheHelper.authTokenKey)
        ?.trim();
    return (storedToken ?? '')
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
        .trim();
  }

  static Uri _buildInvoiceUri() {
    return Uri(
      scheme: 'https',
      host: 'delta-icloud.com',
      port: 5002,
      path: '/SalPurcHead',
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = context.locale.languageCode == 'ar'
        ? 'الفاتورة الضريبية'
        : 'Tax Invoice';
    final token = _getCleanToken();
     print('Token: $token');
    return Scaffold(
      backgroundColor: AppColor.scaffoldColor(context),
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: AppColor.scaffoldColor(context),
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: InAppWebView(
          uri: _buildInvoiceUri(),
          headers: {if (token.isNotEmpty) 'Authorization': 'Bearer $token'},
        ),
      ),
    );
  }
}
