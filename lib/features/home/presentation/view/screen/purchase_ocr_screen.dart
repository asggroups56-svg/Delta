import 'dart:io';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_template/core/custom_widgets/custom_toast/custom_toast.dart';
import 'package:my_template/core/config/app_secrets.dart';
import 'package:my_template/core/services/gemini_invoice_ocr_service.dart';
import 'package:my_template/core/theme/app_colors.dart';
import 'package:my_template/core/utils/common_methods.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data model for a single extracted OCR field
// ─────────────────────────────────────────────────────────────────────────────
class OcrField {
  final String label;
  final String icon;
  String value;
  final Color accentColor;

  OcrField({
    required this.label,
    required this.icon,
    required this.value,
    required this.accentColor,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Data model for a single invoice line/item
// ─────────────────────────────────────────────────────────────────────────────
class _OcrVisualLine {
  final String text;
  final Rect box;

  _OcrVisualLine({required this.text, required this.box});
}

class OcrItem {
  final String itemCode;
  String description;
  final String quantity;
  final String price;
  final String charges;
  final String total;
  final String discount;
  String vat;
  final String net;

  OcrItem({
    required this.itemCode,
    required this.description,
    required this.quantity,
    required this.price,
    required this.charges,
    required this.total,
    required this.discount,
    required this.vat,
    required this.net,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
class PurchaseOcrScreen extends StatefulWidget {
  const PurchaseOcrScreen({super.key});

  @override
  State<PurchaseOcrScreen> createState() => _PurchaseOcrScreenState();
}

class _PurchaseOcrScreenState extends State<PurchaseOcrScreen>
    with TickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────────────
  File? _pickedImage;
  // File attachment (PDF / DOCX / image from file picker)
  File? _pickedFile;
  String? _pickedFileName;
  String? _pickedFileExt;
  int? _pickedFileSizeBytes;
  bool _isProcessing = false;
  bool _showResults = false;
  bool _invoiceDetailsExpanded = true;
  bool _invoiceItemsExpanded = true;
  final Set<int> _expandedInvoiceItems = {};
  String _rawOcrText = '';
  List<OcrField> _fields = [];
  // كل أصناف الفاتورة، وليس أول صنف فقط
  List<OcrItem> _items = [];

  int get _filledFieldsCount => _fields
      .where((field) => field.value.trim().isNotEmpty && field.value != '—')
      .length;

  bool get _hasExtractedData => _items.isNotEmpty || _filledFieldsCount > 0;

  // ── Animations ─────────────────────────────────────────────────────────────
  late AnimationController _laserCtrl;
  late Animation<double> _laserAnim;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  late AnimationController _resultFadeCtrl;
  late Animation<double> _resultFade;

  // ── ML Kit ─────────────────────────────────────────────────────────────────
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _laserCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _laserAnim = Tween<double>(
      begin: 0.03,
      end: 0.97,
    ).animate(CurvedAnimation(parent: _laserCtrl, curve: Curves.easeInOut));

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _resultFadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _resultFade = CurvedAnimation(
      parent: _resultFadeCtrl,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _laserCtrl.dispose();
    _pulseCtrl.dispose();
    _resultFadeCtrl.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  // ── Pick image from camera or gallery ─────────────────────────────────────
  Future<void> _pickImage(ImageSource source) async {
    HapticFeedback.mediumImpact();
    final XFile? file = await _imagePicker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 2000,
    );
    if (file == null) return;

    setState(() {
      _pickedImage = File(file.path);
      _pickedFile = null;
      _pickedFileName = null;
      _pickedFileExt = null;
      _pickedFileSizeBytes = null;
      _showResults = false;
      _isProcessing = true;
      _rawOcrText = '';
      _fields = [];
      _items = [];
    });
    _resultFadeCtrl.reset();

    await _runOcr(File(file.path));
  }

  // ── Pick file (PDF / image / document) ────────────────────────────────────
  Future<void> _pickFile() async {
    HapticFeedback.mediumImpact();
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (result.isEmpty) return;

    final pf = result.first;
    final path = pf.path;
    if (path == null) return;

    final ext = (pf.extension ?? '').toLowerCase();
    final isImage = ['jpg', 'jpeg', 'png', 'webp', 'bmp'].contains(ext);

    // ── انسخ الملف لمجلد دائم بالتطبيق عشان نضمن استقرار المسار ──────────
    File stableFile;
    int pickedFileSizeBytes;
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final newPath =
          '${appDir.path}/picked_${DateTime.now().millisecondsSinceEpoch}.$ext';
      stableFile = await File(path).copy(newPath);
      pickedFileSizeBytes = await stableFile.length();
    } catch (e) {
      debugPrint('فشل نسخ الملف: $e');
      CommonMethods.showToast(
        message: 'تعذّر الوصول للملف المختار، حاول مرة أخرى.',
        type: ToastType.error,
      );
      return;
    }

    setState(() {
      _pickedFile = stableFile;
      _pickedFileName = pf.name;
      _pickedFileExt = ext;
      _pickedFileSizeBytes = pickedFileSizeBytes;
      _showResults = false;
      _isProcessing = true;
      _rawOcrText = '';
      _fields = [];
      _items = [];
      if (isImage) {
        _pickedImage = stableFile;
      } else {
        _pickedImage = null;
      }
    });
    _resultFadeCtrl.reset();

    if (isImage) {
      await _runOcr(stableFile);
    } else {
      await _runPdfOcr(pf.name);
    }
  }

  // ── PDF OCR simulation (real PDF text extraction needs a native plugin) ────
  // ── Real PDF OCR: render page(s) to image, then run ML Kit ────────────────
  Future<void> _runPdfOcr(String fileName) async {
    if (_pickedFile == null) return;

    try {
      final doc = await PdfDocument.openFile(_pickedFile!.path);
      File? firstPageImageFile;

      if (doc.pagesCount > 0) {
        final page = await doc.getPage(1);
        final pageImage = await page.render(
          width: page.width * 1.5,
          height: page.height * 1.5,
          format: PdfPageImageFormat.png,
        );
        await page.close();

        if (pageImage != null) {
          final tempDir = await getTemporaryDirectory();
          final imgFile = File(
            '${tempDir.path}/pdf_preview_${DateTime.now().millisecondsSinceEpoch}.png',
          );
          await imgFile.writeAsBytes(pageImage.bytes);
          firstPageImageFile = imgFile;
        }
      }

      await doc.close();

      if (!mounted) return;

      List<OcrField> extracted;
      List<OcrItem> extractedItems;
      String rawText;
      var usedLocalFallback = false;

      Future<String> recognizeFirstPageLocally() async {
        final imageFile = firstPageImageFile;
        if (imageFile == null) {
          throw StateError('Unable to render the first PDF page for OCR.');
        }
        final recognized = await _textRecognizer.processImage(
          InputImage.fromFile(imageFile),
        );
        return _buildLayoutAwareOcrText(recognized);
      }

      try {
        final geminiResult = await GeminiInvoiceOcrService().extractInvoice(
          file: _pickedFile!,
          apiKey: AppSecrets.geminiApiKey,
        );
        if (!mounted) return;

        extracted = geminiResult.fields.entries
            .map(
              (e) => OcrField(
                label: e.key,
                icon: '📄',
                value: e.value?.toString() ?? '',
                accentColor: AppColor.emeraldTeal,
              ),
            )
            .toList();
        extractedItems = _parseGeminiInvoiceItems(geminiResult.items);
        rawText = geminiResult.rawJson;

        if (extractedItems.isEmpty && firstPageImageFile != null) {
          final localText = await recognizeFirstPageLocally();
          extractedItems = _parseInvoiceItems(localText);
          if (extracted.isEmpty) {
            extracted = _parseInvoiceFields(localText);
          }
          if (extractedItems.isNotEmpty) rawText = localText;
        }
      } on DioException catch (error) {
        if (firstPageImageFile == null) rethrow;
        debugPrint(
          'PDF cloud OCR failed (${error.type}, status ${error.response?.statusCode}); using local OCR.',
        );
        rawText = await recognizeFirstPageLocally();
        extracted = _parseInvoiceFields(rawText);
        extractedItems = _parseInvoiceItems(rawText);
        usedLocalFallback = true;
      }
      if (!mounted) return;

      setState(() {
        _fields = extracted;
        _items = extractedItems;
        _invoiceDetailsExpanded = true;
        _invoiceItemsExpanded = true;
        _expandedInvoiceItems.clear();
        _rawOcrText = rawText.trim().isEmpty
            ? '⚠️ لم يتم العثور على نص قابل للقراءة داخل الملف.\n\nاسم الملف: $fileName'
            : rawText;
        // اعرض أول صفحة كصورة معاينة داخل الـ scanner area
        if (firstPageImageFile != null) {
          _pickedImage = firstPageImageFile;
        }
        _isProcessing = false;
        _showResults = true;
      });
      _resultFadeCtrl.forward();

      final filledCount = _fields.where((f) => f.value != '—').length;
      if (usedLocalFallback) {
        CommonMethods.showToast(
          message: _items.isEmpty
              ? 'تعذّر الاتصال بخدمة OCR؛ عُرضت القراءة المحلية ولم يتم العثور على أصناف.'
              : 'تعذّر الاتصال بخدمة OCR؛ تم عرض ${_items.length} صنف من القراءة المحلية.',
          type: ToastType.warning,
        );
      } else if (filledCount > 0) {
        CommonMethods.showToast(
          message: _items.isEmpty
              ? 'تم استخراج بيانات الفاتورة، لكن لم يتم العثور على أصناف.'
              : 'تم استخراج ${_items.length} صنف و$filledCount حقل من ملف PDF بنجاح!',
          type: _items.isEmpty ? ToastType.warning : ToastType.success,
        );
      } else {
        CommonMethods.showToast(
          message: 'تعذّر استخراج بيانات واضحة، يرجى مراجعة الحقول يدوياً.',
          type: ToastType.warning,
        );
      }
    } catch (e, st) {
      debugPrint('PDF OCR error: $e');
      debugPrint('$st');
      if (mounted) {
        setState(() => _isProcessing = false);
        CommonMethods.showToast(
          message: 'حدث خطأ أثناء قراءة الملف: ${e.toString()}',
          type: ToastType.error,
        );
      }
    }
  }

  // ── Run real ML Kit OCR ────────────────────────────────────────────────────
  Future<void> _runOcr(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognized = await _textRecognizer.processImage(
        inputImage,
      );

      final raw = _buildLayoutAwareOcrText(recognized);
      setState(() => _rawOcrText = raw);

      final extractedItems = _parseInvoiceItems(raw);
      final extracted = _parseInvoiceFields(raw);

      await Future.delayed(const Duration(milliseconds: 400));

      if (mounted) {
        setState(() {
          _fields = extracted;
          _items = extractedItems;
          _invoiceDetailsExpanded = true;
          _invoiceItemsExpanded = true;
          _expandedInvoiceItems.clear();
          _isProcessing = false;
          _showResults = true;
        });
        _resultFadeCtrl.forward();
        CommonMethods.showToast(
          message: _hasExtractedData
              ? 'تم استخراج ${_items.length} صنف و${_filledFieldsCount} حقول من الفاتورة.'
              : 'لم تُقرأ بيانات كافية. راجع الصورة أو أدخل الحقول يدوياً.',
          type: _hasExtractedData ? ToastType.success : ToastType.warning,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        CommonMethods.showToast(
          message: 'تعذّر قراءة الصورة، تأكد من وضوح الفاتورة.',
          type: ToastType.error,
        );
      }
    }
  }

  // ── Build OCR text using the REAL visual layout ───────────────────────────
  // ML Kit's recognized.text may reorder table cells. For invoices we must
  // preserve the row/column geometry first, then parse the rows.
  String _cleanOcrWatermarks(String raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final words = trimmed.split(RegExp(r'\s+'));
      // Skip repeated-word watermark lines like "COPY COPY COPY COPY"
      if (words.length >= 3 && words.toSet().length == 1) continue;
      if (!seen.add(trimmed)) continue;
      result.add(trimmed);
    }
    return result.join('\n');
  }

  String _buildLayoutAwareOcrText(RecognizedText recognized) {
    final lines = <_OcrVisualLine>[];

    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isEmpty) continue;
        lines.add(_OcrVisualLine(text: text, box: line.boundingBox));
      }
    }

    if (lines.isEmpty) return recognized.text;

    lines.sort((a, b) {
      final dy = a.box.center.dy.compareTo(b.box.center.dy);
      if (dy != 0) return dy;
      return a.box.left.compareTo(b.box.left);
    });

    final rows = <List<_OcrVisualLine>>[];

    for (final line in lines) {
      int? bestRow;
      double bestDistance = double.infinity;

      for (int i = 0; i < rows.length; i++) {
        final row = rows[i];
        final minTop = row
            .map((e) => e.box.top)
            .reduce((a, b) => a < b ? a : b);
        final maxBottom = row
            .map((e) => e.box.bottom)
            .reduce((a, b) => a > b ? a : b);
        final rowCenter = (minTop + maxBottom) / 2;
        final lineCenter = line.box.center.dy;
        final rowHeight = maxBottom - minTop;
        final lineHeight = line.box.height;

        // Same visual row: overlapping vertically or very close centers.
        final overlaps = line.box.bottom >= minTop && line.box.top <= maxBottom;
        final tolerance =
            (rowHeight > lineHeight ? rowHeight : lineHeight) * 0.55 + 4;
        final distance = (lineCenter - rowCenter).abs();

        if (overlaps || distance <= tolerance) {
          if (distance < bestDistance) {
            bestDistance = distance;
            bestRow = i;
          }
        }
      }

      if (bestRow == null) {
        rows.add([line]);
      } else {
        rows[bestRow].add(line);
      }
    }

    final buffer = StringBuffer();
    for (final row in rows) {
      row.sort((a, b) => a.box.left.compareTo(b.box.left));
      buffer.writeln(row.map((e) => e.text).join(' '));
    }

    return buffer.toString().trim();
  }

