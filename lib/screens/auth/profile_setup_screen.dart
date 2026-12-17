import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/screens/home/main_navigation_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  String? _degree;
  String _ieltsStatus = 'IELTS Not Taken Yet';
  String? _ieltsScore;
  bool _saving = false;
  bool _loadingProfile = true;

  late final TextEditingController _nameCtrl;
  final _fieldCtrl = TextEditingController();
  final _cgpaCtrl = TextEditingController();
  final List<String> _selectedCountries = [];

  final List<String> _degreeOptions = [
    "Undergraduate (BS)",
    "Master's (MS)",
    "PhD",
  ];
  final List<String> _ieltsStatusOptions = [
    'IELTS Not Taken Yet',
    'Planning to Take IELTS',
    'IELTS Completed',
  ];
  final List<String> _ieltsScores = [
    'IELTS 5.5',
    'IELTS 6.0',
    'IELTS 6.5',
    'IELTS 7.0',
    'IELTS 7.5',
    'IELTS 8.0+',
  ];
  final List<String> _countries = [
    'Germany',
    'UK',
    'Australia',
    'Canada',
    'Hungary',
    'Malaysia',
  ];

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _nameCtrl = TextEditingController(
      text: user?.displayName?.isNotEmpty == true ? user!.displayName! : '',
    );
    _loadExistingUserProfile();
  }

  Future<void> _loadExistingUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loadingProfile = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('students')
          .doc(user.uid)
          .get();
      final d = doc.data();
      if (d != null && mounted) {
        if ((d['name'] as String?)?.trim().isNotEmpty == true) {
          _nameCtrl.text = d['name'] as String;
        }
        if ((d['degree'] as String?)?.trim().isNotEmpty == true) {
          _degree = d['degree'] as String;
        }
        if ((d['fieldOfStudy'] as String?)?.trim().isNotEmpty == true) {
          _fieldCtrl.text = d['fieldOfStudy'] as String;
        }
        if ((d['cgpa'] as String?)?.trim().isNotEmpty == true) {
          _cgpaCtrl.text = d['cgpa'] as String;
        }
        if ((d['ieltsStatus'] as String?)?.trim().isNotEmpty == true) {
          _ieltsStatus = d['ieltsStatus'] as String;
        }
        final savedEnglish = d['englishTest'] as String?;
        if (_ieltsStatus == 'IELTS Completed' &&
            savedEnglish != null &&
            _ieltsScores.contains(savedEnglish)) {
          _ieltsScore = savedEnglish;
        }
        final savedCountries = d['preferredCountries'] as List<dynamic>?;
        if (savedCountries != null) {
          _selectedCountries
            ..clear()
            ..addAll(savedCountries.map((e) => e.toString()));
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingProfile = false);
  }

  Future<void> _saveAndContinue() async {
    setState(() => _saving = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      final enteredName = _nameCtrl.text.trim();
      final enteredCgpa = _cgpaCtrl.text.trim();
      final enteredField = _fieldCtrl.text.trim();
      final effectiveEnglish =
          (_ieltsStatus == 'IELTS Completed' && _ieltsScore != null)
              ? _ieltsScore!
              : _ieltsStatus;

      if (user != null) {
        if (enteredName.isNotEmpty) {
          await user.updateDisplayName(enteredName);
        }
        await FirebaseFirestore.instance.collection('students').doc(user.uid).set({
          'uid': user.uid,
          'name': enteredName.isNotEmpty
              ? enteredName
              : (user.displayName ?? 'Student'),
          'email': user.email ?? '',
          'degree': _degree ?? '',
          'fieldOfStudy': enteredField,
          'cgpa': enteredCgpa,
          'ieltsStatus': _ieltsStatus,
          'englishTest': effectiveEnglish,
          'preferredCountries': _selectedCountries,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (_) {}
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
super.dispose();
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Academic Profile Setup')),
body: SafeArea(
child: _loadingProfile
? const Center(child: CircularProgressIndicator())
: SingleChildScrollView(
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
'Enter your academic details below. Optional fields remain empty unless you provide them.',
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
hintText: 'Enter your full name',
prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
),
),
const SizedBox(height: 16),
const Text('Target Degree Level',
style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
const SizedBox(height: 8),
Wrap(
spacing: 8,
children: _degreeOptions.map((deg) {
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
onSelected: (val) =>
setState(() => _degree = val ? deg : null),
);
}).toList(),
),
const SizedBox(height: 16),
const Text('Field of Study (Optional)',
style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
const SizedBox(height: 6),
TextField(
controller: _fieldCtrl,
decoration: const InputDecoration(
hintText: 'e.g., Computer Science / AI',
prefixIcon: Icon(Icons.menu_book_rounded, size: 20),
),
),
const SizedBox(height: 14),
const Text('CGPA (Optional, out of 4.00)',
style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
const SizedBox(height: 6),
TextField(
controller: _cgpaCtrl,
keyboardType:
const TextInputType.numberWithOptions(decimal: true),
decoration: const InputDecoration(
hintText: 'Leave empty if not entered yet',
prefixIcon: Icon(Icons.school_outlined, size: 20),
),
),
const SizedBox(height: 14),
const Text('IELTS Status',
style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
const SizedBox(height: 6),
DropdownButtonFormField(
initialValue: _ieltsStatus,
items: _ieltsStatusOptions
.map((s) => DropdownMenuItem(value: s, child: Text(s)))
.toList(),
onChanged: (v) {
setState(() {
_ieltsStatus = v ?? 'IELTS Not Taken Yet';
if (_ieltsStatus != 'IELTS Completed') {
_ieltsScore = null;
}
});
},
),
if (_ieltsStatus == 'IELTS Completed') ...[
const SizedBox(height: 12),
const Text('IELTS Overall Band',
style: TextStyle(
fontSize: 13, fontWeight: FontWeight.w700)),
const SizedBox(height: 6),
DropdownButtonFormField(
initialValue: _ieltsScore,
hint: const Text('Select your IELTS band'),
items: _ieltsScores
.map((s) =>
DropdownMenuItem(value: s, child: Text(s)))
.toList(),
onChanged: (v) => setState(() => _ieltsScore = v),
),
],
const SizedBox(height: 16),
const Text('Preferred Study Destinations (Optional)',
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
icon: const Icon(Icons.check_circle_outline_rounded,
size: 18),
label: Text(_saving
? 'Saving Profile...'
: 'Save & Open Dashboard'),
),
],
),
),
),
);
}
}
