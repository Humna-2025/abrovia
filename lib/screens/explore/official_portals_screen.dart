import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/widgets/in_app_browser_screen.dart';

class OfficialPortalsScreen extends StatelessWidget {
  final int initialFilter;
  const OfficialPortalsScreen({super.key, this.initialFilter = 0});

  static const List<Map<String, String>> _officialSources = [
    {
      'category': 'Scholarship',
      'flag': '🇩🇪',
      'title': 'DAAD Germany Scholarship Database',
      'org': 'German Academic Exchange Service',
      'summary':
          'Fully funded Master’s & PhD grants (€934–€1,300/mo, health insurance & travel allowance). Requires 16-year HEC-attested degree & IELTS 6.5.',
      'url': 'https://daad.de',
    },
    {
      'category': 'Scholarship',
      'flag': '🇵🇰',
      'title': 'HEC Pakistan Foreign Scholarships',
      'org': 'Higher Education Commission Pakistan',
      'summary':
          'Official nominating body for Stipendium Hungaricum, Commonwealth, and Chinese Government Scholarships. Apply via HEC e-Portal.',
      'url': 'https://hec.gov.pk',
    },
    {
      'category': 'Scholarship',
      'flag': '🇪🇺',
      'title': 'Erasmus Mundus Joint Masters (EMJM)',
      'org': 'European Commission (EACEA)',
      'summary':
          'Study across 2–3 European universities with €1,400/month stipend, full tuition waiver, and visa support. No separate bond required.',
      'url': 'https://europa.eu',
    },
    {
      'category': 'Scholarship',
      'flag': '🇨🇳',
      'title': 'CSC China Government Scholarship',
      'org': 'China Scholarship Council (Campus China)',
      'summary':
          'Covers 100% tuition, university dormitory, medical insurance, and ¥3,000–¥3,500/month stipend. English-taught programs accept MOI.',
      'url': 'https://campuschina.org',
    },
    {
      'category': 'Scholarship',
      'flag': '🇹🇷',
      'title': 'Türkiye Bursları (Turkish Gov)',
      'org': 'Presidency for Turks Abroad (YTB)',
      'summary':
          'Includes 1-year Turkish language course, accommodation, flights, health insurance, and monthly stipend for BS, MS & PhD.',
      'url': 'https://turkiyeburslari.gov.tr',
    },
    {
      'category': 'Scholarship',
      'flag': '🇬🇧',
      'title': 'Chevening & GREAT UK Scholarships',
      'org': 'British Council & UK FCDO',
      'summary':
          'Official UK Government 1-year Master’s scholarships covering full tuition, living allowance (£1,347+/mo), and return airfare.',
      'url': 'https://chevening.org',
    },
    {
      'category': 'Visa & HEC',
      'flag': '🇵🇰',
      'title': 'HEC Degree Attestation & Equivalence',
      'org': 'HEC Pakistan Online Portal',
      'summary':
          'Mandatory step for Germany, Europe, and Middle East visas. Upload CNIC, Matric/Inter/BS degrees & transcripts for online verification.',
      'url': 'https://hec.gov.pk',
    },
    {
      'category': 'Visa & HEC',
      'flag': '🇵🇰',
      'title': 'MOFA Apostille & Document Legalization',
      'org': 'Ministry of Foreign Affairs Pakistan',
      'summary':
          'Hague Apostille verification for HEC-attested degrees, FRC, and Police Character Certificate required by European embassies.',
      'url': 'https://mofa.gov.pk',
    },
    {
      'category': 'Visa & HEC',
      'flag': '🇩🇪',
      'title': 'Germany Student Visa & Blocked Account',
      'org': 'German Missions in Pakistan',
      'summary':
          'Requires University Admission Letter, Blocked Account (€11,904/yr), APS/HEC attested degrees, and German Embassy Islamabad/Karachi appointment.',
      'url': 'https://diplo.de',
    },
    {
      'category': 'Visa & HEC',
      'flag': '🇬🇧',
      'title': 'UK Student Visa (CAS & IHS Guide)',
      'org': 'GOV.UK Visas and Immigration',
      'summary':
          'Requires CAS letter from UK university, 28-day bank statement, TB test from IOM Pakistan, and Immigration Health Surcharge.',
      'url': 'https://www.gov.uk',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final items = initialFilter == 1
        ? _officialSources.where((e) => e['category'] == 'Scholarship').toList()
        : initialFilter == 2
            ? _officialSources.where((e) => e['category'] == 'Visa & HEC').toList()
            : _officialSources;

    final screenTitle = initialFilter == 1
        ? 'Official Scholarship Websites'
        : initialFilter == 2
            ? 'Visa & HEC Official Guides'
            : 'Official Portals & Guides';

    return Scaffold(
      appBar: AppBar(title: Text(screenTitle)),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final item = items[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(item['flag']!, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title']!,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              item['org']!,
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['summary']!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InAppBrowserScreen(
                              title: item['title']!,
                              url: item['url']!,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primaryBlue),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.open_in_browser_rounded,
                          size: 18, color: AppColors.primaryBlue),
                      label: const Text(
                        'Open Official Website In-App',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue),
                      ),
                    ),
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
