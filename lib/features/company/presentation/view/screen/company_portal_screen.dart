import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../widget/company_portal_webview.dart';

class CompanyPortalScreen extends StatelessWidget {
  const CompanyPortalScreen({super.key});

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
      body: SafeArea(top: false, child: const CompanyPortalWebView()),
    );
  }
}
