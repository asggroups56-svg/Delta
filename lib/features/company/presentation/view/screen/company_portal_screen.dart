import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/cache/shared_pref/shared_pref.dart';
import '../../../../../core/custom_widgets/in_app_web_view.dart';
import '../../../../../core/theme/app_colors.dart';

class CompanyPortalScreen extends StatelessWidget {
  const CompanyPortalScreen({super.key});

  static final Uri _portalUri = Uri.parse(
    'https://delta-icloud.com:5002/Auth/Login?ReturnUrl=%2F',
  );

  static Map<String, String> _getAuthHeaders() {
    final storedToken = CacheHelper.sharedPreferences
        .getString(CacheHelper.authTokenKey)
        ?.trim();
    final token = (storedToken ?? '')
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
        .trim();

    return {if (token.isNotEmpty) 'Authorization': 'Bearer $token'};
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final title = isArabic ? 'بوابة المنشأة' : 'Company Portal';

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
        child: InAppWebView(uri: _portalUri, headers: _getAuthHeaders()),
      ),
    );
  }
}
