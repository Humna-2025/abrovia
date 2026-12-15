import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/data/official_sources_data.dart';
import 'package:abrovia/screens/explore/in_app_browser_screen.dart';

class VisaHecGuideScreen extends StatelessWidget {
  const VisaHecGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visa & HEC Attestation Hub')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: OfficialSourcesData.visaAndHecGuides.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final guide = OfficialSourcesData.visaAndHecGuides[index];
            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.softBlueBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(guide['category']!,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue)),
                  ),
                  const SizedBox(height: 8),
                  Text(guide['title']!,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(guide['summary']!,
                      style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.4)),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InAppBrowserScreen(
                            title: guide['title']!,
                            url: guide['url']!,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 42),
                      side: const BorderSide(color: AppColors.primaryBlue),
                    ),
                    icon: const Icon(Icons.public_rounded,
                        size: 18, color: AppColors.primaryBlue),
                    label: const Text('Verify on Official Website',
                        style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

