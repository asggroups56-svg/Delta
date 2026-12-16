import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/services/gemini_invoice_ocr_service.dart';
import 'package:my_template/core/theme/app_colors.dart';

/// Displays one or more scanned invoice pages in a clean ERP invoice layout
/// with per-page navigation, dynamic header fields, and a line-items table.
class ScannedInvoicePreviewWidget extends StatefulWidget {
  final List<GeminiInvoiceOcrResult> pages;
  final String title;

  const ScannedInvoicePreviewWidget({
    super.key,
    required this.pages,
    this.title = 'تفاصيل الفاتورة',
  });

  @override
  State<ScannedInvoicePreviewWidget> createState() =>
      _ScannedInvoicePreviewWidgetState();
}

class _ScannedInvoicePreviewWidgetState
    extends State<ScannedInvoicePreviewWidget> {
  int _selectedPage = 0;
  int _selectedItem = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.pages.isEmpty) return const SizedBox.shrink();

    final safeIndex = _selectedPage.clamp(0, widget.pages.length - 1);
    final page = widget.pages[safeIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = AppColor.borderColor(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final muted = AppColor.darkTextColor(context);
    final primary = AppColor.primaryColor(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: border.withValues(alpha: isDark ? 0.6 : 0.85)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── ERP Invoice Header ───────────────────────────────────────────
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: isDark ? 0.16 : 0.06),
              border: Border(
                bottom: BorderSide(
                  color: border.withValues(alpha: isDark ? 0.5 : 0.75),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt_long_rounded, size: 20.r, color: primary),
                    Gap(8.w),
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    '${page.fields.length} حقل • ${page.items.length} صنف',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: primary,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Multi-Page Selector (when > 1 page) ──────────────────────────
          if (widget.pages.length > 1)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColor.cardSurfaceColor(context),
                border: Border(
                  bottom: BorderSide(
                    color: border.withValues(alpha: isDark ? 0.4 : 0.6),
                  ),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(widget.pages.length, (i) {
                    final selected = i == safeIndex;
                    return Padding(
                      padding: EdgeInsetsDirectional.only(end: 8.w),
                      child: InkWell(
                        onTap: () => setState(() => _selectedPage = i),
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? primary : AppColor.cardColor(context),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: selected
                                  ? primary
                                  : border.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Text(
                            'صفحة ${i + 1}',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : foreground,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

          // ── Dynamic Header/Summary Fields (Key on top, Value below) ──────
          if (page.fields.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(14.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < page.fields.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 18.h,
                        thickness: 0.8,
                        color: border.withValues(alpha: isDark ? 0.35 : 0.5),
                      ),
                    _buildKeyValueBlock(
                      context,
                      label: page.fields.keys.elementAt(i),
                      value: page.fields.values.elementAt(i)?.toString() ?? '',
                      muted: muted,
                      foreground: foreground,
                    ),
                  ],
                ],
              ),
            ),

          // ── Each Item in its own Page/Tab (Key on top, Value below) ──────
          if (page.items.isNotEmpty) ...[
            Divider(
              height: 1,
              color: border.withValues(alpha: isDark ? 0.5 : 0.75),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 8.h),
              child: Text(
                'الأصناف (${page.items.length})',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(page.items.length, (i) {
                    final safeItem = _selectedItem.clamp(
                      0,
                      page.items.length - 1,
                    );
                    final selected = i == safeItem;
                    return Padding(
                      padding: EdgeInsetsDirectional.only(end: 8.w),
                      child: InkWell(
                        onTap: () => setState(() => _selectedItem = i),
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? primary
                                : AppColor.cardSurfaceColor(context),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: selected
                                  ? primary
                                  : border.withValues(alpha: 0.8),
                            ),
                          ),
                          child: Text(
                            'صنف ${i + 1}',
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : foreground,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(14.r),
              child: _buildSelectedItemCard(
                context,
                page.items[_selectedItem.clamp(0, page.items.length - 1)],
                muted: muted,
                foreground: foreground,
                border: border,
                isDark: isDark,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKeyValueBlock(
    BuildContext context, {
    required String label,
    required String value,
    required Color muted,
    required Color foreground,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            color: muted,
            fontFamily: 'Tajawal',
          ),
        ),
        Gap(4.h),
        Text(
          value.isEmpty ? '-' : value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: foreground,
            fontFamily: 'Tajawal',
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedItemCard(
    BuildContext context,
    Map<String, dynamic> item, {
    required Color muted,
    required Color foreground,
    required Color border,
    required bool isDark,
  }) {
    final entries = item.entries.toList();
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: border.withValues(alpha: isDark ? 0.45 : 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0)
              Divider(
                height: 16.h,
                thickness: 0.7,
                color: border.withValues(alpha: isDark ? 0.35 : 0.5),
              ),
            _buildKeyValueBlock(
              context,
              label: entries[i].key,
              value: entries[i].value?.toString() ?? '',
              muted: muted,
              foreground: foreground,
            ),
          ],
        ],
      ),
    );
  }
}
