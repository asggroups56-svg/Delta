import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/features/daily_invoices/data/models/daily_invoice_models.dart';

/// Card grouping the daily-invoice navigation tiles with hairline dividers.
class InvoiceGroupCard extends StatelessWidget {
  final List<DailyInvoiceItemData> items;
  final ValueChanged<DailyInvoiceItemData> onItemTap;

  const InvoiceGroupCard({
    super.key,
    required this.items,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return ErpCard(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: AppColor.erpBorder(context),
              ),
            NavTile(
              icon: items[i].icon,
              accent: items[i].accent.resolve(context),
              title: items[i].titleKey.tr(),
              subtitle: items[i].subtitleKey.tr(),
              onTap: () => onItemTap(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}
