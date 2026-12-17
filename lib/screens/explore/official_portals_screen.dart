dart
import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/widgets/in_app_browser_screen.dart';

class OfficialPortalsScreen extends StatefulWidget {
  final int initialFilter;
  const OfficialPortalsScreen({super.key, this.initialFilter = 0});

  @override
  State<OfficialPortalsScreen> createState() => _OfficialPortalsScreenState();
}

class _OfficialPortalsScreenState extends State<OfficialPortalsScreen> {
  String _selectedCountry = 'Germany';
  final Set<String> _completedSteps = {'step_hec'};

  static const Map<String, List<Map<String, String>>> _visaRoadmaps = {
    'Germany': [
      {
        'id': 'step_hec',
        'title': '1. HEC Degree & Transcript Attestation',
        'desc': 'Attest Matric, Inter & 16-year BS degree/transcript via HEC e-Portal.',
        'url': 'https://hec.gov.pk',
        'btn': 'Open HEC e-Services',
      },
      {
        'id': 'step_mofa',
        'title': '2. MOFA Hague Apostille Legalization',
        'desc': 'Get Apostille stamp on HEC-attested documents & Police Character Certificate.',
        'url': 'https://mofa.gov.pk',
        'btn': 'Open MOFA Apostille',
      },
      {
        'id': 'step_blocked',
        'title': '3. Open German Blocked Account (€11,904/yr)',
        'desc': 'Deposit ~PKR 36.2 Lac in Expatrio / Fintiba and download Blocking Confirmation.',
        'url': 'https://diplo.de',
        'btn': 'German Embassy Visa Guide',
      },
      {
        'id': 'step_embassy',
        'title': '4. Book German Embassy / Consulate Appointment',
        'desc': 'Submit admission letter, blocked account, travel insurance & biometric forms.',
        'url': 'https://diplo.de',
        'btn': 'Open Embassy Portal',
      },
    ],
    'UK': [
      {
        'id': 'uk_cas',
        'title': '1. Receive CAS Letter & Pay Tuition Deposit',
        'desc': 'Accept unconditional offer and obtain Confirmation of Acceptance for Studies (CAS).',
        'url': 'https://www.gov.uk',
        'btn': 'GOV.UK Student Visa',
      },
      {
        'id': 'uk_bank',
        'title': '2. 28-Day Bank Statement Maintenance',
        'desc': 'Maintain tuition balance + living costs (£1,334/mo London or £1,023/mo outside) for 28 days.',
        'url': 'https://www.gov.uk',
        'btn': 'Check UK Financial Rules',
      },
      {
        'id': 'uk_tb',
        'title': '3. IOM Pakistan TB Test & IHS Health Surcharge',
        'desc': 'Complete approved TB screening in Islamabad/Lahore/Karachi & pay IHS fee online.',
        'url': 'https://www.gov.uk',
        'btn': 'GOV.UK TB Test Guide',
      },
    ],
    'China': [
      {
        'id': 'cn_hec',
        'title': '1. HEC & MOFA Attestation + Medical Form',
        'desc': 'Attest degree/transcripts and complete Foreigner Physical Examination Form.',
        'url': 'https://hec.gov.pk',
        'btn': 'Open HEC Portal',
      },
      {
        'id': 'cn_jw',
        'title': '2. JW201 / JW202 Form & X1 Student Visa',
        'desc': 'Apply for X1 visa at Gerry’s Visa Center Pakistan with Admission Notice & JW202.',
        'url': 'https://campuschina.org',
        'btn': 'Open Campus China',
      },
    ],
    'Türkiye': [
      {
        'id': 'tr_hec',
        'title': '1. HEC Attestation & Acceptance Letter',
        'desc': 'Download Türkiye Bursları award letter or university acceptance + HEC attested docs.',
        'url': 'https://turkiyeburslari.gov.tr',
        'btn': 'Open Türkiye Bursları',
      },
      {
        'id': 'tr_anatolia',
        'title': '2. Anatolia Visa Application Center Pakistan',
        'desc': 'Submit passport, biometric photos, travel insurance & scholarship/admission proof.',
        'url': 'https://turkiyeburslari.gov.tr',
        'btn': 'Open Official Portal',
      },
    ],
  };

