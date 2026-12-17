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
  String _country = 'Germany';
  final Set<String> _done = {'hec'};

  static const _roadmaps = {
    'Germany': [
      {'id': 'hec', 't': '1. HEC Degree & Transcript Attestation', 'd': 'Attest Matric, Inter & 16-yr BS degree via HEC e-Portal.', 'u': 'https://hec.gov.pk', 'b': 'Open HEC e-Services'},
      {'id': 'mofa', 't': '2. MOFA Hague Apostille Legalization', 'd': 'Apostille stamp on HEC docs & Police Character Certificate.', 'u': 'https://mofa.gov.pk', 'b': 'Open MOFA Apostille'},
      {'id': 'blk', 't': '3. German Blocked Account (EUR 11,904/yr)', 'd': 'Deposit ~PKR 36.2 Lac in Expatrio/Fintiba & download confirmation.', 'u': 'https://diplo.de', 'b': 'German Embassy Guide'},
      {'id': 'emb', 't': '4. Book German Embassy Appointment', 'd': 'Submit admission letter, blocked account, insurance & visa forms.', 'u': 'https://diplo.de', 'b': 'Open Embassy Portal'},
    ],
    'UK': [
      {'id': 'cas', 't': '1. Receive CAS Letter & Pay Deposit', 'd': 'Accept unconditional offer and obtain CAS from UK university.', 'u': 'https://www.gov.uk', 'b': 'GOV.UK Student Visa'},
      {'id': 'bnk', 't': '2. 28-Day Bank Statement Maintenance', 'd': 'Maintain tuition + living costs (GBP 1,334/mo London) for 28 days.', 'u': 'https://www.gov.uk', 'b': 'Check Financial Rules'},
      {'id': 'tb', 't': '3. IOM Pakistan TB Test & IHS Fee', 'd': 'Complete approved TB screening in Pakistan & pay IHS surcharge.', 'u': 'https://www.gov.uk', 'b': 'GOV.UK TB Test Guide'},
    ],
    'China': [
      {'id': 'cn1', 't': '1. HEC & MOFA Attestation + Medical Form', 'd': 'Attest degree/transcripts and complete Foreigner Physical Form.', 'u': 'https://hec.gov.pk', 'b': 'Open HEC Portal'},
      {'id': 'cn2', 't': '2. JW201/JW202 Form & X1 Student Visa', 'd': 'Apply for X1 visa at Gerrys Visa Center Pakistan with JW202.', 'u': 'https://campuschina.org', 'b': 'Open Campus China'},
    ],
    'Turkiye': [
      {'id': 'tr1', 't': '1. HEC Attestation & Acceptance Letter', 'd': 'Download Turkiye Burslari award letter + HEC attested docs.', 'u': 'https://turkiyeburslari.gov.tr', 'b': 'Open Turkiye Burslari'},
      {'id': 'tr2', 't': '2. Anatolia Visa Center Pakistan', 'd': 'Submit passport, biometric photos, insurance & award letter.', 'u': 'https://turkiyeburslari.gov.tr', 'b': 'Open Official Portal'},
    ],
  };

  static const _scholarships = [
    {'f': 'DE', 't': 'DAAD Germany Scholarship Database', 'o': 'German Academic Exchange Service', 's': 'Fully funded Masters/PhD grants (EUR 934-1,300/mo + insurance + flights). Requires HEC degree & IELTS 6.5.', 'u': 'https://daad.de'},
    {'f': 'PK', 't': 'HEC Pakistan Foreign Scholarships', 'o': 'Higher Education Commission Pakistan', 's': 'Official nominating body for Stipendium Hungaricum, Commonwealth & CSC China scholarships.', 'u': 'https://hec.gov.pk'},
    {'f': 'EU', 't': 'Erasmus Mundus Joint Masters (EMJM)', 'o': 'European Commission (EACEA)', 's': 'Study across 2-3 European universities with EUR 1,400/month stipend & full tuition waiver.', 'u': 'https://europa.eu'},
    {'f': 'CN', 't': 'CSC China Government Scholarship', 'o': 'China Scholarship Council', 's': 'Covers 100% tuition, dorm, medical insurance & CNY 3,000-3,500/month stipend.', 'u': 'https://campuschina.org'},
    {'f': 'TR', 't': 'Turkiye Burslari (Turkish Gov)', 'o': 'Presidency for Turks Abroad (YTB)', 's': 'Includes 1-yr Turkish course, dorm, flights, health insurance & monthly stipend.', 'u': 'https://turkiyeburslari.gov.tr'},
    {'f': 'UK', 't': 'Chevening & GREAT UK Scholarships', 'o': 'British Council & UK FCDO', 's': 'Full UK 1-year Masters tuition, living allowance (GBP 1,347+/mo) & return airfare.', 'u': 'https://chevening.org'},
  ];

  @override
  Widget build(BuildContext context) {
    if (widget.initialFilter == 2) {
      final steps = _roadmaps[_country] ?? [];
      final count = steps.where((s) => _done.contains(s['id'])).length;
      final pct = steps.isEmpty ? 0.0 : count / steps.length;
      return Scaffold(
        appBar: AppBar(title: const Text('Interactive Visa & HEC Roadmap')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _roadmaps.keys.map((c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _country == c,
                      selectedColor: AppColors.primaryBlue,
                      labelStyle: TextStyle(color: _country == c ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
                      onSelected: (_) => setState(() => _country = c),
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.softBlueBg, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('$_country Visa Readiness', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
                      Text('${(pct * 100).round()}% ($count/${steps.length})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryBlue)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: Colors.white, color: AppColors.accentGreen)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...steps.map((s) {
                final ok = _done.contains(s['id']);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: ok ? AppColors.accentGreen : AppColors.borderLight)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Checkbox(value: ok, activeColor: AppColors.accentGreen, onChanged: (v) => setState(() => v == true ? _done.add(s['id']!) : _done.remove(s['id']))),
                      Expanded(child: Text(s['t']!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700))),
                    ]),
                    Padding(padding: const EdgeInsets.only(left: 12, bottom: 10), child: Text(s['d']!, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4))),
                    SizedBox(width: double.infinity, child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InAppBrowserScreen(title: s['b']!, url: s['u']!))),
                      icon: const Icon(Icons.open_in_browser_rounded, size: 17, color: AppColors.primaryBlue),
                      label: Text(s['b']!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                    )),
                  ]),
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
          itemCount: _scholarships.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final item = _scholarships[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(radius: 16, backgroundColor: AppColors.softBlueBg, child: Text(item['f']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryBlue))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item['t']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(item['o']!, style: const TextStyle(fontSize: 11.5, color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                  ])),
                ]),
                const SizedBox(height: 8),
                Text(item['s']!, style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                SizedBox(width: double.infinity, child: OutlinedButton.icon(
onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InAppBrowserScreen(title: item['t']!, url: item['u']!))),
icon: const Icon(Icons.open_in_browser_rounded, size: 18, color: AppColors.primaryBlue),
label: const Text('Open Official Website In-App', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
)),
]),
);
},
),
),
);
}
}
