import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

/// Structured result returned by Gemini Vision for any invoice (PDF or image).
class GeminiInvoiceOcrResult {
  final Map<String, dynamic> fields;
  final List<Map<String, dynamic>> items;
  final String rawJson;

  const GeminiInvoiceOcrResult({
    required this.fields,
    required this.items,
    required this.rawJson,
  });
}

/// Cloud AI OCR service using Gemini Vision to read complex, multi-page
/// PDFs and invoice images with dynamic key extraction (no hardcoded keys).
class GeminiInvoiceOcrService {
  GeminiInvoiceOcrService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// Reads [file] (PDF or image) using Gemini [apiKey] and returns all
  /// dynamically detected invoice fields and line items as JSON.
  Future<GeminiInvoiceOcrResult> extractInvoice({
    required File file,
    required String apiKey,
    String model = 'gemini-3.8-flash',
  }) async {
    final bytes = await file.readAsBytes();
    final base64Data = base64Encode(bytes);
    final mimeType = _detectMimeType(file.path);

    const prompt = '''
You are an expert ERP invoice reader.
Read the attached invoice (PDF or image) and extract ALL visible header/summary fields and line items dynamically using the exact labels/keys present in the document.
Do NOT invent or force fixed keys if they are not in the invoice.
Return ONLY valid JSON with this exact structure:
{
  "fields": { "<key from invoice>": "<value>" },
  "items": [ { "<column name>": "<value>" } ]
}
''';

    final url =
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey';

    final response = await _dio.post<Map<String, dynamic>>(
      url,
      data: {
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {
                'inline_data': {
                  'mime_type': mimeType,
                  'data': base64Data,
                },
              },
            ],
          },
        ],
        'generationConfig': {
          'response_mime_type': 'application/json',
          'temperature': 0.1,
        },
      },
    );

    final candidates = response.data?['candidates'];
    String text = '{}';
    if (candidates is List && candidates.isNotEmpty) {
      final content = candidates.first['content'];
      final parts = content is Map ? content['parts'] : null;
      if (parts is List && parts.isNotEmpty) {
        final rawPartText = parts.first['text'];
        if (rawPartText is String && rawPartText.trim().isNotEmpty) {
          text = rawPartText;
        }
      }
    }

    final decoded = jsonDecode(text) as Map<String, dynamic>;
    final rawFields = (decoded['fields'] as Map<String, dynamic>?) ?? {};
    final rawItems = (decoded['items'] as List<dynamic>?) ?? [];

    return GeminiInvoiceOcrResult(
      fields: rawFields,
      items: rawItems.whereType<Map<String, dynamic>>().toList(),
      rawJson: text,
    );
  }

  String _detectMimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
