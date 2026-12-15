import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/services/firebase_service.dart';
import 'package:abrovia/screens/home/main_navigation_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _fieldCtrl;
  late final TextEditingController _cgpaCtrl;
  late final TextEditingController _ieltsBreakdownCtrl;
  late final TextEditingController _budgetCtrl;

  String _degree = "Master's (MS)";
  String _ieltsOverall = '6.5';
  bool _saving = false;
  late List<String> _selectedCountries;

  final List<String> _countries = [
    'Germany',
    'UK',
    'Europe (EU)',
    'China',
    'Türkiye',
  ];

  @override
  void initState() {
    super.initState();
    final p = FirebaseService.activeProfile;
    _nameCtrl = TextEditingController(
        text: p.name == 'Student' || p.name == 'Guest Student' ? '' : p.name);
    _fieldCtrl = TextEditingController(text: p.fieldOfStudy);
    _cgpaCtrl = TextEditingController(text: p.cgpa);
    _ieltsBreakdownCtrl = TextEditingController(
        text: p.ieltsBreakdown.isEmpty ? 'L:7.0 R:6.5 W:6.0 S:6.5' : p.ieltsBreakdown);
    _budgetCtrl = TextEditingController(text: p.budget);
    _degree = p.degree.isNotEmpty ? p.degree : "Master's (MS)";
    _ieltsOverall = p.ieltsOverall.isNotEmpty ? p.ieltsOverall : '6.5';
    _selectedCountries = List<String>.from(
        p.preferredCountries.isEmpty ? ['Germany', 'UK'] : p.preferredCountries);
  }

  Future<void> _saveAndContinue() async {
    if (_nameCtrl.text.trim().isEmpty || _cgpaCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your Full Name and CGPA / Marks %.'),
          backgroundColor: AppColors.primaryBlue,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await FirebaseService.saveAcademicProfile(
        fullName: _nameCtrl.text,
        degree: _degree,
        fieldOfStudy: _fieldCtrl.text,
        cgpa: _cgpaCtrl.text,
        ieltsOverall: _ieltsOverall,
        ieltsBreakdown: _ieltsBreakdownCtrl.text,
        budget: _budgetCtrl.text,
        countries: _selectedCountries,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved locally (Sync note: $e)')),
        );
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          (route) => false,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _fieldCtrl.dispose();
    _cgpaCtrl.dispose();
    _ieltsBreakdownCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Student Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softBlueBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.person_pin_rounded, color: AppColors.primaryBlue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Complete your academic profile so Abrovia can tailor scholarships, visa checklists, and university matches to you.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.darkNavy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Full Name',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., Humna Nawaz',
                  prefixIcon: Icon(Icons.badge_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Applying For (Degree Level)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ["Bachelor's (BS)", "Master's (MS)", "PhD"].map((deg) {
                  final selected = _degree == deg;
                  return ChoiceChip(
                    label: Text(deg),
                    selected: selected,
                    selectedColor: AppColors.primaryBlue,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) => setState(() => _degree = deg),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Field of Study / Major',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _fieldCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., BS Computer Science / Software Engineering',
                  prefixIcon: Icon(Icons.menu_book_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CGPA or Marks %',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _cgpaCtrl,
                          decoration: const InputDecoration(
                              hintText: 'e.g., 3.65 or 82%'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('IELTS / English',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _ieltsOverall,
                          items: const [
                            DropdownMenuItem(value: '8.0', child: Text('IELTS 8.0')),
                            DropdownMenuItem(value: '7.5', child: Text('IELTS 7.5')),
                            DropdownMenuItem(value: '7.0', child: Text('IELTS 7.0')),
                            DropdownMenuItem(value: '6.5', child: Text('IELTS 6.5')),
                            DropdownMenuItem(value: '6.0', child: Text('IELTS 6.0')),
                            DropdownMenuItem(value: 'MOI', child: Text('MOI Letter')),
                          ],
                          onChanged: (v) =>
                              setState(() => _ieltsOverall = v ?? '6.5'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('IELTS Band Breakdown (L / R / W / S)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _ieltsBreakdownCtrl,
                decoration: const InputDecoration(
                  hintText: 'L:7.0 R:6.5 W:6.0 S:6.5',
                  prefixIcon: Icon(Icons.translate_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Annual Tuition & Living Budget',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _budgetCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., Full Scholarship / PKR 2.5M per yr',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Preferred Study Destinations',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _countries.map((country) {
                  final active = _selectedCountries.contains(country);
                  return FilterChip(
                    label: Text(country),
                    selected: active,
                    selectedColor: AppColors.softBlueBg,
                    checkmarkColor: AppColors.primaryBlue,
                    labelStyle: TextStyle(
                      color: active
                          ? AppColors.primaryBlue
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    onSelected: (val) {
                      setState(() {
                        val
                            ? _selectedCountries.add(country)
                            : _selectedCountries.remove(country);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saving ? null : _saveAndContinue,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                label: Text(
                    _saving ? 'Saving Profile...' : 'Save Profile & Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
