import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:my_template/core/cache/shared_pref/shared_pref.dart';
import 'package:my_template/core/custom_widgets/in_app_web_view.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/reports/presentation/view/widget/fullscreen_pdf_viewer_screen.dart';
import 'package:open_file/open_file.dart';

/// In-app editor for the three cash-voucher kinds:
/// 1 = receipt vouchers, 2 = payment vouchers, 3 = taxable expenses.
class CashVoucherWebViewScreen extends StatefulWidget {
  const CashVoucherWebViewScreen({super.key, required this.voucherType});

  /// `voucherType` query value understood by `CashVoucher/Edit`.
  final int voucherType;

  /// Voucher editor address for [voucherType]; `withApproval=false` opens it
  /// without the approval workflow.
  static Uri buildVoucherUri(int voucherType, {bool withApproval = false}) {
    return Uri(
      scheme: 'https',
      host: 'delta-icloud.com',
      port: 5002,
      path: '/CashVoucher/Edit',
      queryParameters: {
        'voucherType': '$voucherType',
        'withApproval': '$withApproval',
      },
    );
  }

  /// Visible title for [voucherType], used by the app bar.
  static String titleFor(int voucherType, {required bool isArabic}) {
    return switch (voucherType) {
      1 => isArabic ? 'سندات القبض' : 'Receipt Vouchers',
      2 => isArabic ? 'سندات الصرف' : 'Payment Vouchers',
      3 => isArabic ? 'مصروفات خاضعة للضريبة' : 'Taxable Expenses',
      _ => isArabic ? 'سندات النقدية' : 'Cash Vouchers',
    };
  }

  @override
  State<CashVoucherWebViewScreen> createState() =>
      _CashVoucherWebViewScreenState();
}

class _CashVoucherWebViewScreenState extends State<CashVoucherWebViewScreen> {
  final InAppWebViewHandle _webViewHandle = InAppWebViewHandle();

  static String _getCleanToken() {
    final storedToken = CacheHelper.sharedPreferences
        .getString(CacheHelper.authTokenKey)
        ?.trim();
    return (storedToken ?? '')
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
        .trim();
  }

  String get _title {
    final isArabic = context.locale.languageCode == 'ar';
    return CashVoucherWebViewScreen.titleFor(
      widget.voucherType,
      isArabic: isArabic,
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
              ? 'انتظر حتى يتم تحميل الصفحة ثم حاول مرة أخرى'
              : 'Wait for the page to finish loading, then try again',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final token = _getCleanToken();
    final title = _title;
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
          uri: CashVoucherWebViewScreen.buildVoucherUri(widget.voucherType),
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
