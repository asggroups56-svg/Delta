import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/custom_widgets/in_app_web_view.dart';
import 'package:my_template/core/network/contants.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/reports/presentation/view/widget/fullscreen_pdf_viewer_screen.dart';
import 'package:open_file/open_file.dart';

class TaxInvoiceWebViewScreen extends StatefulWidget {
  const TaxInvoiceWebViewScreen({super.key});

  @override
  State<TaxInvoiceWebViewScreen> createState() =>
      _TaxInvoiceWebViewScreenState();
}

class _TaxInvoiceWebViewScreenState extends State<TaxInvoiceWebViewScreen> {
  final InAppWebViewHandle _webViewHandle = InAppWebViewHandle();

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
      host: Constants.webHost,
      port: Constants.webPort,
      path: '/SalPurcHead',
    );
  }

  Future<void> _printCurrentPage() async {
    var opened = false;
    try {
      opened = await _webViewHandle.printCurrentPage();
    } catch (error) {
      opened = false;
    }
    if (opened || !mounted) return;
    final isArabic = context.locale.languageCode == 'ar';
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'انتظر حتى يتم تحميل الفاتورة ثم حاول مرة أخرى'
              : 'Wait for the invoice to finish loading, then try again',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final title = isArabic ? 'الفاتورة الضريبية' : 'Tax Invoice';
    final token = _getCleanToken();
    return Scaffold(
      backgroundColor: AppColor.scaffoldColor(context),
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: AppColor.scaffoldColor(context),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: isArabic ? 'طباعة / حفظ PDF' : 'Print / Save PDF',
            onPressed: _printCurrentPage,
            icon: const Icon(Icons.print_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: InAppWebView(
          uri: InAppWebView.withTokenQuery(_buildInvoiceUri(), token),
          handle: _webViewHandle,
          headers: {if (token.isNotEmpty) 'Authorization': 'Bearer $token'},
          onDownload: (context, file, suggestedName) async {
            if (suggestedName.toLowerCase().endsWith('.pdf')) {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => FullscreenPdfViewerScreen(
                    file: file,
                    title: title,
                    reportName: suggestedName,
                  ),
                ),
              );
            } else {
              await OpenFile.open(file.path);
            }
          },
        ),
      ),
    );
  }
}
