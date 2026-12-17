import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';

class BudgetCalculatorScreen extends StatefulWidget {
  const BudgetCalculatorScreen({super.key});

  @override
  State<BudgetCalculatorScreen> createState() => _BudgetCalculatorScreenState();
}

class _BudgetCalculatorScreenState extends State<BudgetCalculatorScreen> {
  String _selectedCountry = 'Germany';
  int _months = 12;
  final _tuitionCtrl = TextEditingController(text: '300');
  final _scholarshipCtrl = TextEditingController(text: '0');

  static const Map<String, Map<String, dynamic>> _countryPresets = {
    'Germany': {
      'flag': '🇩🇪',
      'currency': 'EUR',
      'pkrRate': 305.0,
      'monthlyLiving': 992.0,
      'defaultTuition': '300',
      'visaProofLabel': 'German Blocked Account (Sperrkonto)',
      'visaRule': 'EUR 992/month (EUR 11,904/year) mandatory in Expatrio/Fintiba.',
    },
    'UK': {
      'flag': '🇬🇧',
      'currency': 'GBP',
      'pkrRate': 360.0,
      'monthlyLiving': 1136.0,
      'defaultTuition': '16500',
      'visaProofLabel': 'UKVI 28-Day Bank Statement',
      'visaRule': 'GBP 1,483/mo (London) or GBP 1,136/mo (outside London) up to 9 months + unpaid tuition.',
    },
    'Australia': {
      'flag': '🇦🇺',
      'currency': 'AUD',
      'pkrRate': 185.0,
      'monthlyLiving': 2475.0,
      'defaultTuition': '34000',
      'visaProofLabel': 'Subclass 500 Financial Capacity',
      'visaRule': 'AUD 29,710/year living cost + 1st year tuition + OSHC health cover.',
    },
    'Canada': {
      'flag': '🇨🇦',
      'currency': 'CAD',
      'pkrRate': 205.0,
      'monthlyLiving': 1720.0,
      'defaultTuition': '28000',
      'visaProofLabel': 'Canadian Study Permit + GIC',
      'visaRule': 'CAD 20,635/year GIC living requirement + 1st year tuition fee.',
    },
    'China': {
      'flag': '🇨🇳',
      'currency': 'CNY',
      'pkrRate': 39.0,
      'monthlyLiving': 2500.0,
      'defaultTuition': '22000',
      'visaProofLabel': 'X1 Visa Bank Statement / CSC Award',
      'visaRule': 'Approx. CNY 2,500/month living + tuition (waived under CSC Scholarship).',
    },
    'Turkiye': {
      'flag': '🇹🇷',
      'currency': 'TRY',
      'pkrRate': 8.2,
      'monthlyLiving': 14000.0,
      'defaultTuition': '45000',
      'visaProofLabel': 'Sponsor Bank Statement / Turkiye Burslari',
      'visaRule': 'Monthly living & dorm expenses (100% covered under Turkiye Burslari).',
    },
  };

  void _selectCountry(String country) {
    setState(() {
      _selectedCountry = country;
      _tuitionCtrl.text = _countryPresets[country]!['defaultTuition'] as String;
      _scholarshipCtrl.text = '0';
    });
  }

  @override
  void dispose() {
    _tuitionCtrl.dispose();
    _scholarshipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preset = _countryPresets[_selectedCountry]!;
    final currency = preset['currency'] as String;
    final pkrRate = preset['pkrRate'] as double;
    final monthlyLiving = preset['monthlyLiving'] as double;

    final annualTuition = double.tryParse(_tuitionCtrl.text.trim()) ?? 0.0;
    final annualGrant = double.tryParse(_scholarshipCtrl.text.trim()) ?? 0.0;

    final livingForeign = monthlyLiving * _months;
    final tuitionForeign = annualTuition * (_months / 12.0);
    final grantForeign = annualGrant * (_months / 12.0);
    final netForeign = (livingForeign + tuitionForeign - grantForeign).clamp(0.0, double.infinity);

    final livingPkrLac = (livingForeign * pkrRate) / 100000.0;
    final netPkrLac = (netForeign * pkrRate) / 100000.0;

    return Scaffold(
      appBar: AppBar(title: const Text('PKR Study & Visa Budget Calculator')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Destination Country', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _countryPresets.keys.map((c) {
                    final active = _selectedCountry == c;
                    final flag = _countryPresets[c]!['flag'] as String;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$flag $c'),
                        selected: active,
                        selectedColor: AppColors.primaryBlue,
                        labelStyle: TextStyle(color: active ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 12.5),
                        onSelected: (v) => _selectCountry(c),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Study Duration', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(
                children: [6, 12, 24].map((m) {
                  final active = _months == m;
                  final label = m == 6 ? '1 Sem (6m)' : (m == 12 ? '1 Year (12m)' : '2 Years (24m)');
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: m == 24 ? 0 : 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _months = m),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? AppColors.primaryBlue : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: active ? AppColors.primaryBlue : AppColors.borderLight),
                          ),
                          alignment: Alignment.center,
                          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: active ? Colors.white : AppColors.textPrimary)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Annual Tuition ($currency)', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextField(controller: _tuitionCtrl, keyboardType: TextInputType.number, onChanged: (v) => setState(() {}), decoration: InputDecoration(hintText: '0 ($currency)')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Annual Scholarship ($currency)', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextField(controller: _scholarshipCtrl, keyboardType: TextInputType.number, onChanged: (v) => setState(() {}), decoration: InputDecoration(hintText: '0 ($currency)')),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.darkNavy, AppColors.primaryBlue], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(preset['visaProofLabel'] as String, style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('PKR ${netPkrLac.toStringAsFixed(2)} Lac', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                    Text('Total Net Requirement: $currency ${netForeign.toStringAsFixed(0)} (1 $currency = PKR ${pkrRate.toStringAsFixed(1)})', style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                    const Divider(color: Colors.white24, height: 20),
                    _summaryRow('Living / Blocked Account ($_months m):', '$currency ${livingForeign.toStringAsFixed(0)} (PKR ${livingPkrLac.toStringAsFixed(1)} Lac)'),
                    _summaryRow('Tuition for $_months Months:', '$currency ${tuitionForeign.toStringAsFixed(0)}'),
                    _summaryRow('Scholarship Deduction:', '- $currency ${grantForeign.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.softBlueBg, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primaryBlue),
const SizedBox(width: 8),
Expanded(child: Text(preset['visaRule'] as String, style: const TextStyle(fontSize: 12, color: AppColors.darkNavy, height: 1.35))),
],
),
),
],
),
),
),
);
}
Widget _summaryRow(String label, String val) {
return Padding(
padding: const EdgeInsets.only(bottom: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
Text(val, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
],
),
);
}
}
