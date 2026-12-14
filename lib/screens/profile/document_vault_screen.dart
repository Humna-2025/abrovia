import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_data.dart';

class DocumentVaultScreen extends StatelessWidget {
  const DocumentVaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OCR Document Vault')),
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
                      'Upload clear scans of your transcript, IELTS TRF, and passport for automated OCR eligibility verification.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.darkNavy),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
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
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Document scanner preview ready!'),
                    backgroundColor: AppColors.primaryBlue,
                  ),
                );
              },
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('Scan / Upload Document'),
            ),
          ],
        ),
      ),
    );
  }
}

