import 'package:easy_localization/easy_localization.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/erp_ui/erp_ui.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/app_locale_key.dart';
import 'package:my_template/features/reports/presentation/view/cubit/reports_hub_cubit.dart';
import 'package:my_template/features/reports/presentation/view/cubit/reports_hub_state.dart';
import 'package:my_template/features/reports/presentation/view/widget/reports_catalog_data.dart';
import 'package:my_template/features/reports/presentation/view/widget/reports_export_bottom_sheet.dart';
import 'package:my_template/features/reports/presentation/view/widget/reports_export_handler_mixin.dart';
import 'package:my_template/features/reports/presentation/view/widget/reports_hub_widgets.dart';
import 'package:my_template/features/reports/presentation/view/widget/reports_preview_area_widget.dart';
import 'package:my_template/features/reports/presentation/view/widget/reports_screen_widgets.dart'
    hide ReportsSearchFieldWidget, ReportsEmptyStateWidget;
import 'package:my_template/features/reports/presentation/view/widget/reports_table_item_widget.dart';

/// Dark-themed Reports & Analytics hub: 78 reports grouped into 15 collapsible
/// categories with live search, preview and export.
class ReportsScreen extends StatefulWidget {
  final VoidCallback? onToggleLanguage;

  const ReportsScreen({super.key, this.onToggleLanguage});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with ReportsExportHandlerMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late final ReportsHubCubit _hubCubit;

  @override
  void initState() {
    super.initState();
    _hubCubit = ReportsHubCubit();
  }

  Future<void> _toggleLanguage() async {
    if (widget.onToggleLanguage != null) {
      widget.onToggleLanguage!();
      return;
    }
    final next = context.locale.languageCode == 'ar' ? 'en' : 'ar';
    await context.setLocale(Locale(next));
    if (mounted) setState(() {});
  }