  static const List<Map<String, String>> _officialScholarships = [
    {
      'flag': '🇩🇪',
      'title': 'DAAD Germany Scholarship Database',
      'org': 'German Academic Exchange Service',
      'summary':
      'Fully funded Master’s & PhD grants (€934–€1,300/mo, health insurance & travel allowance). Requires 16-year HEC-attested degree & IELTS 6.5.',
      'url': 'https://daad.de',
    },
    {
      'flag': '🇵🇰',
      'title': 'HEC Pakistan Foreign Scholarships',
      'org': 'Higher Education Commission Pakistan',
      'summary':
      'Official nominating body for Stipendium Hungaricum, Commonwealth, and Chinese Government Scholarships.',
      'url': 'https://hec.gov.pk',
    },
    {
      'flag': '🇪🇺',
      'title': 'Erasmus Mundus Joint Masters (EMJM)',
      'org': 'European Commission (EACEA)',
      'summary':
      'Study across 2–3 European universities with €1,400/month stipend, full tuition waiver, and visa support.',
      'url': 'https://europa.eu',
    },
    {
      'flag': '🇨🇳',
      'title': 'CSC China Government Scholarship',
      'org': 'China Scholarship Council (Campus China)',
      'summary':
      'Covers 100% tuition, university dormitory, medical insurance, and ¥3,000–¥3,500/month stipend.',
      'url': 'https://campuschina.org',
    },
    {
      'flag': '🇹🇷',
      'title': 'Türkiye Bursları (Turkish Gov)',
      'org': 'Presidency for Turks Abroad (YTB)',
      'summary':
      'Includes 1-year Turkish language course, accommodation, flights, health insurance, and monthly stipend.',
      'url': 'https://turkiyeburslari.gov.tr',
    },
    {
      'flag': '🇬🇧',
      'title': 'Chevening & GREAT UK Scholarships',
      'org': 'British Council & UK FCDO',
      'summary':
      'Official UK Government 1-year Master’s scholarships covering full tuition, living allowance (£1,347+/mo), and flights.',
      'url': 'https://chevening.org',
    },
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.initialFilter == 2) {
      final steps = _visaRoadmaps[_selectedCountry] ?? [];
      final doneCount =
          steps.where((s) => _completedSteps.contains(s['id'])).length;
      final progress = steps.isEmpty ? 0.0 : doneCount / steps.length;

      return Scaffold(
        appBar: AppBar(title: const Text('Interactive Visa & HEC Roadmap')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _visaRoadmaps.keys.map((country) {
                    final active = _selectedCountry == country;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(country),
                        selected: active,
                        selectedColor: AppColors.primaryBlue,
                        labelStyle: TextStyle(
                          color: active ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                        onSelected: (val) =>
                            setState(() => _selectedCountry = country),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softBlueBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$_selectedCountry Visa Readiness',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkNavy),
                        ),
                        Text(
                          '${(progress * 100).round()}% ($doneCount/${steps.length})',
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryBlue),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        color: AppColors.accentGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...steps.map((step) {
                final checked = _completedSteps.contains(step['id']);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: checked
                            ? AppColors.accentGreen
                            : AppColors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Use code with caution.
                          Checkbox(
                            value: checked,
                            activeColor: AppColors.accentGreen,
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  _completedSteps.add(step['id']!);
                                } else {
                                  _completedSteps.remove(step['id']);
                                }
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              step['title']!,
                              style: const TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 10),
                        child: Text(
                          step['desc']!,
                          style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                              height: 1.4),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InAppBrowserScreen(
                                title: step['btn']!,
                                url: step['url']!,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.open_in_browser_rounded,
                              size: 17, color: AppColors.primaryBlue),
                          label: Text(step['btn']!,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue)),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Official Scholarship Websites')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _officialScholarships.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final item = _officialScholarships[i];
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
                            Text(item['title']!,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                            Text(item['org']!,
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.primaryBlue,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item['summary']!,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => InAppBrowserScreen(
                            title: item['title']!,
                            url: item['url']!,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_browser_rounded,
                          size: 18, color: AppColors.primaryBlue),
                      label: const Text('Open Official Website In-App',
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue)),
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