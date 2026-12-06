import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'in_app_page_card_widget.dart';

/// Entry point card for the in-app general-journal voucher editor.
///
/// Styled to match [TaxInvoiceCardWidget] so both in-app web pages feel like
/// the same kind of shortcut.
class GeneralJournalCardWidget extends StatelessWidget {
  const GeneralJournalCardWidget({super.key, required this.onTap});

  final VoidCallback onTap;

  static const Color accent = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return InAppPageCardWidget(
      accent: accent,
      icon: Icons.menu_book_rounded,
      title: isArabic ? 'اليومية العامة' : 'General Journal',
      subtitle: isArabic
          ? 'تحرير السندات والقيود داخل التطبيق'
          : 'Edit vouchers and entries inside the app',
      onTap: onTap,
    );
  }
}
