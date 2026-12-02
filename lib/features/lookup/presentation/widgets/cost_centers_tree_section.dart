import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/custom_widgets/custom_loading/custom_shimmer.dart';
import '../../../../core/services/services_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/cost_center_light_model.dart';
import '../../data/repository/lookup_repo.dart';
import 'tree_scroll_pagination.dart';

/// Cost-center tree shown on the Accounts page, under the chart of accounts.
///
/// Loads the flat rows from `CostCenter/GetLight`, merges paged results and
/// renders the hierarchy with expandable/collapsible levels.
class CostCentersTreeSection extends StatefulWidget {
  /// Page size used while loading the tree. Additional pages load automatically
  /// as the user approaches the end of the visible tree.
  final int pageSize;

  /// Drops the card background/border so the tree can sit inside another
  /// container without a nested card.
  final bool embedded;

  /// Whether the widget loads data automatically on first build.
  final bool autoLoad;

  /// Notifies the parent when the whole tree section card is folded/unfolded.
  final ValueChanged<bool>? onSectionOpenChanged;

  const CostCentersTreeSection({
    super.key,
    this.pageSize = 10,
    this.embedded = false,
    this.autoLoad = true,
    this.onSectionOpenChanged,
  });

  @override
  State<CostCentersTreeSection> createState() => CostCentersTreeSectionState();
}

