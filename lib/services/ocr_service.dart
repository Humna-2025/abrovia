import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OcrScanResult {
  final String rawText;
  final String? detectedCgpa;
  final String? detectedIelts;
  final String documentType;

  OcrScanResult({
    required this.rawText,
    this.detectedCgpa,
    this.detectedIelts,
    required this.documentType,
  });
}

class OcrService {
  static final ImagePicker _picker = ImagePicker();

  static Future<OcrScanResult?> pickAndScan({required bool fromCamera}) async {
    final XFile? file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 90,
    );
    if (file == null) return null;

    final inputImage = InputImage.fromFile(File(file.path));
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final RecognizedText recognized =
          await textRecognizer.processImage(inputImage);
      final text = recognized.text;
      final lower = text.toLowerCase();

      String docType = 'Academic Document';
      if (lower.contains('ielts') || lower.contains('band')) {
        docType = 'IELTS Test Report Form';
      } else if (lower.contains('transcript') ||
          lower.contains('cgpa') ||
          lower.contains('semester')) {
        docType = 'University Transcript / Degree';
      } else if (lower.contains('passport')) {
        docType = 'Pakistani Passport';
      }

      // Match CGPA across same line or next line (e.g. "CGPA:\n2.20" or "CGPA: 2.20 / 4.00")
      String? extractedCgpa;
      final labeledCgpa = RegExp(
        r'(?:cgpa|gpa)[\s:\-/\r\n]*([0-4]\.\d{1,2})',
        caseSensitive: false,
      ).firstMatch(text);
      if (labeledCgpa != null) {
        extractedCgpa = labeledCgpa.group(1);
      } else if (docType == 'University Transcript / Degree') {
        final standaloneDecimal =
            RegExp(r'\b([0-3]\.\d{2}|4\.00)\b').firstMatch(text);
        extractedCgpa = standaloneDecimal?.group(1);
      }

      final ieltsMatch = RegExp(
        r'(?:overall|band|ielts)[\s:\-/\r\n]*([4-9](?:\.0|\.5)?)',
        caseSensitive: false,
      ).firstMatch(text);

      return OcrScanResult(
        rawText: text,
        detectedCgpa: extractedCgpa,
        detectedIelts: ieltsMatch?.group(1),
        documentType: docType,
      );
    } finally {
      await textRecognizer.close();
    }
  }
}
