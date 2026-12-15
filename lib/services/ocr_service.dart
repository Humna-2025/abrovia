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
      imageQuality: 85,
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
      } else if (lower.contains('transcript') || lower.contains('cgpa') || lower.contains('semester')) {
        docType = 'University Transcript / Degree';
      } else if (lower.contains('passport') || lower.contains('pakistan')) {
        docType = 'Pakistani Passport';
      }

      final cgpaMatch = RegExp(
        r'(?:cgpa|gpa)[^\d]{0,12}([0-4]\.\d{1,2})',
        caseSensitive: false,
      ).firstMatch(text);

      final ieltsMatch = RegExp(
        r'(?:overall|band)[^\d]{0,15}([4-9](?:\.0|\.5)?)',
        caseSensitive: false,
      ).firstMatch(text);

      return OcrScanResult(
        rawText: text,
        detectedCgpa: cgpaMatch?.group(1),
        detectedIelts: ieltsMatch?.group(1),
        documentType: docType,
      );
    } finally {
      await textRecognizer.close();
    }
  }
}
