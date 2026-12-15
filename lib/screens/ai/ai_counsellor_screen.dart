import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/services/gemini_service.dart';
import 'package:abrovia/screens/explore/official_portals_screen.dart';

class AiCounsellorScreen extends StatefulWidget {
  const AiCounsellorScreen({super.key});

  @override
  State<AiCounsellorScreen> createState() => _AiCounsellorScreenState();
}

class _AiCounsellorScreenState extends State<AiCounsellorScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _thinking = false;
  String _studentSummary = 'Pakistani student, CGPA 3.60, IELTS 6.5';

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.isNotEmpty == true ? user!.displayName! : 'Student';
    _messages.add({
      'sender': 'ai',
      'text':
          'Assalam-o-Alaikum $name! I am your Abrovia AI Counsellor (Gemini 2.5 Flash). Ask me about university admissions, DAAD, HEC/MOFA attestation, Erasmus, China CSC, Türkiye Bursları, or UK visas.',
    });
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
          _studentSummary =
              'Name: ${d['name'] ?? user.displayName}, Degree: ${d['degree'] ?? 'MS'}, '
              'Field: ${d['fieldOfStudy'] ?? 'CS'}, CGPA: ${d['cgpa'] ?? '3.60'}, '
              'English: ${d['englishTest'] ?? 'IELTS 6.5'}, Countries: ${d['preferredCountries'] ?? []}';
        });
      }
    } catch (_) {}
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty || _thinking) return;
    final prompt = text.trim();
    _controller.clear();
    setState(() {
      _messages.add({'sender': 'user', 'text': prompt});
      _thinking = true;
    });

    final reply = await GeminiService.askCounsellor(
      userMessage: prompt,
      studentSummary: _studentSummary,
    );

    if (!mounted) return;
    setState(() {
      _messages.add({'sender': 'ai', 'text': reply});
      _thinking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quickPrompts = [
      'Best universities for my CGPA?',
      'DAAD & Germany Visa',
      'HEC & MOFA Attestation',
      'Erasmus Mundus',
      'CSC China Scholarship',
      'Türkiye Bursları',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Abrovia AI Counsellor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.public_rounded),
            tooltip: 'Official Websites',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OfficialPortalsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_thinking ? 1 : 0),
                itemBuilder: (_, i) {
                  if (_thinking && i == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Abrovia AI is thinking...',
                          style: TextStyle(
                              fontSize: 12.5,
                              fontStyle: FontStyle.italic,
                              color: AppColors.primaryBlue),
                        ),
                      ),
                    );
                  }
                  final isUser = _messages[i]['sender'] == 'user';
                  return Align(
                    alignment:
                        isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      constraints: const BoxConstraints(maxWidth: 285),
                      decoration: BoxDecoration(
                        color: isUser ? AppColors.primaryBlue : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: isUser
                            ? null
                            : Border.all(color: AppColors.borderLight),
                      ),
                      child: Text(
                        _messages[i]['text']!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: isUser ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: quickPrompts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(quickPrompts[i],
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.primaryBlue)),
                  backgroundColor: AppColors.softBlueBg,
                  side: BorderSide.none,
                  onPressed: () => _send(quickPrompts[i]),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Ask Abrovia AI Counsellor...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.primaryBlue,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => _send(_controller.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
