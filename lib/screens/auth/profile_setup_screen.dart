import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../home/main_navigation_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String _degree = "Master's (MS)";
  String _englishTest = 'IELTS 7.0';
  bool _saving = false;
  final _fieldCtrl = TextEditingController(text: 'Computer Science / AI');
  final _cgpaCtrl = TextEditingController(text: '3.68');
  final List<String> _selectedCountries = ['Germany', 'UK'];
  final List<String> _countries = [
    'Germany',
    'UK',
    'Australia',
    'Canada',
    'Hungary',
    'Malaysia',
  ];

  Future<void> _saveAndContinue() async {
    setState(() => _saving = true);
    try {
      await FirebaseService.saveAcademicProfile(
        degree: _degree,
        fieldOfStudy: _fieldCtrl.text,
        cgpa: _cgpaCtrl.text,
        englishTest: _englishTest,
        countries: _selectedCountries,
      );
    } catch (_) {
      // Proceed even in offline/guest mode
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
    _fieldCtrl.dispose();
    _cgpaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Academic Profile Setup')),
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
                    Icon(Icons.auto_awesome, color: AppColors.primaryBlue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Complete your academic profile so Abrovia AI can calculate and sync your university & scholarship matches.',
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
              const SizedBox(height: 18),
              const Text('Target Degree Level',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ["Bachelor's", "Master's (MS)", "PhD"].map((deg) {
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
              const SizedBox(height: 16),
              const Text('Field of Study',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _fieldCtrl,
                decoration: const InputDecoration(
                  hintText: 'Computer Science / Artificial Intelligence',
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
                        const Text('CGPA / %',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _cgpaCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                          const InputDecoration(hintText: '3.68 / 4.00'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('English Proficiency',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _englishTest,
                          items: const [
                            DropdownMenuItem(
                                value: 'IELTS 7.0', child: Text('IELTS 7.0')),
                            DropdownMenuItem(
                                value: 'IELTS 6.5', child: Text('IELTS 6.5')),
                            DropdownMenuItem(
                                value: 'PTE 65', child: Text('PTE 65')),
                            DropdownMenuItem(
                                value: 'MOI Letter', child: Text('MOI Letter')),
                          ],
                          onChanged: (v) =>
                              setState(() => _englishTest = v ?? 'IELTS 7.0'),
                        ),
                      ],
                    ),
                  ),
                ],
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
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(
                    _saving ? 'Saving to Cloud...' : 'Find My AI Matches'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
