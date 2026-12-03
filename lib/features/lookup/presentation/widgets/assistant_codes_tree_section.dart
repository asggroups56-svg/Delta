import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/custom_widgets/custom_loading/custom_shimmer.dart';
import '../../../../core/services/services_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/assistant_code_tree_model.dart';
import '../../data/repository/lookup_repo.dart';
import 'tree_scroll_pagination.dart';

/// Assistant Codes Tree (ERP style chart-of-accounts tree).
class AssistantCodesTreeSection extends StatefulWidget {
  final int pageSize;
  final bool embedded;
  final bool autoLoad;
  final ValueChanged<bool>? onSectionOpenChanged;

  const AssistantCodesTreeSection({
    super.key,
    this.pageSize = 20,
    this.embedded = false,
    this.autoLoad = true,
    this.onSectionOpenChanged,
  });

  @override
  State<AssistantCodesTreeSection> createState() =>
      AssistantCodesTreeSectionState();
}

class _TreeRow {
  final AssistantCodesTreeNode node;
  final int depth;
  final bool isLast;
  final List<bool> ancestorsLast;
  final List<String> path;

  const _TreeRow({
    required this.node,
    required this.depth,
    required this.isLast,
    required this.ancestorsLast,
    required this.path,
  });
}

class AssistantCodesTreeSectionState extends State<AssistantCodesTreeSection>
    with AutomaticKeepAliveClientMixin<AssistantCodesTreeSection> {
  @override
  bool get wantKeepAlive => true;

  static const _accent = Color(0xFFD97706);
  static const _gradientStart = Color(0xFFB45309);
  static const _gradientEnd = Color(0xFFF59E0B);
  static const _levelColors = <Color>[
    Color(0xFFD97706), // level 1 - amber
    Color(0xFFEA580C), // level 2 - orange
    Color(0xFF0284C7), // level 3 - sky
    Color(0xFF0D9488), // level 4 - teal
    Color(0xFFE11D48), // level 5+ - rose
  ];

  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expanded = <int>{};
  final Set<int> _defaultApplied = <int>{};
  final TreeScrollPagination _scrollPagination = TreeScrollPagination();

  Timer? _debounce;
  List<AssistantCodeTreeModel> _codes = <AssistantCodeTreeModel>[];
  List<AssistantCodesTreeNode> _forest = <AssistantCodesTreeNode>[];
  String _query = '';
  String? _error;
  int _page = 0;
  int _totalRecords = 0;
  int _requestId = 0;
  int? _selected;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  bool _paginationLayoutPending = false;
  bool _autoExpandAll = false; // used while searching
  bool _sectionOpen = true;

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

  void fetchIfNeeded() {
    if (_codes.isEmpty && !_isLoading && _error == null) {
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

  // ───────────────────────────── Data ─────────────────────────────

  bool _isNumeric(String value) => int.tryParse(value) != null;

  Future<void> _fetch({required int page, bool reset = false}) async {
    if (!mounted) return;
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;

    final requestId = ++_requestId;
    final languageCode = context.locale.languageCode;
    final query = _query.trim();

    setState(() {
      if (reset) {
        _isLoading = true;
        _isLoadingMore = false;
        _codes = <AssistantCodeTreeModel>[];
        _forest = <AssistantCodesTreeNode>[];
        _page = 0;
        _totalRecords = 0;
        _hasMore = false;
        _paginationLayoutPending = false;
        _expanded.clear();
        _defaultApplied.clear();
        _selected = null;
        _autoExpandAll = query.isNotEmpty;
      } else {
        _isLoadingMore = true;
      }
      _error = null;
    });

    final int? assCode = _isNumeric(query) ? int.tryParse(query) : null;
    final String? assName =
        _isNumeric(query) ? null : (query.isEmpty ? null : query);

    final result = await sl<LookupRepo>().getAssistantCodesTree(
      languageCode: languageCode,
      assCode: assCode,
      assName: assName,
      accountType: null,
      accountLevel: null,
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
        final previousCount = reset ? 0 : _codes.length;
        final merged = <int, AssistantCodeTreeModel>{};
        if (!reset) {
          for (final item in _codes) {
            merged[item.assCode] = item;
          }
        }
        for (final item in response.assistantCodes) {
          merged[item.assCode] = item;
        }
        final codes = merged.values.toList();
        final forest = buildAssistantCodesForest(codes);

        _paginationLayoutPending =
            response.hasMore && codes.length > previousCount;
        setState(() {
          _codes = codes;
          _forest = forest;
          _page = page;
          _totalRecords =
              response.totalRecords > 0 ? response.totalRecords : codes.length;
          _hasMore = response.hasMore;
          _isLoading = false;
          _isLoadingMore = false;
          _error = null;
          _applyDefaultExpansion();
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

  /// ERP default: roots are opened to show their first level,
  /// deeper levels stay collapsed until the user opens them.
  void _applyDefaultExpansion() {
    for (final root in _forest) {
      final id = root.code.assCode;
      if (_defaultApplied.add(id) && root.children.isNotEmpty) {
        _expanded.add(id);
      }
    }
  }

  // ───────────────────────────── Actions ─────────────────────────────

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
    _query = '';
    setState(() {});
    _fetch(page: 1, reset: true);
  }

  void _resetAllFilters() {
    _searchController.clear();
    _query = '';
    setState(() {});
    _fetch(page: 1, reset: true);
  }

  void _collectParents(List<AssistantCodesTreeNode> nodes, Set<int> out) {
    for (final n in nodes) {
      if (n.children.isNotEmpty) {
        out.add(n.code.assCode);
        _collectParents(n.children, out);
      }
    }
  }

  /// Leaves "expand everything while searching" mode and keeps the current look.
  void _materializeAutoExpand() {
    if (!_autoExpandAll) return;
    _autoExpandAll = false;
    _expanded
      ..clear()
      ..addAll(_allParents());
  }

  Set<int> _allParents() {
    final s = <int>{};
    _collectParents(_forest, s);
    return s;
  }

  void _toggleNode(int assCode) {
    setState(() {
      _materializeAutoExpand();
      if (!_expanded.add(assCode)) _expanded.remove(assCode);
    });
  }

  void _expandAll() {
    setState(() {
      _autoExpandAll = false;
      _expanded
        ..clear()
        ..addAll(_allParents());
    });
  }

  bool get isSectionOpen => _sectionOpen;

  void setSectionOpen(bool open) {
    if (_sectionOpen == open) return;
    setState(() {
      _sectionOpen = open;
      if (open && _hasMore && _codes.isNotEmpty) {
        _paginationLayoutPending = true;
      }
    });
    widget.onSectionOpenChanged?.call(open);
  }

  void _toggleSection() => setSectionOpen(!_sectionOpen);

  void _collapseAll() {
    setState(() {
      _autoExpandAll = false;
      _expanded.clear();
    });
  }

  Color _levelColor(int level) =>
      _levelColors[(level - 1).clamp(0, _levelColors.length - 1)];

  // ───────────────────────────── Flatten ─────────────────────────────

  List<_TreeRow> _visibleRows() {
    final out = <_TreeRow>[];
    void walk(
      List<AssistantCodesTreeNode> nodes,
      int depth,
      List<bool> ancestorsLast,
      List<String> path,
    ) {
      for (var i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        final isLast = i == nodes.length - 1;
        final name = node.code.nameFor(isArabic: _isAr);
        out.add(_TreeRow(
          node: node,
          depth: depth,
          isLast: isLast,
          ancestorsLast: ancestorsLast,
          path: path,
        ));
        final open = node.children.isNotEmpty &&
            (_autoExpandAll || _expanded.contains(node.code.assCode));
        if (open) {
          walk(
            node.children,
            depth + 1,
            [...ancestorsLast, isLast],
            [...path, name],
          );
        }
      }
    }

    walk(_forest, 0, const [], const []);
    return out;
  }

  // ───────────────────────────── Build ─────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final foreground = AppColor.titleFormFiledColor(context);
    final maxLevel = _codes.fold<int>(
      0,
      (max, item) => item.accountLevel > max ? item.accountLevel : max,
    );
    final rows = _sectionOpen ? _visibleRows() : const <_TreeRow>[];
    final hasFilter = _query.isNotEmpty;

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
          Material(
            color: _accent.withValues(alpha: 0.06),
            child: InkWell(
              onTap: _toggleSection,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: _buildHeader(foreground, maxLevel),
              ),
            ),
          ),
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
                      Padding(
                        padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 10.h),
                        child: _buildSearchField(foreground),
                      ),
                      _buildColumnHeader(),
                      if (_isLoading && _codes.isEmpty)
                        _buildSkeleton()
                      else if (_error != null && _codes.isEmpty)
                        _buildErrorState(foreground)
                      else if (rows.isEmpty)
                        _buildEmptyState(foreground, hasFilter)
                      else ...[
                        if (_isLoading)
                          LinearProgressIndicator(
                            minHeight: 2.5.h,
                            color: _accent,
                            backgroundColor: _accent.withValues(alpha: 0.15),
                          ),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: rows.length,
                          itemBuilder: (_, i) => _buildRow(rows[i], foreground),
                        ),
                      ],
                      if (_error != null && _codes.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 6.h),
                          child: TextButton.icon(
                            onPressed: () => _fetch(page: 1, reset: true),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: Text(
                              _t('تعذر التحديث، أعد المحاولة',
                                  'Refresh failed. Try again'),
                            ),
                          ),
                        ),
                      if (_codes.isNotEmpty) _buildFooter(),
                    ],
                  ),
          ),
          SizedBox(key: _scrollPagination.anchorKey, height: 1),
        ],
      ),
    );
  }

  // ───────────────────────────── Header / Toolbar ─────────────────────────────

  Widget _buildHeader(Color foreground, int maxLevel) {
    final total = _totalRecords > 0 ? _totalRecords : _codes.length;
    final allCollapsed = !_autoExpandAll && _expanded.isEmpty;
    return Row(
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
          child: Icon(Icons.account_tree_rounded, size: 18.r, color: Colors.white),
        ),
        Gap(9.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('شجرة الحسابات المساعدة', 'Assistant Codes Tree'),
                maxLines: 2,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w800,
                  color: foreground,
                  fontFamily: 'Tajawal',
                  height: 1.2,
                ),
              ),
              Gap(2.h),
              Text(
                '$total ${_t('حساب', 'accounts')}'
                '${maxLevel > 0 ? ' · $maxLevel ${_t('مستويات', 'levels')}' : ''}',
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
        Gap(6.w),
        _iconBtn(
          icon: allCollapsed
              ? Icons.unfold_more_rounded
              : Icons.unfold_less_rounded,
          tooltip: allCollapsed
              ? _t('توسيع الفروع', 'Expand branches')
              : _t('طي الفروع', 'Collapse branches'),
          onTap: _codes.isEmpty
              ? null
              : (allCollapsed ? _expandAll : _collapseAll),
        ),
        Gap(5.w),
        _iconBtn(
          icon: Icons.refresh_rounded,
          tooltip: _t('تحديث', 'Refresh'),
          onTap: _isLoading ? null : () => _fetch(page: 1, reset: true),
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
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.r),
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
    );
  }

  Widget _iconBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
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
    );
  }

  Widget _buildSearchField(Color foreground) {
    final active = _query.isNotEmpty;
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
        onSubmitted: (_) {
          _debounce?.cancel();
          _fetch(page: 1, reset: true);
        },
        style: TextStyle(
          fontSize: 12.5.sp,
          color: foreground,
          fontFamily: 'Tajawal',
        ),
        decoration: InputDecoration(
          hintText: _t(
            'بحث بالكود أو الاسم...',
            'Search by code or name...',
          ),
          hintStyle: TextStyle(
            fontSize: 11.5.sp,
            color: AppColor.darkTextColor(context).withValues(alpha: 0.55),
            fontFamily: 'Tajawal',
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 11.h),
          prefixIcon: Icon(Icons.search_rounded, size: 19.r, color: _accent),
          suffixIcon: active
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 18.r),
                  color: AppColor.darkTextColor(context),
                  splashRadius: 18.r,
                  tooltip: _t('مسح البحث', 'Clear search'),
                  onPressed: _clearSearch,
                )
              : null,
        ),
      ),
    );
  }

  /// Table-like column header (like SAP / Odoo).
  Widget _buildColumnHeader() {
    final style = TextStyle(
      fontSize: 10.sp,
      fontWeight: FontWeight.w700,
      color: _accent,
      fontFamily: 'Tajawal',
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.06),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: _accent.withValues(alpha: 0.18),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(_t('الحساب (الكود / الاسم)', 'Account (code / name)'),
                style: style),
          ),
          Text(_t('المستوى', 'Level'), style: style),
        ],
      ),
    );
  }

  // ───────────────────────────── Tree Row ─────────────────────────────

  Widget _buildRow(_TreeRow r, Color foreground) {
    final code = r.node.code;
    final hasChildren = r.node.children.isNotEmpty;
    final isOpen =
        hasChildren && (_autoExpandAll || _expanded.contains(code.assCode));
    final color = _levelColor(code.accountLevel);
    final isRoot = r.depth == 0;
    final selected = _selected == code.assCode;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final guideColor = AppColor.borderColor(context).withValues(alpha: 0.9);
    final name = code.nameFor(isArabic: _isAr);

    return InkWell(
      onTap: () {
        setState(() => _selected = code.assCode);
        if (hasChildren) _toggleNode(code.assCode);
      },
      onLongPress: () => _showDetails(r),
      child: Container(
        decoration: BoxDecoration(
          color: selected
              ? _accent.withValues(alpha: 0.09)
              : (isRoot
                  ? AppColor.borderColor(context).withValues(alpha: 0.10)
                  : null),
          border: Border(
            bottom: BorderSide(
              color: AppColor.borderColor(context).withValues(alpha: 0.35),
              width: 0.6,
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        constraints: BoxConstraints(minHeight: 46.h),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Guide lines
              for (var j = 0; j < r.depth; j++)
                SizedBox(
                  width: 20.w,
                  child: CustomPaint(
                    painter: _GuidePainter(
                      color: guideColor,
                      isRtl: isRtl,
                      elbow: j == r.depth - 1,
                      isLast: r.isLast,
                      vertical:
                          j == r.depth - 1 ? true : !r.ancestorsLast[j + 1],
                    ),
                  ),
                ),

              // Chevron
              SizedBox(
                width: 26.r,
                child: Center(
                  child: hasChildren
                      ? AnimatedRotation(
                          turns: isOpen ? 0 : (isRtl ? 0.25 : -0.25),
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.expand_more_rounded,
                            size: 22.r,
                            color: color,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),

              // Icon
              Center(
                child: Icon(
                  hasChildren
                      ? (isOpen
                          ? Icons.folder_open_rounded
                          : Icons.folder_rounded)
                      : Icons.insert_drive_file_outlined,
                  size: isRoot ? 20.r : 18.r,
                  color: color,
                ),
              ),
              Gap(8.w),

              // Code + name
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Text.rich(
                            _highlight(
                              '${code.assCode}',
                              TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w800,
                                color: color,
                                fontFamily: 'Tajawal',
                                fontFeatures: const [
                                  ui.FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          if (hasChildren) ...[
                            Gap(6.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6.w, vertical: 1.h),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                '${r.node.children.length}',
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w800,
                                  color: color,
                                  fontFamily: 'Tajawal',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Gap(2.h),
                      Text.rich(
                        _highlight(
                          name,
                          TextStyle(
                            fontSize: isRoot ? 12.5.sp : 12.sp,
                            fontWeight: hasChildren
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: foreground,
                            fontFamily: 'Tajawal',
                            height: 1.3,
                          ),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              Gap(6.w),

              // Level badge
              Center(child: _levelBadge(code.accountLevel, color)),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _highlight(String text, TextStyle base) {
    final q = _query.trim();
    if (q.isEmpty) return TextSpan(text: text, style: base);
    final lower = text.toLowerCase();
    final ql = q.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final idx = lower.indexOf(ql, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx)));
      spans.add(TextSpan(
        text: text.substring(idx, idx + q.length),
        style: TextStyle(
          backgroundColor: const Color(0xFFFDE047).withValues(alpha: 0.55),
          color: Colors.black,
        ),
      ));
      start = idx + q.length;
    }
    return TextSpan(style: base, children: spans);
  }

  Widget _levelBadge(int level, Color color) {
    return Container(
      width: 24.r,
      height: 24.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        '$level',
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w800,
          color: color,
          fontFamily: 'Tajawal',
        ),
      ),
    );
  }

  // ───────────────────────────── Details sheet ─────────────────────────────

  void _showDetails(_TreeRow r) {
    final c = r.node.code;
    final color = _levelColor(c.accountLevel);
    final fg = AppColor.titleFormFiledColor(context);

    Widget item(String label, String value) => Padding(
          padding: EdgeInsets.symmetric(vertical: 7.h),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColor.darkTextColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: SelectableText(
                  value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: fg,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ],
          ),
        );

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.cardColor(context),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColor.borderColor(context),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              Gap(14.h),
              Row(
                children: [
                  Icon(
                    r.node.children.isNotEmpty
                        ? Icons.folder_rounded
                        : Icons.insert_drive_file_outlined,
                    color: color,
                    size: 22.r,
                  ),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      c.nameFor(isArabic: _isAr),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: fg,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
              Gap(8.h),
              if (r.path.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 6.h),
                  child: Text(
                    r.path.join('  ›  '),
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: AppColor.darkTextColor(context),
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              Divider(color: AppColor.borderColor(context)),
              item(_t('الكود', 'Code'), '${c.assCode}'),
              item(_t('المستوى', 'Level'), '${c.accountLevel}'),
              item(
                _t('النوع', 'Type'),
                r.node.children.isNotEmpty
                    ? _t('رئيسي', 'Main')
                    : _t('فرعي', 'Sub'),
              ),
              item(_t('عدد الفروع', 'Children'), '${r.node.children.length}'),
              if (c.mainAccountNo != null && c.mainAccountNo! > 0)
                item(_t('الحساب الرئيسي', 'Main account'), '${c.mainAccountNo}'),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────── States ─────────────────────────────

  Widget _buildFooter() {
    final loaded = _codes.length;
    final total = _totalRecords > 0 ? _totalRecords : loaded;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.05),
        border: Border(
          top: BorderSide(color: _accent.withValues(alpha: 0.16)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _t('تم تحميل $loaded من $total', 'Loaded $loaded of $total'),
              style: TextStyle(
                fontSize: 10.5.sp,
                color: AppColor.darkTextColor(context),
                fontFamily: 'Tajawal',
              ),
            ),
          ),
          if (_isLoadingMore)
            SizedBox.square(
              dimension: 18.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(Color foreground, bool hasFilter) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 16.w),
      child: Column(
        children: [
          Container(
            width: 52.r,
            height: 52.r,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasFilter ? Icons.search_off_rounded : Icons.account_tree_outlined,
              size: 26.r,
              color: _accent,
            ),
          ),
          Gap(10.h),
          Text(
            hasFilter
                ? _t('لا توجد نتائج مطابقة', 'No matching results')
                : _t('لا توجد حسابات مساعدة', 'No assistant codes'),
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: foreground,
              fontFamily: 'Tajawal',
            ),
          ),
          if (hasFilter) ...[
            Gap(12.h),
            FilledButton.icon(
              onPressed: _resetAllFilters,
              icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
              label: Text(_t('إعادة ضبط', 'Reset')),
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    final fill = AppColor.borderColor(context).withValues(alpha: 0.55);
    final shimmer = AppColor.cardColor(context).withValues(alpha: 0.7);
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 16.h),
      child: Column(
        children: [
          for (var i = 0; i < 6; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                children: [
                  SizedBox(width: (i % 3) * 18.w),
                  CustomShimmer(
                    width: 22.r,
                    height: 22.r,
                    radius: 6.r,
                    fillColor: fill,
                    shimmerColor: shimmer,
                  ),
                  Gap(10.w),
                  Expanded(
                    child: CustomShimmer(
                      width: double.infinity,
                      height: 12.h,
                      radius: 6.r,
                      fillColor: fill,
                      shimmerColor: shimmer,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Color foreground) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 26.h),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 32.r, color: AppColor.roseDanger),
          Gap(10.h),
          Text(
            _t('تعذر تحميل الحسابات المساعدة', 'Could not load assistant codes'),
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
              color: foreground.withValues(alpha: 0.55),
              fontFamily: 'Tajawal',
            ),
          ),
          Gap(12.h),
          FilledButton.icon(
            onPressed: () => _fetch(page: 1, reset: true),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text(_t('إعادة المحاولة', 'Try again')),
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws tree guide lines (vertical rails + elbow connector) like IDE / ERP trees.
class _GuidePainter extends CustomPainter {
  final Color color;
  final bool isRtl;
  final bool elbow;
  final bool isLast;
  final bool vertical;

  _GuidePainter({
    required this.color,
    required this.isRtl,
    required this.elbow,
    required this.isLast,
    required this.vertical,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final x = size.width / 2;
    final midY = size.height / 2;

    if (elbow) {
      canvas.drawLine(Offset(x, 0), Offset(x, isLast ? midY : size.height), paint);
      canvas.drawLine(
        Offset(x, midY),
        Offset(isRtl ? 0 : size.width, midY),
        paint,
      );
    } else if (vertical) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GuidePainter old) =>
      old.color != color ||
      old.isRtl != isRtl ||
      old.elbow != elbow ||
      old.isLast != isLast ||
      old.vertical != vertical;
}
