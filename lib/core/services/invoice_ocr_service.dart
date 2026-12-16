import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Result of scanning an invoice image with dynamic key-value extraction.
class InvoiceOcrResult {
  final String rawText;
  final List<String> lines;

  /// Dynamically extracted key-value pairs from the invoice.
  /// Keys are not hardcoded; they are derived from the invoice's own labels.
  final Map<String, String> fields;

  const InvoiceOcrResult({
    required this.rawText,
    required this.lines,
    required this.fields,
  });

  bool get isEmpty => rawText.trim().isEmpty;
}

/// On-device OCR service for reading invoices with dynamic key extraction.
class InvoiceOcrService {
  InvoiceOcrService({TextRecognitionScript script = TextRecognitionScript.latin})
      : _recognizer = TextRecognizer(script: script);

  final TextRecognizer _recognizer;

  /// Scans [imageFile] and dynamically extracts all key-value pairs found
  /// in the invoice without relying on fixed/hardcoded keys.
  Future<InvoiceOcrResult> scanInvoice(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _recognizer.processImage(inputImage);

    final lines = <String>[];
    final seenLines = <String>{};
    final fields = <String, String>{};

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isEmpty) continue;
        // Skip repeated watermark lines (e.g., "COPY COPY COPY", repeated logos)
        if (_isWatermarkNoise(text) || !seenLines.add(text)) continue;

        lines.add(text);

        final parsed = _tryParseKeyValue(text);
        if (parsed != null) {
          fields[parsed.key] = parsed.value;
        }
      }
    }

    return InvoiceOcrResult(
      rawText: recognizedText.text,
      lines: lines,
      fields: fields,
    );
  }

  bool _isWatermarkNoise(String line) {
    final words = line.split(RegExp(r'\s+'));
    if (words.length >= 3 && words.toSet().length == 1) {
      return true;
    }
    return false;
  }

  /// Attempts to split a line into a dynamic (key, value) pair using common
  /// invoice separators (`:`, `：`, `=`).
  MapEntry<String, String>? _tryParseKeyValue(String line) {
    final match = RegExp(r'^([^:=：]+?)\s*[:=：]\s*(.+)$').firstMatch(line);
    if (match == null) return null;

    final key = match.group(1)?.trim() ?? '';
    final value = match.group(2)?.trim() ?? '';
    if (key.isEmpty || value.isEmpty) return null;

    return MapEntry(key, value);
  }

  Future<void> dispose() => _recognizer.close();
}
