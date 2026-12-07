import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:my_template/core/custom_widgets/custom_toast/custom_toast.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/common_methods.dart';
import 'package:pdfx/pdfx.dart' as pdfx;

import 'file_download_service.dart';

class FullscreenPdfViewerScreen extends StatefulWidget {
  final File file;
  final String title;
  final String? reportName;
  final bool autoDownloaded;

  const FullscreenPdfViewerScreen({
    super.key,
    required this.file,
    required this.title,
    this.reportName,
    this.autoDownloaded = false,
  });

  @override
  State<FullscreenPdfViewerScreen> createState() =>
      _FullscreenPdfViewerScreenState();
}

class _FullscreenPdfViewerScreenState extends State<FullscreenPdfViewerScreen> {
  late final pdfx.PdfController _controller;

  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoaded = false;
  bool _isDownloading = false;
  String _fileSizeStr = '';

  static const Duration _pageAnim = Duration(milliseconds: 280);

  @override
  void initState() {
    super.initState();
    _calcFileSize();
    _controller = pdfx.PdfController(
      document: pdfx.PdfDocument.openFile(widget.file.path),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _calcFileSize() {
    try {
      final bytes = widget.file.lengthSync();
      if (bytes < 1024) {
        _fileSizeStr = '$bytes B';
      } else if (bytes < 1024 * 1024) {
        _fileSizeStr = '${(bytes / 1024).toStringAsFixed(1)} KB';
      } else {
        _fileSizeStr = '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
    } catch (_) {
      _fileSizeStr = '';
    }
  }

  // ── تنزيل الملف ───────────────────────────────────────────────────────────
  Future<void> _downloadFile() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final baseName =
          widget.reportName != null && widget.reportName!.isNotEmpty
          ? widget.reportName!
          : widget.title;
      final fileName =
          '${baseName.replaceAll(RegExp(r'\s+'), '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      final savedFile = await FileDownloadService.saveFileToDevice(
        sourceFile: widget.file,
        defaultFileName: fileName,
      );

      if (!mounted) return;
      setState(() => _isDownloading = false);
      HapticFeedback.lightImpact();

      if (savedFile != null) {
        CommonMethods.showToast(
          message:
              'تم حفظ الملف بنجاح في مجلد التنزيلات:\n${savedFile.path.split('/').last}',
          type: ToastType.success,
        );
      } else {
        CommonMethods.showToast(
          message: 'تم حفظ الملف بنجاح في مجلد المستندات',
          type: ToastType.success,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDownloading = false);
      CommonMethods.showToast(
        message: 'حدث خطأ أثناء تنزيل الملف',
        type: ToastType.error,
      );
    }
  }

  // ── فتح بتطبيق خارجي ───────────────────────────────────────────────────────
  Future<void> _openExternal() async {
    try {
      final isOpened = await FileDownloadService.openFile(widget.file.path);
      if (!mounted) return;
      if (!isOpened) {
        CommonMethods.showToast(
          message: 'تعذر فتح الملف في تطبيق خارجي',
          type: ToastType.error,
        );
      }
    } catch (e) {
      if (!mounted) return;
      CommonMethods.showToast(
        message: 'حدث خطأ أثناء فتح الملف',
        type: ToastType.error,
      );
    }
  }

  // ── الانتقال بين الصفحات ───────────────────────────────────────────────────
  void _previousPage() {
    if (_currentPage > 1) {
      _controller.previousPage(curve: Curves.easeOutCubic, duration: _pageAnim);
    }
  }

  void _nextPage() {
    if (_currentPage < _totalPages) {
      _controller.nextPage(curve: Curves.easeOutCubic, duration: _pageAnim);
    }
  }

  Future<void> _showPageSheet() async {
    if (_totalPages <= 1) return;
    double value = _currentPage.toDouble();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColor.cardColor(context),
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(24.w, 4.h, 24.w, 28.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'الانتقال إلى صفحة',
                    style: TextStyle(
                      color: AppColor.titleFormFiledColor(context),
                      fontWeight: FontWeight.w800,
                      fontSize: 15.sp,
                    ),
                  ),
                  Gap(10.h),
                  Text(
                    '${value.round()} / $_totalPages',
                    style: TextStyle(
                      color: AppColor.emeraldTeal,
                      fontWeight: FontWeight.w800,
                      fontSize: 22.sp,
                    ),
                  ),
                  Gap(4.h),
                  Slider(
                    value: value,
                    min: 1,
                    max: _totalPages.toDouble(),
                    divisions: _totalPages - 1,
                    activeColor: AppColor.emeraldTeal,
                    onChanged: (v) => setSheetState(() => value = v),
                    onChangeEnd: (v) {
                      Navigator.pop(ctx);
                      _controller.jumpToPage(v.round());
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Build
  // ───────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColor.scaffoldColor(context),
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildViewer()),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Header
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    final progress = _isLoaded && _totalPages > 0
        ? _currentPage / _totalPages
        : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 12.h),
      child: Column(
        children: [
          Row(
            children: [
              _circleButton(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: 'رجوع',
                onTap: () => Navigator.pop(context),
              ),
              Gap(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColor.titleFormFiledColor(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 15.sp,
                      ),
                    ),
                    Gap(5.h),
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 4.h,
                      children: [
                        _metaChip(
                          icon: Icons.picture_as_pdf_rounded,
                          label: 'PDF',
                          color: AppColor.emeraldTeal,
                        ),
                        if (_isLoaded)
                          _metaChip(
                            icon: Icons.auto_stories_rounded,
                            label: '$_totalPages صفحة',
                            color: AppColor.oceanBlue,
                          ),
                        if (_fileSizeStr.isNotEmpty)
                          _metaChip(
                            icon: Icons.sd_storage_rounded,
                            label: _fileSizeStr,
                            color: AppColor.titleFormFiledColor(
                              context,
                            ).withValues(alpha: 0.65),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Gap(12.w),
              _circleButton(
                icon: Icons.open_in_new_rounded,
                tooltip: 'فتح في تطبيق خارجي',
                onTap: _openExternal,
              ),
            ],
          ),
          Gap(12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progress),
              duration: _pageAnim,
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 3.h,
                backgroundColor: AppColor.borderColor(
                  context,
                ).withValues(alpha: 0.6),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColor.emeraldTeal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColor.cardColor(context),
        clipBehavior: Clip.antiAlias,
        shape: CircleBorder(
          side: BorderSide(
            color: AppColor.borderColor(context).withValues(alpha: 0.8),
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(10.r),
            child: Icon(
              icon,
              size: 18.r,
              color: AppColor.titleFormFiledColor(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.r, color: color),
          Gap(4.w),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // PDF Viewer (التكبير بالقرص أو الضغط المزدوج من PdfView نفسه)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildViewer() {
    final radius = BorderRadius.circular(22.r);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: radius,
        border: Border.all(
          color: AppColor.borderColor(context).withValues(alpha: 0.7),
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: pdfx.PdfView(
          controller: _controller,
          scrollDirection: Axis.vertical,
          pageSnapping: false,
          onDocumentLoaded: (document) {
            if (!mounted) return;
            setState(() {
              _totalPages = document.pagesCount;
              _isLoaded = true;
            });
          },
          onPageChanged: (page) {
            if (!mounted) return;
            setState(() => _currentPage = page);
          },
          builders: pdfx.PdfViewBuilders<pdfx.DefaultBuilderOptions>(
            options: const pdfx.DefaultBuilderOptions(),
            documentLoaderBuilder: (_) => const Center(
              child: CircularProgressIndicator(color: AppColor.emeraldTeal),
            ),
            pageLoaderBuilder: (_) => const Center(
              child: CircularProgressIndicator(color: AppColor.oceanBlue),
            ),
            errorBuilder: (_, error) => Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: Colors.redAccent,
                      size: 44.r,
                    ),
                    Gap(12.h),
                    Text(
                      'تعذر عرض المستند',
                      style: TextStyle(
                        color: AppColor.titleFormFiledColor(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 14.sp,
                      ),
                    ),
                    Gap(6.h),
                    Text(
                      'يمكنك فتحه في تطبيق خارجي بدلاً من ذلك.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColor.titleFormFiledColor(
                          context,
                        ).withValues(alpha: 0.65),
                        fontSize: 12.sp,
                      ),
                    ),
                    Gap(14.h),
                    TextButton.icon(
                      onPressed: _openExternal,
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('فتح في تطبيق خارجي'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Bottom Bar: التنقل + التنزيل
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 10.h),
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(
          color: AppColor.borderColor(context).withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildPageNavigator(),
          Gap(10.w),
          Expanded(child: _buildDownloadButton()),
        ],
      ),
    );
  }

  Widget _buildPageNavigator() {
    final textColor = AppColor.titleFormFiledColor(context);

    return Container(
      decoration: BoxDecoration(
        color: textColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _navButton(
            icon: Icons.keyboard_arrow_up_rounded,
            tooltip: 'الصفحة السابقة',
            onTap: _currentPage > 1 ? _previousPage : null,
          ),
          InkWell(
            onTap: _totalPages > 1 ? _showPageSheet : null,
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: Text(
                  '$_currentPage / $_totalPages',
                  key: ValueKey<int>(_currentPage),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ),
          ),
          _navButton(
            icon: Icons.keyboard_arrow_down_rounded,
            tooltip: 'الصفحة التالية',
            onTap: _currentPage < _totalPages ? _nextPage : null,
          ),
        ],
      ),
    );
  }

  Widget _navButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    final color = AppColor.titleFormFiledColor(context);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.all(8.r),
          child: Icon(
            icon,
            size: 22.r,
            color: enabled ? color : color.withValues(alpha: 0.25),
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadButton() {
    return Material(
      color: AppColor.emeraldTeal,
      borderRadius: BorderRadius.circular(20.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _isDownloading ? null : _downloadFile,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 13.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isDownloading)
                SizedBox(
                  width: 16.r,
                  height: 16.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                Icon(Icons.download_rounded, color: Colors.white, size: 18.r),
              Gap(8.w),
              Text(
                _isDownloading ? 'جاري الحفظ...' : 'تنزيل التقرير',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}