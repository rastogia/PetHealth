import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:pet_health/core/config/app_config.dart';
import 'package:pet_health/shared/models/scan_result.dart';

class GeminiScanService {
  static const _model = 'gemini-2.0-flash';

  Future<ScanResult> parseDocument({
    required File file,
    required ScanDocumentType hint,
  }) async {
    if (!AppConfig.isGeminiConfigured) {
      throw StateError(
        'Gemini API key not configured. Add GEMINI_API_KEY to .env',
      );
    }

    final bytes = await file.readAsBytes();
    final mimeType = _mimeType(file.path);
    final base64Data = base64Encode(bytes);
    final prompt = _buildPrompt(hint);

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=${AppConfig.geminiApiKey}',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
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
          'responseMimeType': 'application/json',
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.body}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final text = body['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
    if (text == null) return ScanResult.empty();

    final parsed = jsonDecode(text) as Map<String, dynamic>;
    return _mapResult(parsed);
  }

  String _buildPrompt(ScanDocumentType hint) {
    return '''
Extract pet health record data from this document. Return ONLY valid JSON with these fields (use null for missing):
{
  "document_type": "vaccination|medication|vet_visit|unknown",
  "vaccine_name": string|null,
  "date_given": "YYYY-MM-DD"|null,
  "next_due_date": "YYYY-MM-DD"|null,
  "clinic_name": string|null,
  "med_name": string|null,
  "dosage": string|null,
  "frequency": string|null,
  "visit_reason": string|null,
  "notes": string|null,
  "confidence": number 0-1
}
Hint: user expects this to be a ${hint.name} document.
''';
  }

  ScanResult _mapResult(Map<String, dynamic> json) {
    DateTime? parseDate(String? s) {
      if (s == null || s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    ScanDocumentType docType;
    switch (json['document_type'] as String?) {
      case 'vaccination':
        docType = ScanDocumentType.vaccination;
      case 'medication':
        docType = ScanDocumentType.medication;
      case 'vet_visit':
        docType = ScanDocumentType.vetVisit;
      default:
        docType = ScanDocumentType.unknown;
    }

    return ScanResult(
      documentType: docType,
      vaccineName: json['vaccine_name'] as String?,
      dateGiven: parseDate(json['date_given'] as String?),
      nextDueDate: parseDate(json['next_due_date'] as String?),
      clinicName: json['clinic_name'] as String?,
      medName: json['med_name'] as String?,
      dosage: json['dosage'] as String?,
      frequency: json['frequency'] as String?,
      visitReason: json['visit_reason'] as String?,
      notes: json['notes'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }

  String _mimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.pdf')) return 'application/pdf';
    return 'image/jpeg';
  }
}
