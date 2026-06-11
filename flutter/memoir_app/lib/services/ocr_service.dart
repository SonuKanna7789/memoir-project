import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../utils/formatters.dart';

class OcrResult {
  final String rawText;
  final double? amount;
  final String? description;
  final DateTime? date;

  const OcrResult({
    required this.rawText,
    this.amount,
    this.description,
    this.date,
  });

  bool get hasFields => amount != null || description != null || date != null;
}

class OcrService {
  OcrService._();
  static final OcrService instance = OcrService._();

  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Extracts all text from an image file on-device. No network call.
  Future<String> extractText(File image) async {
    final inputImage = InputImage.fromFile(image);
    final recognized = await _recognizer.processImage(inputImage);
    return recognized.text;
  }

  /// Extracts text then parses amount, description, date for a receipt.
  Future<OcrResult> analyzeReceipt(File image) async {
    final raw = await extractText(image);
    return OcrResult(
      rawText: raw,
      amount: IndianFormatter.parseAmount(raw),
      description: _parseDescription(raw),
      date: _parseDate(raw),
    );
  }

  /// Extracts text then parses chitti slip fields (member name, amount, date).
  Future<OcrResult> analyzeChittiSlip(File image) async {
    final raw = await extractText(image);
    return OcrResult(
      rawText: raw,
      amount: IndianFormatter.parseAmount(raw),
      description: _parseMemberName(raw),
      date: _parseDate(raw),
    );
  }

  void dispose() => _recognizer.close();

  String? _parseDescription(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    // First non-numeric, non-date line is usually the merchant name
    for (final line in lines) {
      if (!RegExp(r'^[\d₹Rs,.\-/]+$').hasMatch(line) && line.length > 2) {
        return line.length > 60 ? line.substring(0, 60) : line;
      }
    }
    return null;
  }

  String? _parseMemberName(String text) {
    // Chitti slips typically start with member name
    final namePattern = RegExp(r'(?:name|member|sri\.?|smt\.?|mrs\.?|mr\.?)[:\s]+([A-Za-z\s]+)', caseSensitive: false);
    final match = namePattern.firstMatch(text);
    if (match != null) return match.group(1)?.trim();
    return _parseDescription(text);
  }

  DateTime? _parseDate(String text) {
    // Scan every token that looks like a date
    final datePattern = RegExp(r'\b(\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4})\b|'
        r'\b(\d{1,2}\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{4})\b',
        caseSensitive: false);
    for (final match in datePattern.allMatches(text)) {
      final raw = (match.group(1) ?? match.group(2))!;
      final parsed = IndianFormatter.parseDate(raw.replaceAll('-', '/'));
      if (parsed != null) return parsed;
    }
    return null;
  }
}
