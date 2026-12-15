import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/data/mock_data.dart';
import 'package:abrovia/services/ocr_service.dart';

class DocumentVaultScreen extends StatefulWidget {
  const DocumentVaultScreen({super.key});

  @override
  State<DocumentVaultScreen> createState() => _DocumentVaultScreenState();
}

class _DocumentVaultScreenState extends State<DocumentVaultScreen> {
  bool _scanning = false;
  OcrScanResult? _lastScan;

  Future<void> _scanDocument(bool fromCamera) async {
    setState(() => _scanning = true);
    try {
      final result = await OcrService.pickAndScan(fromCamera: fromCamera);
      if (result == null || !mounted) return;
      setState(() => _lastScan = result);

      final user = FirebaseAuth.instance.currentUser;
      if (user != null &&
          (result.detectedCgpa != null || result.detectedIelts != null)) {
        final updates = <String, dynamic>{
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (result.detectedCgpa != null) {
          updates['cgpa'] = result.detectedCgpa;
        }
        if (result.detectedIelts != null) {
          updates['englishTest'] = 'IELTS ${result.detectedIelts}';
        }
        await FirebaseFirestore.instance
            .collection('students')
            .doc(user.uid)
            .set(updates, SetOptions(merge: true));
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ML Kit OCR completed: ${result.documentType}'),
          backgroundColor: AppColors.accentGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scan error: $e'),
          backgroundColor: AppColors.accentRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _showSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Scan Document with ML Kit OCR',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.softBlueBg,
                  child: Icon(Icons.camera_alt_rounded,
                      color: AppColors.primaryBlue),
                ),
                title: const Text('Capture with Camera',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Take a photo of transcript or IELTS TRF'),
                onTap: () {
                  Navigator.pop(context);
                  _scanDocument(true);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.softBlueBg,
                  child: Icon(Icons.photo_library_rounded,
                      color: AppColors.primaryBlue),
                ),
                title: const Text('Choose from Gallery',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Select an existing document image'),
                onTap: () {
                  Navigator.pop(context);
                  _scanDocument(false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ML Kit OCR Document Vault')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softBlueBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.document_scanner_rounded,
                      color: AppColors.primaryBlue),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pretrained On-Device ML Kit OCR extracts CGPA & IELTS scores offline and updates your Firebase profile automatically.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.darkNavy),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_lastScan != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softGreenBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.accentGreen),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detected: ${_lastScan!.documentType}',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF065F46)),
                    ),
                    const SizedBox(height: 6),
                    if (_lastScan!.detectedCgpa != null)
                      Text('• Extracted CGPA: ${_lastScan!.detectedCgpa} (Synced)',
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700)),
                    if (_lastScan!.detectedIelts != null)
                      Text('• Extracted IELTS: ${_lastScan!.detectedIelts} (Synced)',
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      _lastScan!.rawText.isEmpty
                          ? 'No readable text found in image.'
                          : _lastScan!.rawText.length > 180
                              ? '${_lastScan!.rawText.substring(0, 180)}...'
                              : _lastScan!.rawText,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
            ...MockData.documents.map((doc) {
              final isVerified = doc.status == 'Verified';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Icon(
                      isVerified
                          ? Icons.verified_rounded
                          : Icons.description_outlined,
                      color: isVerified
                          ? AppColors.accentGreen
                          : AppColors.primaryBlue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc.title,
                              style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(doc.subtitle,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _scanning ? null : _showSourceSheet,
              icon: const Icon(Icons.document_scanner_rounded, size: 18),
              label: Text(_scanning
                  ? 'Scanning with ML Kit...'
                  : 'Scan Transcript / IELTS with AI OCR'),
            ),
          ],
        ),
      ),
    );
  }
}