  String _normalizeInvoiceDigits(String value) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    return value.split('').map((char) {
      final a = arabic.indexOf(char);
      if (a >= 0) return a.toString();

      final p = persian.indexOf(char);
      if (p >= 0) return p.toString();

      return char;
    }).join();
  }

  bool _isInvoiceNumberToken(String token) {
    return RegExp(r'^-?\d[\d,]*(?:\.\d+)?$').hasMatch(token);
  }

  List<OcrItem> _parseGeminiInvoiceItems(List<Map<String, dynamic>> rows) {
    String normalizeLabel(String value) {
      return value
          .toLowerCase()
          .replaceAll('ـ', '')
          .replaceAll(RegExp(r'[\s:：.,/\\_()%٪-]+'), '');
    }

    String readValue(
      Map<String, dynamic> row, {
      required List<String> exactLabels,
      List<String> partialLabels = const [],
      List<String> excludedPartialLabels = const [],
    }) {
      final normalizedEntries = row.entries
          .map((entry) => (normalizeLabel(entry.key), entry.value))
          .toList();

      for (final label in exactLabels) {
        final normalizedLabel = normalizeLabel(label);
        for (final entry in normalizedEntries) {
          if (entry.$1 == normalizedLabel) {
            final value = _normalizeInvoiceDigits(
              entry.$2?.toString() ?? '',
            ).trim();
            if (value.isNotEmpty && value.toLowerCase() != 'null') {
              return value;
            }
          }
        }
      }

      for (final entry in normalizedEntries) {
        final excluded = excludedPartialLabels.any(
          (label) => entry.$1.contains(normalizeLabel(label)),
        );
        if (excluded) continue;
        if (partialLabels.any(
          (label) => entry.$1.contains(normalizeLabel(label)),
        )) {
          final value = _normalizeInvoiceDigits(
            entry.$2?.toString() ?? '',
          ).trim();
          if (value.isNotEmpty && value.toLowerCase() != 'null') {
            return value;
          }
        }
      }
      return '—';
    }

    return rows
        .map((row) {
          final itemCode = readValue(
            row,
            exactLabels: ['item code', 'code', 'رمز الصنف', 'كود الصنف'],
            partialLabels: ['itemcode', 'رمزالصنف', 'كودالصنف'],
          );
          final description = readValue(
            row,
            exactLabels: [
              'item',
              'item name',
              'description',
              'الصنف',
              'الوصف',
              'اسم الصنف',
            ],
            partialLabels: ['itemdescription', 'productname', 'الصنف', 'الوصف'],
            excludedPartialLabels: ['code', 'رمز', 'كود'],
          );
          final resolvedDescription = description == '—' && itemCode != '—'
              ? 'صنف رقم $itemCode'
              : description;

          return OcrItem(
            itemCode: itemCode,
            description: resolvedDescription,
            quantity: readValue(
              row,
              exactLabels: ['qty', 'quantity', 'الكمية', 'العدد'],
              partialLabels: ['qty', 'quantity', 'الكمية'],
            ),
            price: readValue(
              row,
              exactLabels: ['price', 'unit price', 'السعر', 'سعر الوحدة'],
              partialLabels: ['price', 'السعر', 'unitprice'],
            ),
            charges: readValue(
              row,
              exactLabels: ['charges', 'fees', 'الرسوم'],
              partialLabels: ['charges', 'fees', 'الرسوم'],
            ),
            total: readValue(
              row,
              exactLabels: ['total', 'الإجمالي', 'الاجمالي', 'المجموع'],
              partialLabels: ['total', 'الإجمالي', 'الاجمالي', 'المجموع'],
            ),
            discount: readValue(
              row,
              exactLabels: ['discount', 'dis', 'الخصم'],
              partialLabels: ['discount', 'الخصم'],
            ),
            vat: readValue(
              row,
              exactLabels: ['vat', 'tax', 'الضريبة', 'ضريبة القيمة المضافة'],
              partialLabels: ['vat', 'tax', 'الضريبة'],
            ),
            net: readValue(
              row,
              exactLabels: ['net', 'الصافي'],
              partialLabels: ['net', 'الصافي'],
            ),
          );
        })
        .where(
          (item) =>
              item.description != '—' ||
              item.itemCode != '—' ||
              item.total != '—' ||
              item.net != '—',
        )
        .toList();
  }

  // ── Extract ALL invoice line items from layout-preserved rows ─────────────
  List<OcrItem> _parseInvoiceItems(String text) {
    final normalizedText = _normalizeInvoiceDigits(text);
    final lines = normalizedText
        .split(RegExp(r'\r?\n'))
        .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final stockItems = <OcrItem>[];
    OcrItem? currentStockItem;
    final stockRowPattern = RegExp(r'^\d{1,3}\s+(\d{4,8}/\d{1,2})\s+(.+)$');
    final amountPattern = RegExp(r'-?\d[\d,]*\.\d{2}');

    for (final line in lines) {
      final stockRow = stockRowPattern.firstMatch(line);
      if (stockRow != null) {
        currentStockItem = null;
        final details = stockRow.group(2)!;
        final amounts = amountPattern
            .allMatches(details)
            .map((match) => match.group(0)!.replaceAll(',', ''))
            .toList();
        final firstAmount = amountPattern.firstMatch(details);
        if (amounts.length < 4 || firstAmount == null) continue;

        final description = details.substring(0, firstAmount.start).trim();
        currentStockItem = OcrItem(
          itemCode: stockRow.group(1)!,
          description: description.isEmpty ? stockRow.group(1)! : description,
          quantity: '1',
          price: amounts.first,
          charges: amounts[1],
          total: amounts.last,
          discount: amounts[amounts.length - 2],
          vat: '—',
          net: amounts.last,
        );
        stockItems.add(currentStockItem);
        continue;
      }

      if (currentStockItem != null &&
          RegExp(r'\bV\s*\d+(?:\.\d+)?\s*%').hasMatch(line)) {
        final taxAmounts = amountPattern
            .allMatches(line)
            .map((match) => match.group(0)!.replaceAll(',', ''))
            .toList();
        if (taxAmounts.isNotEmpty) {
          currentStockItem.vat = taxAmounts.first;
        }
      }
    }

    if (stockItems.isNotEmpty) return stockItems;

    bool isNumber(String value) {
      final v = value
          .replaceAll(',', '')
          .replaceAll('٫', '.')
          .replaceAll('٬', '')
          .trim();
      return RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(v);
    }

    String cleanNumber(String value) {
      return value.replaceAll('٫', '.').replaceAll('٬', '').trim();
    }

    String? extractCode(String token) {
      final cleaned = token.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
      final digits = cleaned.replaceAll(RegExp(r'[^0-9]'), '');

      if (digits.length < 3 || digits.length > 8) return null;

      // Do not treat prices/totals as item codes.
      if (token.contains('.') || token.contains(',') || token.contains('٫')) {
        return null;
      }

      if (RegExp(r'^\d{3,8}$').hasMatch(cleaned)) return digits;

      // OCR variants such as: ois3495 / ois-3495 / ABC3495
      final letters = cleaned.replaceAll(RegExp(r'[0-9]'), '');
      if (letters.isNotEmpty &&
          letters.length <= 6 &&
          RegExp(r'^[A-Za-z]+$').hasMatch(letters)) {
        return digits;
      }

      return null;
    }

    String? findCodeInTokens(List<String> tokens) {
      // Prefer codes at the far right/left edges because invoice codes are
      // normally outside the numeric amount columns.
      final order = <int>[];
      for (int i = tokens.length - 1; i >= 0; i--) order.add(i);
      for (int i = 0; i < tokens.length; i++) {
        if (!order.contains(i)) order.add(i);
      }

      for (final i in order) {
        final code = extractCode(tokens[i]);
        if (code != null) return code;
      }
      return null;
    }

    bool isTotalsLine(String line) {
      final lower = line.toLowerCase();
      return lower.contains('total') ||
          lower.contains('subtotal') ||
          lower.contains('net before') ||
          lower.contains('vat %') ||
          lower.contains('discount') ||
          lower.contains('الإجمالي') ||
          lower.contains('المجموع') ||
          lower.contains('الصافي قبل') ||
          lower.contains('ضريبة قيمة') ||
          lower.contains('الخصم');
    }

    // We deliberately do NOT require the ITEM header. OCR can lose/reorder
    // headers while still detecting the actual item rows correctly.
    final rows = <String>[];
    String? current;

    for (final line in lines) {
      if (isTotalsLine(line)) {
        if (current != null) {
          rows.add(current);
          current = null;
        }
        continue;
      }

      final tokens = line.split(RegExp(r'\s+'));
      final code = findCodeInTokens(tokens);
      final numericCount = tokens.where(isNumber).length;

      // A real item row normally has code + at least 5 numeric cells:
      // NET, VAT, TOTAL, PRICE, QTY (discount may add a sixth).
      if (code != null && numericCount >= 5) {
        if (current != null) rows.add(current);
        current = line;
      } else if (current != null) {
        // Continuation of item description.
        current = '$current $line';
      }
    }
    if (current != null) rows.add(current);

    final result = <OcrItem>[];

    for (final rowText in rows) {
      final tokens = rowText.split(RegExp(r'\s+'));

      int? codeIndex;
      String? code;
      for (int i = tokens.length - 1; i >= 0; i--) {
        final c = extractCode(tokens[i]);
        if (c != null) {
          codeIndex = i;
          code = c;
          break;
        }
      }
      if (code == null || codeIndex == null) continue;

      final numeric = <String>[];
      for (int i = 0; i < tokens.length; i++) {
        if (i == codeIndex) continue;
        if (isNumber(tokens[i])) numeric.add(cleanNumber(tokens[i]));
      }

      if (numeric.length < 5) continue;

      // Invoice column order after visual row reconstruction:
      // NET VAT [DISCOUNT] TOTAL PRICE QTY
      final hasDiscount = numeric.length >= 6;
      final values = hasDiscount
          ? numeric.sublist(numeric.length - 6)
          : numeric.sublist(numeric.length - 5);

      final net = values[0];
      final vat = values[1];
      final discount = hasDiscount ? values[2] : '—';
      final total = hasDiscount ? values[3] : values[2];
      final price = hasDiscount ? values[4] : values[3];
      final quantity = hasDiscount ? values[5] : values[4];

      // Remove the numeric cells and code from the row to get the description.
      final descriptionParts = <String>[];
      int numericUsed = 0;
      for (int i = 0; i < tokens.length; i++) {
        if (i == codeIndex) continue;
        if (isNumber(tokens[i]) && numericUsed < values.length) {
          numericUsed++;
          continue;
        }
        descriptionParts.add(tokens[i]);
      }

      var description = descriptionParts
          .join(' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (description.isEmpty) description = 'صنف رقم $code';

      result.add(
        OcrItem(
          itemCode: code,
          description: description,
          quantity: quantity,
          price: price,
          charges: '—',
          total: total,
          discount: discount,
          vat: vat,
          net: net,
        ),
      );
    }

    // Unique by code + financial values. This also handles duplicated OCR rows.
    final unique = <String, OcrItem>{};
    for (final item in result) {
      unique['${item.itemCode}|${item.quantity}|${item.price}|${item.total}|${item.net}'] =
          item;
    }

    return unique.values.toList();
  }

  // Extract invoice labels from the recognized text instead of assuming
  // that every invoice has the same set of fields.
  List<OcrField> _parseInvoiceFields(String text) {
    final lines = _normalizeInvoiceDigits(text)
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    const accents = [
      Color(0xFF06B6D4),
      Color(0xFF4F46E5),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFF8B5CF6),
      Color(0xFFEF4444),
    ];
    final fields = <OcrField>[];
    final seen = <String>{};

    bool hasLetters(String value) =>
        RegExp(r'[A-Za-z\u0600-\u06FF]').hasMatch(value);

    String clean(String value) =>
        value.replaceAll(RegExp(r'^[\s#№:：=\-–—]+|[\s#№:：=\-–—]+$'), '').trim();

    for (final line in lines) {
      final parts = line
          .split(RegExp(r'[:=：]'))
          .map(clean)
          .where((part) => part.isNotEmpty)
          .toList();

      String? label;
      String? value;
      for (var i = 0; i < parts.length - 1; i++) {
        final left = parts[i];
        final right = parts[i + 1];
        if (hasLetters(left) && !RegExp(r'^\d[\d\s,./-]*$').hasMatch(left)) {
          label = left;
          value = right;
          break;
        }
        if (hasLetters(right) && RegExp(r'^\d[\d\s,./-]*$').hasMatch(left)) {
          label = right;
          value = left;
          break;
        }
      }

      if (label == null) {
        final numberMatches = RegExp(r'\d[\d,./-]*').allMatches(line).toList();
        if (numberMatches.length == 1) {
          final match = numberMatches.single;
          final before = clean(line.substring(0, match.start));
          final after = clean(line.substring(match.end));
          if (hasLetters(before)) {
            label = before;
            value = match.group(0);
          } else if (hasLetters(after)) {
            label = after;
            value = match.group(0);
          }
        }
      }

      if (label == null || value == null || !hasLetters(label)) continue;
      final identity = '${label.toLowerCase()}|${value.toLowerCase()}';
      if (!seen.add(identity)) continue;

      fields.add(
        OcrField(
          label: label,
          icon: '•',
          value: value,
          accentColor: accents[fields.length % accents.length],
        ),
      );
    }

    return fields;
  }

  // ── Confirm & post ─────────────────────────────────────────────────────────
  void _confirmPost() {
    HapticFeedback.mediumImpact();
    CommonMethods.showToast(
      message: 'تم ترحيل الفاتورة إلى قيود اليومية بنجاح! ✅',
      type: ToastType.success,
    );
    Navigator.pop(context);
  }

  // ───────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffoldColor(context),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 30.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(12.h),
            _buildHeaderBadge(),
            Gap(16.h),
            _buildScannerArea(),
            Gap(16.h),
            _buildPickerButtons(),
            Gap(20.h),
            if (_isProcessing) _buildProcessingCard(),
            if (_showResults &&
                (_rawOcrText.trim().isNotEmpty ||
                    _fields.isNotEmpty ||
                    _items.isNotEmpty)) ...[
              FadeTransition(
                opacity: _resultFade,
                child: Column(
                  children: [
                    _buildOcrTable(),
                    Gap(12.h),
                    Gap(20.h),
                    if (_hasExtractedData) ...[
                      _buildAccountingSection(),
                      Gap(20.h),
                      _buildConfirmButton(),
                    ],
                  ],
                ),
              ),
            ] else if (!_isProcessing &&
                _pickedImage == null &&
                _pickedFile == null) ...[
              _buildEmptyHint(),
            ],
          ],
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColor.appBarColor(context),
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColor.appBarTextColor(context),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'مسح الفواتير بالذكاء الاصطناعي',
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.w700,
          color: AppColor.appBarTextColor(context),
          fontFamily: 'Tajawal',
        ),
      ),
      actions: [
        Container(
          margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF06B6D4)],
            ),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.document_scanner_rounded,
                color: AppColor.buttonTextColor(context),
                size: 11.r,
              ),
              Gap(4.w),
              Text(
                'OCR AI',
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColor.buttonTextColor(context),
                  fontFamily: 'Tajawal',
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Header badge ──────────────────────────────────────────────────────────
  Widget _buildHeaderBadge() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF4F46E5).withValues(alpha: 0.18),
            const Color(0xFF06B6D4).withValues(alpha: 0.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColor.titleFormFiledColor(context),
              size: 20.r,
            ),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'استخراج بيانات الفاتورة تلقائياً',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColor.titleFormFiledColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
                Gap(2.h),
                Text(
                  'التقط صورة أو اختر من المعرض أو ارفع ملف PDF',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColor.darkTextColor(context),
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Scanner area ──────────────────────────────────────────────────────────
  Widget _buildScannerArea() {
    return Container(
      height: 230.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: _showResults
              ? AppColor.emeraldTeal.withValues(alpha: 0.7)
              : const Color(0xFF4F46E5).withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color:
                (_showResults ? AppColor.emeraldTeal : const Color(0xFF4F46E5))
                    .withValues(alpha: 0.15),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Image preview or placeholder ──────────────────────────────
            if (_pickedImage != null)
              Positioned.fill(
                child: Image.file(
                  _pickedImage!,
                  fit: BoxFit.cover,
                  color: _isProcessing
                      ? Colors.black.withValues(alpha: 0.45)
                      : _showResults
                      ? Colors.black.withValues(alpha: 0.30)
                      : null,
                  colorBlendMode: BlendMode.darken,
                ),
              )
            else if (_pickedFile != null && _pickedImage == null)
              // ── PDF file preview panel ─────────────────────────────────
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1A0A2E),
                        const Color(0xFF2D1B69).withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.r),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFEF4444,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: const Color(
                                0xFFEF4444,
                              ).withValues(alpha: 0.4),
                            ),
                          ),
                          child: Icon(
                            Icons.picture_as_pdf_rounded,
                            color: const Color(0xFFEF4444),
                            size: 42.r,
                          ),
                        ),
                        Gap(10.h),
                        Text(
                          _pickedFileName ?? 'ملف PDF',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColor.titleFormFiledColor(context),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        Gap(4.h),
                        Text(
                          '${((_pickedFileSizeBytes ?? 0) / 1024).toStringAsFixed(1)} KB  •  PDF',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppColor.darkTextColor(context),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColor.titleFormFiledColor(context),
                        AppColor.textFormFillColor(context),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: _pulseAnim,
                          child: Icon(
                            Icons.document_scanner_outlined,
                            color: const Color(
                              0xFF4F46E5,
                            ).withValues(alpha: 0.7),
                            size: 52.r,
                          ),
                        ),
                        Gap(10.h),
                        Text(
                          'اختر صورة أو ارفع ملف للبدء',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColor.darkTextColor(context),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Corner guides ─────────────────────────────────────────────
            Positioned(
              top: 14.r,
              left: 14.r,
              child: _corner(isTop: true, isLeft: true),
            ),
            Positioned(
              top: 14.r,
              right: 14.r,
              child: _corner(isTop: true, isLeft: false),
            ),
            Positioned(
              bottom: 14.r,
              left: 14.r,
              child: _corner(isTop: false, isLeft: true),
            ),
            Positioned(
              bottom: 14.r,
              right: 14.r,
              child: _corner(isTop: false, isLeft: false),
            ),

            // ── Scan laser ────────────────────────────────────────────────
            if (!_showResults)
              AnimatedBuilder(
                animation: _laserAnim,
                builder: (ctx, child) => Positioned(
                  top: _laserAnim.value * 218.h,
                  left: 18.w,
                  right: 18.w,
                  child: Container(
                    height: 2.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Colors.transparent,
                          Color(0xFF06B6D4),
                          Color(0xFF4F46E5),
                          Color(0xFF06B6D4),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF06B6D4).withValues(alpha: 0.9),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Success overlay ───────────────────────────────────────────
            if (_showResults)
              Positioned(
                bottom: 12.h,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.emeraldTeal.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: AppColor.titleFormFiledColor(context),
                          size: 14.r,
                        ),
                        Gap(6.w),
                        Text(
                          'تم استخراج ${_fields.length} حقل بنجاح',
                          style: TextStyle(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColor.titleFormFiledColor(context),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _corner({required bool isTop, required bool isLeft}) {
    return Container(
      width: 20.r,
      height: 20.r,
      decoration: BoxDecoration(
        border: Border(
          top: isTop
              ? const BorderSide(color: Color(0xFF06B6D4), width: 2.5)
              : BorderSide.none,
          bottom: !isTop
              ? const BorderSide(color: Color(0xFF06B6D4), width: 2.5)
              : BorderSide.none,
          left: isLeft
              ? const BorderSide(color: Color(0xFF06B6D4), width: 2.5)
              : BorderSide.none,
          right: !isLeft
              ? const BorderSide(color: Color(0xFF06B6D4), width: 2.5)
              : BorderSide.none,
        ),
      ),
    );
  }

  // ── Picker buttons ────────────────────────────────────────────────────────
  Widget _buildPickerButtons() {
    return Column(
      children: [
        // ── Row 1: image sources ──────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _pickerBtn(
                label: 'كاميرا',
                icon: Icons.camera_alt_rounded,
                color: const Color(0xFF4F46E5),
                onTap: () => _pickImage(ImageSource.camera),
              ),
            ),
            Gap(10.w),
            Expanded(
              child: _pickerBtn(
                label: 'معرض الصور',
                icon: Icons.photo_library_rounded,
                color: const Color(0xFF0EA5E9),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ),
            Gap(10.w),
            Expanded(
              child: _pickerBtn(
                label: 'إعادة المسح',
                icon: Icons.refresh_rounded,
                color: const Color(0xFF10B981),
                onTap: () {
                  setState(() {
                    _pickedImage = null;
                    _pickedFile = null;
                    _pickedFileName = null;
                    _pickedFileExt = null;
                    _pickedFileSizeBytes = null;
                    _showResults = false;
                    _fields = [];
                    _items = [];
                    _rawOcrText = '';
                  });
                },
              ),
            ),
          ],
        ),
        Gap(10.h),
        // ── Row 2: file upload ────────────────────────────────────────────
        _buildFileUploadRow(),
      ],
    );
  }

  // ── File upload row ───────────────────────────────────────────────────────
  Widget _buildFileUploadRow() {
    final hasPicked = _pickedFile != null;
    return InkWell(
      onTap: _pickFile,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: hasPicked
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.14)
              : AppColor.textFormFillColor(context),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: hasPicked
                ? const Color(0xFF8B5CF6).withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.12),
            width: hasPicked ? 1.4 : 1.0,
          ),
        ),
        child: hasPicked
            ? _buildFilePreviewRow()
            : _buildFileUploadPlaceholder(),
      ),
    );
  }

  Widget _buildFileUploadPlaceholder() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            Icons.upload_file_rounded,
            color: const Color(0xFF8B5CF6),
            size: 20.r,
          ),
        ),
        Gap(12.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'رفع ملف (PDF / صورة)',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: AppColor.titleFormFiledColor(context),
                fontFamily: 'Tajawal',
              ),
            ),
            Text(
              'يدعم: PDF • JPG • PNG • WEBP',
              style: TextStyle(
                fontSize: 9.5.sp,
                color: AppColor.darkTextColor(context),
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8B5CF6), Color(0xFF4F46E5)],
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            'اختيار',
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: AppColor.titleFormFiledColor(context),
              fontFamily: 'Tajawal',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilePreviewRow() {
    final ext = (_pickedFileExt ?? '').toUpperCase();
    final sizeKb = ((_pickedFileSizeBytes ?? 0) / 1024).toStringAsFixed(1);
    final isPdf = ext == 'PDF';

    return Row(
      children: [
        // File type icon
        Container(
          width: 44.r,
          height: 44.r,
          decoration: BoxDecoration(
            color: isPdf
                ? const Color(0xFFEF4444).withValues(alpha: 0.15)
                : const Color(0xFF0EA5E9).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
                color: isPdf
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF0EA5E9),
                size: 20.r,
              ),
              Text(
                ext,
                style: TextStyle(
                  fontSize: 7.sp,
                  fontWeight: FontWeight.bold,
                  color: isPdf
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF0EA5E9),
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
        Gap(12.w),
        // File name + size
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _pickedFileName ?? 'ملف مرفق',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.titleFormFiledColor(context),
                  fontFamily: 'Tajawal',
                ),
              ),
              Gap(2.h),
              Text(
                '$sizeKb KB  •  $ext',
                style: TextStyle(
                  fontSize: 9.5.sp,
                  color: AppColor.darkTextColor(context),
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
        ),
        // Change button
        GestureDetector(
          onTap: _pickFile,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              'تغيير',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF8B5CF6),
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pickerBtn({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 11.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22.r),
            Gap(4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                color: AppColor.titleFormFiledColor(context),
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Processing card ────────────────────────────────────────────────────────
  Widget _buildProcessingCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFF4F46E5).withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 40.r,
            height: 40.r,
            child: CircularProgressIndicator(
              color: const Color(0xFF06B6D4),
              strokeWidth: 3,
            ),
          ),
          Gap(14.h),
          Text(
            'جاري تحليل الفاتورة بالذكاء الاصطناعي...',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: AppColor.titleFormFiledColor(context),
              fontFamily: 'Tajawal',
            ),
          ),
          Gap(6.h),
          Text(
            'استخراج النص • تمييز الحقول • ترتيب البيانات',
            style: TextStyle(
              fontSize: 10.sp,
              color: AppColor.darkTextColor(context),
              fontFamily: 'Tajawal',
            ),
          ),
          Gap(16.h),
          // Processing steps
          _processingStep('قراءة الصورة وتحسين الجودة', true),
          _processingStep('استخراج النصوص بتقنية OCR', true),
          _processingStep('تحليل حقول الفاتورة', false),
        ],
      ),
    );
  }

  Widget _processingStep(String label, bool done) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: done
                ? AppColor.emeraldTeal
                : Colors.white.withValues(alpha: 0.3),
            size: 16.r,
          ),
          Gap(8.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: done
                  ? Colors.white.withValues(alpha: 0.8)
                  : Colors.white.withValues(alpha: 0.4),
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }

  // ── OCR Results Table ──────────────────────────────────────────────────────
  // ── OCR Results Table ──────────────────────────────────────────────────────
  // ── OCR Results List (card-based, no clipped text) ──────────────────────────
  // ── Invoice items table: displays every detected item ───────────────────────
  Widget _buildInvoiceItemsTable() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.cardColor(context),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: const Color(0xFF06B6D4).withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF06B6D4).withValues(alpha: 0.07),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF06B6D4).withValues(alpha: 0.18),
                    const Color(0xFF4F46E5).withValues(alpha: 0.10),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.inventory_2_rounded,
                    color: const Color(0xFF06B6D4),
                    size: 18.r,
                  ),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      'أصناف الفاتورة',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColor.titleFormFiledColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 9.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF06B6D4).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '${_items.length} أصناف',
                      style: TextStyle(
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF06B6D4),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.all(12.r),
              itemCount: _items.length,
              separatorBuilder: (_, _) => Gap(10.h),
              itemBuilder: (_, index) =>
                  _buildInvoiceItemCard(_items[index], index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceItemCard(OcrItem item, int index) {
    final isExpanded = _expandedInvoiceItems.contains(index);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isExpanded
              ? AppColor.emeraldTeal.withValues(alpha: 0.42)
              : AppColor.borderColor(context),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.emeraldTeal.withValues(
              alpha: isExpanded ? 0.07 : 0.025,
            ),
            blurRadius: isExpanded ? 14 : 7,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedInvoiceItems.remove(index);
                  } else {
                    _expandedInvoiceItems.add(index);
                  }
                });
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      width: 38.r,
                      height: 38.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColor.emeraldTeal.withValues(alpha: 0.18),
                            const Color(0xFF06B6D4).withValues(alpha: 0.09),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '${index + 1}'.padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColor.emeraldTeal,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.description,
                            maxLines: isExpanded ? 3 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              height: 1.45,
                              fontWeight: FontWeight.w700,
                              color: AppColor.titleFormFiledColor(context),
                              fontFamily: 'Tajawal',
                            ),
                          ),
                          Gap(5.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.cardColor(context),
                              borderRadius: BorderRadius.circular(7.r),
                            ),
                            child: Text(
                              'كود الصنف  ${item.itemCode}',
                              style: TextStyle(
                                fontSize: 9.sp,
                                color: AppColor.darkTextColor(context),
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gap(8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'الصافي',
                          style: TextStyle(
                            fontSize: 8.5.sp,
                            color: AppColor.darkTextColor(context),
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        Gap(2.h),
                        Text(
                          item.net,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColor.emeraldTeal,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                    Gap(5.w),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: AppColor.darkTextColor(context),
                        size: 20.r,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeInOut,
            child: isExpanded
                ? Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(
                          height: 1.h,
                          color: AppColor.borderColor(context),
                        ),
                        Gap(10.h),
                        Wrap(
                          spacing: 7.w,
                          runSpacing: 7.h,
                          children: [
                            _itemValueChip(
                              icon: Icons.numbers_rounded,
                              label: 'الكمية',
                              value: item.quantity,
                            ),
                            _itemValueChip(
                              icon: Icons.sell_rounded,
                              label: 'السعر',
                              value: item.price,
                            ),
                            _itemValueChip(
                              icon: Icons.payments_rounded,
                              label: 'الرسوم',
                              value: item.charges,
                            ),
                            _itemValueChip(
                              icon: Icons.calculate_rounded,
                              label: 'الإجمالي',
                              value: item.total,
                            ),
                            _itemValueChip(
                              icon: Icons.discount_rounded,
                              label: 'الخصم',
                              value: item.discount,
                            ),
                            _itemValueChip(
                              icon: Icons.percent_rounded,
                              label: 'الضريبة',
                              value: item.vat,
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _itemValueChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: AppColor.cardSurfaceColor(context),
        borderRadius: BorderRadius.circular(9.r),
        border: Border.all(color: AppColor.borderColor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.r, color: const Color(0xFF06B6D4)),
          Gap(5.w),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 9.sp,
              color: AppColor.darkTextColor(context),
              fontFamily: 'Tajawal',
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w700,
              color: AppColor.titleFormFiledColor(context),
              fontFamily: 'Tajawal',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required String count,
    required bool expanded,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: accentColor.withValues(alpha: 0.075),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: accentColor, size: 19.r),
              ),
              Gap(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColor.titleFormFiledColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 9.sp,
                        color: AppColor.darkTextColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                constraints: BoxConstraints(minWidth: 30.w),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  count,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
              Gap(6.w),
              AnimatedRotation(
                turns: expanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 220),
                child: Icon(
                  Icons.expand_more_rounded,
                  color: AppColor.darkTextColor(context),
                  size: 21.r,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── OCR Results Table ──────────────────────────────────────────────────────
  Widget _buildOcrTable() {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.cardColor(context),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: AppColor.emeraldTeal.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColor.emeraldTeal.withValues(alpha: 0.08),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _buildCollapsibleSectionHeader(
              icon: Icons.receipt_long_rounded,
              title: 'بيانات الفاتورة',
              subtitle: 'عرض وتعديل الحقول المستخرجة',
              count: '${_fields.length}',
              expanded: _invoiceDetailsExpanded,
              accentColor: AppColor.emeraldTeal,
              onTap: () => setState(
                () => _invoiceDetailsExpanded = !_invoiceDetailsExpanded,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeInOut,
              child: _invoiceDetailsExpanded
                  ? Column(
                      children: [
                        if (_fields.isNotEmpty)
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 12.h),
                            itemCount: _fields.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1.h,
                              color: AppColor.borderColor(context),
                            ),
                            itemBuilder: (context, i) =>
                                _buildOcrFieldCard(_fields[i], i),
                          ),
                        if (_items.isEmpty && _fields.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  color: AppColor.roseDanger,
                                  size: 18.r,
                                ),
                                Gap(8.w),
                                Expanded(
                                  child: Text(
                                    'لم يتم التعرّف على أصناف الفاتورة.',
                                    style: TextStyle(
                                      fontSize: 10.5.sp,
                                      color: AppColor.roseDanger,
                                      fontFamily: 'Tajawal',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (_fields.isEmpty &&
                            _items.isEmpty &&
                            _rawOcrText.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.all(16.r),
                            child: SelectableText(
                              _rawOcrText,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 12.sp,
                                height: 1.6,
                                color: AppColor.titleFormFiledColor(context),
                                fontFamily: 'Tajawal',
                              ),
                            ),
                          ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            if (_items.isNotEmpty) _buildItemsInsideMainTable(),

            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: AppColor.emeraldTeal,
                    size: 14.r,
                  ),
                  Gap(6.w),
                  Expanded(
                    child: Text(
                      _hasExtractedData
                          ? 'البيانات مستخرجة من الفاتورة • اضغط أي حقل لتعديله'
                          : 'لم يتعرّف الماسح على حقول كافية؛ راجع النص الممسوح',
                      style: TextStyle(
                        fontSize: 9.5.sp,
                        color: _hasExtractedData
                            ? AppColor.darkTextColor(context)
                            : AppColor.roseDanger,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── All invoice items inside the main OCR table ───────────────────────────
  Widget _buildItemsInsideMainTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1.h, color: AppColor.borderColor(context)),
        _buildCollapsibleSectionHeader(
          icon: Icons.inventory_2_rounded,
          title: 'أصناف الفاتورة',
          subtitle: 'اضغط على الصنف لعرض تفاصيله',
          count: '${_items.length}',
          expanded: _invoiceItemsExpanded,
          accentColor: const Color(0xFF4F46E5),
          onTap: () =>
              setState(() => _invoiceItemsExpanded = !_invoiceItemsExpanded),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeInOut,
          child: _invoiceItemsExpanded
              ? ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.all(12.r),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => Gap(10.h),
                  itemBuilder: (_, index) =>
                      _buildInvoiceItemCard(_items[index], index),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // Compact invoice-style key/value row; tapping a value keeps it editable.
  Widget _buildOcrFieldCard(OcrField field, int index) {
    return InkWell(
      onTap: () => _editField(index),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 11.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                field.label,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColor.darkTextColor(context),
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
            Gap(12.w),
            Expanded(
              flex: 3,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      field.value,
                      textAlign: TextAlign.end,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColor.titleFormFiledColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                  Gap(5.w),
                  Icon(
                    Icons.edit_outlined,
                    size: 13.r,
                    color: field.accentColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOcrRow({required int index, required OcrField field}) {
    final isEmpty = field.value == '—';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: index.isEven
          ? Colors.white.withValues(alpha: 0.02)
          : Colors.transparent,
      child: Row(
        children: [
          // Index
          Container(
            width: 26.r,
            height: 26.r,
            decoration: BoxDecoration(
              color: field.accentColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: FontWeight.bold,
                color: field.accentColor,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
          Gap(10.w),

          // Field label
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Text(field.icon, style: TextStyle(fontSize: 13.sp)),
                Gap(5.w),
                Expanded(
                  child: Text(
                    field.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColor.darkTextColor(context),
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Value
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: () => _editField(index),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: isEmpty
                      ? Colors.red.withValues(alpha: 0.08)
                      : field.accentColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isEmpty
                        ? Colors.red.withValues(alpha: 0.3)
                        : field.accentColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        field.value,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: isEmpty
                              ? Colors.red.withValues(alpha: 0.6)
                              : Colors.white,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                    Gap(4.w),
                    Icon(
                      Icons.edit_rounded,
                      size: 11.r,
                      color: field.accentColor.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Edit field inline ──────────────────────────────────────────────────────
  void _editField(int index) {
    final ctrl = TextEditingController(text: _fields[index].value);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColor.textFormFillColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'تعديل: ${_fields[index].label}',
          style: TextStyle(
            color: AppColor.titleFormFiledColor(context),
            fontFamily: 'Tajawal',
            fontSize: 14.sp,
          ),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(
            color: AppColor.titleFormFiledColor(context),
            fontFamily: 'Tajawal',
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColor.titleFormFiledColor(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: TextStyle(
                color: AppColor.titleFormFiledColor(
                  context,
                ).withValues(alpha: 0.54),
                fontFamily: 'Tajawal',
                fontSize: 12.sp,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.emeraldTeal,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () {
              setState(() => _fields[index].value = ctrl.text.trim());
              Navigator.pop(ctx);
            },
            child: Text(
              'حفظ',
              style: TextStyle(
                color: AppColor.titleFormFiledColor(context),
                fontFamily: 'Tajawal',
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Accounting section ─────────────────────────────────────────────────────
  String _accountCode = '5010 - مشتريات ومصروفات تشغيلية';

  Widget _buildAccountingSection() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColor.darkTextColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_rounded,
                color: const Color(0xFFF59E0B),
                size: 18.r,
              ),
              Gap(8.w),
              Text(
                'التوجيه المحاسبي',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.titleFormFiledColor(context),
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
          Gap(12.h),
          DropdownButtonFormField<String>(
            value: _accountCode,
            isExpanded: true,
            dropdownColor: AppColor.textFormFillColor(context),
            style: TextStyle(
              color: AppColor.titleFormFiledColor(context),
              fontFamily: 'Tajawal',
            ),
            decoration: InputDecoration(
              labelText: 'حساب المصروف',
              labelStyle: TextStyle(
                fontSize: 11.sp,
                color: AppColor.darkTextColor(context),
                fontFamily: 'Tajawal',
              ),
              prefixIcon: Icon(
                Icons.folder_rounded,
                color: const Color(0xFFF59E0B),
                size: 18.r,
              ),
              filled: true,
              fillColor: AppColor.textFormFillColor(context),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 12.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColor.darkTextColor(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: Color(0xFFF59E0B),
                  width: 1.2,
                ),
              ),
            ),
            items:
                [
                      '5010 - مشتريات ومصروفات تشغيلية',
                      '5020 - مصروفات عمومية وإدارية',
                      '1030 - مخزون البضائع والمستودعات',
                      '1020 - أصول ثابتة ومعدات تقنية',
                      '5030 - مصروفات التسويق والمبيعات',
                    ]
                    .map(
                      (acc) => DropdownMenuItem(
                        value: acc,
                        child: Text(acc, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _accountCode = val);
            },
          ),
        ],
      ),
    );
  }

  // ── Confirm button ─────────────────────────────────────────────────────────
  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton.icon(
        onPressed: _confirmPost,
        icon: const Icon(Icons.rocket_launch_rounded),
        label: Text(
          'تأكيد وترحيل الفاتورة إلى الحسابات',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.emeraldTeal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 6,
          shadowColor: AppColor.emeraldTeal.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  // ── Empty hint ─────────────────────────────────────────────────────────────
  Widget _buildEmptyHint() {
    final tips = [
      'تأكد من إضاءة جيدة عند التقاط الفاتورة',
      'أمسك الكاميرا ثابتة مباشرة فوق الفاتورة',
      'يمكن رفع صور JPG أو PNG من المعرض',
      'يدعم الفواتير العربية والإنجليزية ومختلطة',
    ];
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColor.cardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColor.darkTextColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tips_and_updates_rounded,
                color: const Color(0xFFF59E0B),
                size: 18.r,
              ),
              Gap(8.w),
              Text(
                'نصائح للحصول على أفضل نتيجة OCR',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColor.titleFormFiledColor(context),
                  fontFamily: 'Tajawal',
                ),
              ),
            ],
          ),
          Gap(14.h),
          ...tips.map(
            (tip) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColor.emeraldTeal,
                    size: 14.r,
                  ),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColor.darkTextColor(context),
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