  String _normalizeSearchText(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u0652\u0670]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }

  void _onSearchChanged(String value) {
    _hubCubit.updateQuery(value, categoryKeys: ReportsCatalogData.categoryKeys);
  }

  void _clearSearch() {
    _searchController.clear();
    _hubCubit.clearQuery();
  }

  void _showExportModal() {
    ReportsExportBottomSheet.show(context, onExportReport: handleExportReport);
  }

  @override
  void dispose() {
    _hubCubit.close();
    _searchFocusNode.dispose();
    _searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  List<ReportsCategorySectionData> _filterSections(
    List<ReportsCategorySectionData> allSections,
    String query,
  ) {
    final normalizedQuery = _normalizeSearchText(query);
    if (normalizedQuery.isEmpty) return allSections;

    final filtered = <ReportsCategorySectionData>[];
    for (final section in allSections) {
      final categoryMatches = _normalizeSearchText(
        section.title,
      ).contains(normalizedQuery);

      final reports = section.reports.where((statement) {
        if (categoryMatches) return true;
        final title = _normalizeSearchText(statement['title'] as String);
        final description = _normalizeSearchText(
          statement['desc'] as String? ?? '',
        );
        final code = _normalizeSearchText(
          statement['reportName'] as String? ?? '',
        );
        return title.contains(normalizedQuery) ||
            description.contains(normalizedQuery) ||
            code.contains(normalizedQuery);
      }).toList();

      if (reports.isEmpty) continue;
      filtered.add(
        ReportsCategorySectionData(
          id: section.id,
          key: section.key,
          title: section.title,
          icon: section.icon,
          accent: section.accent,
          reports: reports,
        ),
      );
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReportsHubCubit>.value(
      value: _hubCubit,
      child: BlocBuilder<ReportsHubCubit, ReportsHubState>(
        builder: (context, hubState) {
          final statements = ReportsCatalogData.getStatements(context);
          final allSections = ReportsCatalogData.buildCategorySections(
            context,
            statements,
          );
          final visibleSections = _filterSections(allSections, hubState.query);
          final hasPreview =
              previewKind != ReportPreviewKind.none || isGenerating;

          return Scaffold(
            backgroundColor: AppColor.erpBackground(context),
            body: Column(
              children: [
                AppHeader(
                  icon: Icons.analytics_rounded,
                  overline: AppLocaleKey.erpReportsOverline.tr(),
                  title: AppLocaleKey.erpReportsTitle.tr(),
                  actions: [
                    ErpActionButton(
                      icon: Icons.translate_rounded,
                      tooltip: AppLocaleKey.changeLanguage.tr(),
                      onTap: _toggleLanguage,
                    ),
                  ],
                ),
                Expanded(
                  child: CustomScrollView(
                    controller: scrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
                          child: ReportsSummaryCard(
                            reportCount: statements.length,
                            categoryCount: allSections.length,
                            reportLabel: AppLocaleKey.erpReportsMetric.tr(),
                            categoryLabel: AppLocaleKey.erpCategoriesMetric
                                .tr(),
                            exportLabel: AppLocaleKey.erpExport.tr(),
                            onExport: _showExportModal,
                          ),
                        ),
                      ),
                      if (hasPreview)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(top: 12.h),
                            child: ReportsPreviewAreaWidget(
                              previewKind: previewKind,
                              isGenerating: isGenerating,
                              pdfFile: pdfFile,
                              previewTitle: previewTitle,
                              onClosePreview: closePreview,
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                          child: ReportsSearchFieldWidget(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            hintText: AppLocaleKey.erpSearchReportsHint.tr(
                              namedArgs: {'count': '${statements.length}'},
                            ),
                            onChanged: _onSearchChanged,
                            onClear: _clearSearch,
                          ),
                        ),
                      ),
                      if (visibleSections.isEmpty)
                        SliverToBoxAdapter(
                          child: ReportsEmptyStateWidget(
                            title: AppLocaleKey.erpSearchNoResultsTitle.tr(),
                            subtitle: AppLocaleKey.erpSearchNoResultsSubtitle
                                .tr(),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                          sliver: SliverList.builder(
                            itemCount: visibleSections.length,
                            itemBuilder: (context, index) {
                              final section = visibleSections[index];
                              final expanded = hubState.isExpanded(section.key);
                              return Padding(
                                padding: EdgeInsets.only(bottom: 10.h),
                                child: ExpandableCard(
                                  icon: section.icon,
                                  accent: section.accent,
                                  title: section.title,
                                  subtitle: AppLocaleKey.erpReportsCount.tr(
                                    namedArgs: {
                                      'count': '${section.reports.length}',
                                    },
                                  ),
                                  expanded: expanded,
                                  onToggle: () =>
                                      _hubCubit.toggleCategory(section.key),
                                  contentPadding: EdgeInsets.fromLTRB(
                                    10.w,
                                    8.h,
                                    10.w,
                                    10.h,
                                  ),
                                  child: Column(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < section.reports.length;
                                        i++
                                      ) ...[
                                        if (i > 0) Gap(6.h),
                                        _buildReportItem(
                                          context,
                                          section.reports[i],
                                          hubState.query,
                                          isSelected: false,
                                          onSelect: () {},
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      SliverToBoxAdapter(child: Gap(24.h)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportItem(
    BuildContext context,
    Map<String, dynamic> statement,
    String searchQuery, {
    required bool isSelected,
    required VoidCallback onSelect,
  }) {
    return ReportsTableItemWidget(
      title: statement['title'] as String,
      description: statement['desc'] as String? ?? '',
      reportCode: statement['reportName'] as String?,
      icon: statement['icon'] as IconData?,
      accent: (statement['iconColor'] as ErpAccent?)?.resolve(context),
      searchQuery: searchQuery,
      isSelected: isSelected,
      onSelect: onSelect,
      onExportPdf: () => exportReportFromStatement(statement, 'pdf'),
      onExportFormat: (format) => exportReportFromStatement(statement, format),
    );
  }
}
