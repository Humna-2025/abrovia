import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/data/official_sources_data.dart';
import 'package:abrovia/screens/explore/in_app_browser_screen.dart';

class OfficialScholarshipsScreen extends StatelessWidget {
  const OfficialScholarshipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Official Scholarship Websites')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: OfficialSourcesData.portals.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final portal = OfficialSourcesData.portals[index];
            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(portal.flag, style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(portal.name,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800)),
                            Text(portal.country,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primaryBlue,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _row('Coverage', portal.coverage),
                  _row('Degrees', portal.degreeLevels),
                  _row('Eligibility', portal.keyRequirement),
                  _row('Deadline', portal.deadlineSummary),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InAppBrowserScreen(
                            title: portal.name,
                            url: portal.url,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.open_in_browser_rounded, size: 18),
                    label: const Text('Open Official Portal Inside App'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
              fontSize: 12.5, color: AppColors.textPrimary, height: 1.35),
          children: [
            TextSpan(
                text: '$label: ',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

