import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/services/gemini_service.dart';

class SopGeneratorScreen extends StatefulWidget {
  const SopGeneratorScreen({super.key});

  @override
  State<SopGeneratorScreen> createState() => _SopGeneratorScreenState();
}

class _SopGeneratorScreenState extends State<SopGeneratorScreen> {
  final _uniCtrl = TextEditingController(text: 'Technical University of Munich (TUM)');
  final _programCtrl = TextEditingController();
  final _highlightsCtrl = TextEditingController();
  Map<String, dynamic> _profile = {};
  String _generatedSop = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('students')
          .doc(user.uid)
          .get();
      final d = doc.data();
      if (d != null && mounted) {
        setState(() {
          _profile = d;
          final field = (d['fieldOfStudy'] as String?)?.trim() ?? '';
          if (field.isNotEmpty) {
            _programCtrl.text = field;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _generateSop() async {
    if (_uniCtrl.text.trim().isEmpty || _loading) return;
    setState(() => _loading = true);

    final uni = _uniCtrl.text.trim();
    final prog = _programCtrl.text.trim().isNotEmpty
        ? _programCtrl.text.trim()
        : (_profile['fieldOfStudy'] ?? 'Computer Science');
    final highlights = _highlightsCtrl.text.trim().isNotEmpty
        ? _highlightsCtrl.text.trim()
        : 'Final year project in AI/mobile development and strong academic interest';

    final prompt =
        'Write a professional, well-structured 350-word Statement of Purpose (SOP) for a Pakistani student '
        'applying to $uni for $prog. '
        'Highlight these achievements/projects: $highlights. '
        'Use the student profile provided in system instructions accurately without inventing fake grades or test scores. '
        'Include Introduction, Academic Background, Why This University, and Career Goals.';

    final reply = await GeminiService.askCounsellor(
      userMessage: prompt,
      profileData: _profile,
      history: const [],
    );

    if (!mounted) return;
    setState(() {
      _generatedSop = reply;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _uniCtrl.dispose();
    _programCtrl.dispose();
    _highlightsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = (_profile['name'] as String?)?.trim().isNotEmpty == true
        ? _profile['name'] as String
        : 'Student';
    final cgpa = (_profile['cgpa'] as String?)?.trim().isNotEmpty == true
        ? _profile['cgpa'] as String
        : 'Not set';

    return Scaffold(
      appBar: AppBar(title: const Text('AI SOP Generator')),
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
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: AppColors.primaryBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Generating tailored SOP for $name (CGPA: $cgpa) using Gemini 2.5 Flash.',
                        style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.darkNavy,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('Target University / Scholarship',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _uniCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., TU Munich / DAAD Scholarship',
                  prefixIcon: Icon(Icons.account_balance_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Target Program',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _programCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g., M.Sc. Informatics / Data Science',
                  prefixIcon: Icon(Icons.school_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Projects, Research or Motivation (Optional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _highlightsCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'e.g., Built Abrovia AI mobile app, interested in ML & cloud systems',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loading ? null : _generateSop,
                icon: const Icon(Icons.edit_document, size: 18),
                label: Text(_loading
                    ? 'Drafting Statement of Purpose...'
                    : 'Generate SOP with Gemini AI'),
              ),
              if (_generatedSop.isNotEmpty) ...[
                const SizedBox(height: 18),
                Container(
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Generated SOP Draft',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkNavy)),
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: _generatedSop));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('SOP copied to clipboard!'),
                                  backgroundColor: AppColors.accentGreen,
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy'),
                          ),
                        ],
                      ),
                      const Divider(),
                      Text(
                        _generatedSop,
                        style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