class CostCentersTreeSectionState extends State<CostCentersTreeSection>
    with AutomaticKeepAliveClientMixin<CostCentersTreeSection> {
  /// Keeps loaded pages and manually collapsed/expanded nodes alive while the
  /// section scrolls out of view, instead of rebuilding the tree when it
  /// comes back.
  @override
  bool get wantKeepAlive => true;

  static const _accent = Color(0xFF059669);
  static const _gradientStart = Color(0xFF047857);
  static const _gradientEnd = Color(0xFF10B981);
  static const _levelColors = <Color>[
    Color(0xFF059669), // level 1 - emerald
    Color(0xFF0D9488), // level 2 - teal
    Color(0xFF0284C7), // level 3 - sky
    Color(0xFF4F46E5), // level 4 - indigo
    Color(0xFFE11D48), // level 5+ - rose
  ];

  final TextEditingController _searchController = TextEditingController();
  final Set<int> _collapsed = <int>{};
  final TreeScrollPagination _scrollPagination = TreeScrollPagination();
  bool _sectionOpen = true;

  Timer? _debounce;
  List<CostCenterLightModel> _centers = <CostCenterLightModel>[];
  String _query = '';
  String? _error;
  int _page = 0;
  int _totalRecords = 0;
  int _requestId = 0;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  bool _paginationLayoutPending = false;

  bool get _isAr => context.locale.languageCode == 'ar';
  String _t(String ar, String en) => _isAr ? ar : en;

  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetch(page: 1, reset: true);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scrollPagination.attach(context, _onScroll);
  }

  /// Called externally (e.g. when a parent accordion opens) to trigger the
  /// first load only once. Safe to call multiple times.
  void fetchIfNeeded() {
    if (_centers.isEmpty && !_isLoading && _error == null) {
      _fetch(page: 1, reset: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollPagination.detach(_onScroll);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch({required int page, bool reset = false}) async {
    if (!mounted) return;
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;

    final requestId = ++_requestId;
    final languageCode = context.locale.languageCode;
    final query = _query.trim();
    final isNumeric = int.tryParse(query) != null;

    setState(() {
      if (reset) {
        _isLoading = true;
        _isLoadingMore = false;
        _centers = <CostCenterLightModel>[];
        _page = 0;
        _totalRecords = 0;
        _hasMore = false;
        _paginationLayoutPending = false;
        _collapsed.clear();
      } else {
        _isLoadingMore = true;
      }
      _error = null;
    });

    final result = await sl<LookupRepo>().getCostCentersTree(
      languageCode: languageCode,
      costCenterNo: isNumeric ? int.tryParse(query) : null,
      centerName: !isNumeric && query.isNotEmpty ? query : null,
      page: page,
      pageSize: widget.pageSize,
    );

    if (!mounted || requestId != _requestId) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
          _error = failure.errMessage;
        });
      },
      (response) {
        // Merge pages by center number so re-fetching a page never duplicates.
        final previousCount = reset ? 0 : _centers.length;
        final merged = <int, CostCenterLightModel>{};
        if (!reset) {
          for (final center in _centers) {
            merged[center.costCenterNo] = center;
          }
        }
        for (final center in response.centers) {
          merged[center.costCenterNo] = center;
        }

        _paginationLayoutPending =
            response.hasMore && merged.length > previousCount;
        setState(() {
          _centers = merged.values.toList();
          _page = page;
          _totalRecords = response.totalRecords;
          _hasMore = response.hasMore;
          _isLoading = false;
          _isLoadingMore = false;
          _error = null;
        });
      },
    );
  }

  void _onScroll() => _loadMoreIfNeeded();

  void _onPaginationLayoutEnd() {
    if (!_paginationLayoutPending) return;
    _paginationLayoutPending = false;
    _loadMoreIfNeeded();
  }

  void _loadMoreIfNeeded() {
    if (!_sectionOpen ||
        !_hasMore ||
        _isLoading ||
        _isLoadingMore ||
        _error != null ||
        !_scrollPagination.isNearViewportEnd) {
      return;
    }

    _fetch(page: _page + 1);
  }

  void _onSearchChanged(String value) {
    _query = value;
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _fetch(page: 1, reset: true);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  bool get isSectionOpen => _sectionOpen;

  void setSectionOpen(bool open) {
    if (_sectionOpen == open) return;
    setState(() {
      _sectionOpen = open;
      if (open && _hasMore && _centers.isNotEmpty) {
        _paginationLayoutPending = true;
      }
    });
    widget.onSectionOpenChanged?.call(open);
  }

  void _toggleSection() => setSectionOpen(!_sectionOpen);

  void _toggleNode(int costCenterNo) {
    setState(() {
      if (!_collapsed.add(costCenterNo)) {
        _collapsed.remove(costCenterNo);
      }
    });
  }

  void _toggleAll() {
    if (_centers.isEmpty) return;
    setState(() {
      if (_collapsed.isEmpty) {
        _collapsed.addAll(_centers.map((center) => center.costCenterNo));
      } else {
        _collapsed.clear();
      }
    });
  }

  Color _levelColor(int level) {
    final index = (level - 1).clamp(0, _levelColors.length - 1);
    return _levelColors[index];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final forest = buildCostCentersForest(_centers);
    final foreground = AppColor.titleFormFiledColor(context);
    final maxLevel = _centers.fold<int>(0, (max, center) {
      final level = center.centerLevel ?? 0;
      return level > max ? level : max;
    });

    return _buildContent(context, forest, foreground, maxLevel);
  }

  Widget _buildContent(
    BuildContext context,
    List<CostCentersTreeNode> forest,
    Color foreground,
    int maxLevel,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: _accent.withValues(alpha: 0.30),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Top Color Accent Stripe ──
          Container(
            height: 3.5.h,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_gradientStart, _gradientEnd],
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
              ),
            ),
          ),

          // ── Header Row ──
          Material(
            color: _accent.withValues(alpha: 0.06),
            child: InkWell(
              onTap: _toggleSection,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(7.5.r),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_gradientStart, _gradientEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(11.r),
                        boxShadow: [
                          BoxShadow(
                            color: _accent.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.business_rounded,
                        size: 18.r,
                        color: Colors.white,
                      ),
                    ),
                    Gap(9.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _t('شجرة مراكز التكلفة', 'Cost Center Tree'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w800,
                              color: foreground,
                              fontFamily: 'Tajawal',
                              letterSpacing: -0.2,
                            ),
                          ),
                          Gap(2.h),
                          Text(
                            '${_totalRecords > 0 ? _totalRecords : _centers.length} '
                            '${_t('مركز', 'centers')}'
                            '${maxLevel > 0 ? ' · $maxLevel ${_t('المستوي', 'levels')}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: _accent.withValues(alpha: 0.9),
                              fontFamily: 'Tajawal',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _actionIconButton(
                      context,
                      icon: _collapsed.isEmpty
                          ? Icons.unfold_less_rounded
                          : Icons.unfold_more_rounded,
                      tooltip: _collapsed.isEmpty
                          ? _t('طي الفروع', 'Collapse branches')
                          : _t('توسيع الفروع', 'Expand branches'),
                      onTap: _centers.isEmpty ? null : _toggleAll,
                    ),
                    Gap(5.w),
                    _actionIconButton(
                      context,
                      icon: Icons.refresh_rounded,
                      tooltip: _t('تحديث', 'Refresh'),
                      onTap: _isLoading
                          ? null
                          : () => _fetch(page: 1, reset: true),
                    ),
                    Gap(5.w),
                    Tooltip(
                      message: _sectionOpen
                          ? _t('لم الشجرة', 'Collapse tree')
                          : _t('فتح الشجرة', 'Expand tree'),
                      child: InkWell(
                        onTap: _toggleSection,
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 6.r,
                          ),
                          decoration: BoxDecoration(
                            color: _accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: _accent.withValues(alpha: 0.35),
                            ),
                          ),
                          child: AnimatedRotation(
                            turns: _sectionOpen ? 0 : 0.5,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.keyboard_arrow_up_rounded,
                              size: 19.r,
                              color: _accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Collapsible Body ──
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            onEnd: _onPaginationLayoutEnd,
            child: !_sectionOpen
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Divider(
                        height: 1,
                        color: _accent.withValues(alpha: 0.18),
                      ),
                      if (_isLoading && _centers.isEmpty)
                        _buildSkeleton(context)
                      else if (_error != null && _centers.isEmpty)
                        _buildErrorState(context, foreground)
                      else if (_centers.isEmpty)
                        _buildEmptyState(context, foreground)
                      else
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 12.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildSearchField(context, foreground),
                              Gap(10.h),
                              Divider(
                                height: 1,
                                color: _accent.withValues(alpha: 0.16),
                              ),
                              Gap(10.h),
                              if (forest.isEmpty)
                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24.h),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.search_off_rounded,
                                          size: 32.r,
                                          color: foreground.withValues(alpha: 0.4),
                                        ),
                                        Gap(8.h),
                                        Text(
                                          _t(
                                            'لا توجد مراكز تكلفة لعرضها',
                                            'No cost centers to display',
                                          ),
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: foreground.withValues(alpha: 0.6),
                                            fontFamily: 'Tajawal',
                                          ),
                                        ),
                                        if (_query.isNotEmpty) ...[
                                          Gap(8.h),
                                          TextButton(
                                            onPressed: _clearSearch,
                                            child: Text(
                                              _t('مسح البحث', 'Clear search'),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                )
                              else
                                for (var i = 0; i < forest.length; i++) ...[
                                  _buildTreeNode(
                                    context,
                                    forest[i],
                                    foreground,
                                    depth: 0,
                                    isLast: i == forest.length - 1,
                                  ),
                                  if (i < forest.length - 1)
                                    Divider(
                                      height: 14.h,
                                      thickness: 0.8,
                                      color: _accent.withValues(alpha: 0.14),
                                    ),
                                ],
                              if (_error != null) ...[
                                Gap(10.h),
                                Center(
                                  child: TextButton.icon(
                                    onPressed: () => _fetch(page: 1, reset: true),
                                    icon: const Icon(Icons.refresh_rounded, size: 16),
                                    label: Text(
                                      _t(
                                        'تعذر التحديث، أعد المحاولة',
                                        'Refresh failed. Try again',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      if (_isLoadingMore)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          child: Center(
                            child: SizedBox.square(
                              dimension: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _accent,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          SizedBox(key: _scrollPagination.anchorKey, height: 1),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context, Color foreground) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.textFormFillColor(context),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: _accent.withValues(alpha: 0.22)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontFamily: 'Tajawal',
          color: foreground,
        ),
        decoration: InputDecoration(
          hintText: _t(
            'ابحث برقم أو اسم مركز التكلفة...',
            'Search by cost center no or name...',
          ),
          hintStyle: TextStyle(
            fontSize: 11.5.sp,
            fontFamily: 'Tajawal',
            color: foreground.withValues(alpha: 0.45),
          ),
          prefixIcon: Icon(Icons.search_rounded, size: 19.r, color: _accent),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  onPressed: _clearSearch,
                  icon: Icon(
                    Icons.clear_rounded,
                    size: 17.r,
                    color: foreground.withValues(alpha: 0.5),
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 11.h,
          ),
        ),
      ),
    );
  }

  Widget _actionIconButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            padding: EdgeInsets.all(6.5.r),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: _accent.withValues(alpha: 0.22),
              ),
            ),
            child: Icon(
              icon,
              size: 17.r,
              color: onTap == null
                  ? AppColor.darkTextColor(context).withValues(alpha: 0.4)
                  : _accent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final fill = AppColor.borderColor(context).withValues(alpha: 0.55);
    final shimmer = AppColor.cardColor(context).withValues(alpha: 0.7);

    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 16.h),
      child: Column(
        children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == 4 ? 0 : 10.h),
              child: Row(
                children: [
                  CustomShimmer(
                    width: 38.r,
                    height: 38.r,
                    radius: 11.r,
                    fillColor: fill,
                    shimmerColor: shimmer,
                  ),
                  Gap(10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomShimmer(
                          width: i.isEven ? 170.w : 135.w,
                          height: 11.h,
                          radius: 6.r,
                          fillColor: fill,
                          shimmerColor: shimmer,
                        ),
                        Gap(7.h),
                        CustomShimmer(
                          width: i.isEven ? 92.w : 70.w,
                          height: 8.h,
                          radius: 5.r,
                          fillColor: fill,
                          shimmerColor: shimmer,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Color foreground) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 26.h),
      child: Column(
        children: [
          Container(
            width: 58.r,
            height: 58.r,
            decoration: BoxDecoration(
              color: AppColor.roseDanger.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cloud_off_rounded,
              size: 27.r,
              color: AppColor.roseDanger,
            ),
          ),
          Gap(11.h),
          Text(
            _t(
              'تعذر تحميل شجرة مراكز التكلفة',
              'Could not load the cost center tree',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: foreground,
              fontFamily: 'Tajawal',
            ),
          ),
          Gap(4.h),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              height: 1.4,
              color: foreground.withValues(alpha: 0.55),
              fontFamily: 'Tajawal',
            ),
          ),
          Gap(14.h),
          FilledButton.icon(
            onPressed: () => _fetch(page: 1, reset: true),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(_t('إعادة المحاولة', 'Try again')),
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              textStyle: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, Color foreground) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 26.h),
      child: Column(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.business_outlined, size: 26.r, color: _accent),
          ),
          Gap(11.h),
          Text(
            _query.trim().isEmpty
                ? _t('لا توجد مراكز تكلفة لعرضها', 'No cost centers to display')
                : _t('لا توجد نتائج مطابقة', 'No matching cost centers'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: foreground,
              fontFamily: 'Tajawal',
            ),
          ),
          Gap(4.h),
          Text(
            _query.trim().isEmpty
                ? _t(
                    'لم تُرجع قاعدة البيانات أي مراكز تكلفة.',
                    'The database returned no cost centers.',
                  )
                : _t(
                    'جرّب تعديل رقم أو اسم مركز التكلفة.',
                    'Try a different cost center number or name.',
                  ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              color: foreground.withValues(alpha: 0.52),
              fontFamily: 'Tajawal',
            ),
          ),
          if (_query.trim().isNotEmpty) ...[
            Gap(10.h),
            TextButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(_t('مسح البحث', 'Clear search')),
            ),
          ],
        ],
      ),
    );
  }

  // ── Tree Renderer ─────────────────────────────────────────────────────────

  Widget _buildTreeNode(
    BuildContext context,
    CostCentersTreeNode node,
    Color foreground, {
    required int depth,
    bool isLast = false,
  }) {
    final center = node.center;
    final level = center.centerLevel ?? depth + 1;
    final color = _levelColor(level);
    final hasChildren = node.children.isNotEmpty;
    final isCollapsed = _collapsed.contains(center.costCenterNo);
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final isRoot = depth == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: hasChildren ? () => _toggleNode(center.costCenterNo) : null,
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: isRoot ? 8.h : 6.h,
                horizontal: isRoot ? 8.w : 4.w,
              ),
              decoration: isRoot
                  ? BoxDecoration(
                      color: color.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: color.withValues(alpha: 0.18)),
                    )
                  : null,
              child: Row(
                children: [
                  // Branch connector for child nodes
                  if (!isRoot) ...[
                    Container(
                      width: 8.w,
                      height: 1.4,
                      color: color.withValues(alpha: 0.35),
                    ),
                    Gap(4.w),
                  ],

                  // Expand/collapse indicator or terminal bullet
                  SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: hasChildren
                        ? AnimatedRotation(
                            turns: isCollapsed ? (isRtl ? 0.25 : -0.25) : 0,
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOutCubic,
                            child: Icon(
                              Icons.expand_more_rounded,
                              size: 18.r,
                              color: color,
                            ),
                          )
                        : Center(
                            child: Container(
                              width: 5.r,
                              height: 5.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                  ),
                  Gap(4.w),

                  // Node icon: folder for parent, document for leaf
                  Icon(
                    hasChildren
                        ? (isCollapsed
                              ? Icons.folder_rounded
                              : Icons.folder_open_rounded)
                        : Icons.description_outlined,
                    size: isRoot ? 18.r : 16.r,
                    color: color,
                  ),
                  Gap(6.w),

                  // Cost center number pill
                  _numberPill(center.costCenterNo, color, filled: isRoot),
                  Gap(8.w),

                  // Cost center name
                  Expanded(
                    child: Text(
                      center.centerName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isRoot ? 13.sp : 11.5.sp,
                        fontWeight: isRoot
                            ? FontWeight.w800
                            : (hasChildren ? FontWeight.w700 : FontWeight.w600),
                        color: foreground.withValues(alpha: isRoot ? 1 : 0.92),
                        fontFamily: 'Tajawal',
                        height: 1.25,
                      ),
                    ),
                  ),

                  // Child count badge if parent
                  if (hasChildren) ...[
                    Gap(6.w),
                    _childCountBadge(node.children.length, color),
                  ],
                  Gap(6.w),

                  // Level badge
                  _levelBadge(level, color),
                ],
              ),
            ),
          ),
        ),

        // ── Children branch connected with a vertical guide line ──
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: hasChildren && !isCollapsed
              ? Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: isRoot ? 18.w : 14.w,
                    top: 2.h,
                    bottom: 2.h,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(
                          color: color.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                    ),
                    padding: EdgeInsetsDirectional.only(start: 8.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var c = 0; c < node.children.length; c++)
                          _buildTreeNode(
                            context,
                            node.children[c],
                            foreground,
                            depth: depth + 1,
                            isLast: c == node.children.length - 1,
                          ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _numberPill(int costCenterNo, Color color, {bool filled = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.5.h),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6.r),
        border: filled
            ? null
            : Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        '$costCenterNo',
        style: TextStyle(
          fontSize: 10.sp,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: filled ? Colors.white : color,
          fontFamily: 'Tajawal',
        ),
      ),
    );
  }

  Widget _childCountBadge(int count, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        ' ${_t('المستوي', 'sub')}$count',
        style: TextStyle(
          fontSize: 8.5.sp,
          fontWeight: FontWeight.w700,
          color: color,
          fontFamily: 'Tajawal',
        ),
      ),
    );
  }

  Widget _levelBadge(int level, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        _t('م$level', 'L$level'),
        style: TextStyle(
          fontSize: 8.5.sp,
          fontWeight: FontWeight.w700,
          color: color,
          fontFamily: 'Tajawal',
        ),
      ),
    );
  }
}
