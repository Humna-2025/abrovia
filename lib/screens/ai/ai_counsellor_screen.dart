import 'package:abrovia/screens/ai/sop_generator_screen.dart';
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
  Map<String, dynamic> _profileData = {};
  List<Map<String, dynamic>> _activeApps = [];

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.isNotEmpty == true ? user!.displayName! : 'Student';
    _messages.add({
      'sender': 'ai',
      'text': 'Assalamualaikum $name! I am your Abrovia AI Counsellor & Personalized Guide. Ask me which universities match your CGPA, or ask about scholarships, documents, and visa steps.',
    });
    _loadLiveContext();
  }
Future _loadLiveContext() async {
final user = FirebaseAuth.instance.currentUser;
if (user == null) return;
try {
final doc = await FirebaseFirestore.instance.collection('students').doc(user.uid).get();
final appsSnap = await FirebaseFirestore.instance.collection('students').doc(user.uid).collection('applications').get();
if (mounted) {
setState(() {
_profileData = doc.data() ?? {'name': user.displayName ?? 'Student'};
_activeApps = appsSnap.docs.map((d) => d.data()).toList();
});
}
} catch (e) {}
}
Future _send(String text) async {
if (text.trim().isEmpty || _thinking) return;
final prompt = text.trim();
_controller.clear();
await _loadLiveContext();
setState(() {
_messages.add({'sender': 'user', 'text': prompt});
_thinking = true;
});
final reply = await GeminiService.askCounsellor(
userMessage: prompt,
profileData: _profileData,
history: List<Map<String, String>>.from(_messages),
activeApps: _activeApps,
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
'What is my next step?',
'DAAD & Germany Visa',
'HEC & MOFA Attestation',
'Erasmus Mundus',
'CSC China Scholarship',
'Turkiye Burslari',
];
return Scaffold(
appBar: AppBar(
title: const Text('Abrovia AI Counsellor'),
actions: [
          IconButton(icon: const Icon(Icons.edit_document), tooltip: 'AI SOP Generator', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SopGeneratorScreen()))),
IconButton(
icon: const Icon(Icons.public_rounded),
tooltip: 'Official Websites',
onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const OfficialPortalsScreen())),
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
itemBuilder: (c, i) {
if (_thinking && i == _messages.length) {
return const Align(
alignment: Alignment.centerLeft,
child: Padding(
padding: EdgeInsets.symmetric(vertical: 8),
child: Text('Abrovia AI is analyzing your profile...', style: TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: AppColors.primaryBlue)),
),
);
}
final isUser = _messages[i]['sender'] == 'user';
return Align(
alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
child: Container(
margin: const EdgeInsets.only(bottom: 10),
padding: const EdgeInsets.all(13),
constraints: const BoxConstraints(maxWidth: 285),
decoration: BoxDecoration(
color: isUser ? AppColors.primaryBlue : Colors.white,
borderRadius: BorderRadius.circular(14),
border: isUser ? null : Border.all(color: AppColors.borderLight),
),
child: Text(_messages[i]['text']!, style: TextStyle(fontSize: 13, height: 1.45, color: isUser ? Colors.white : AppColors.textPrimary)),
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
separatorBuilder: (c, i) => const SizedBox(width: 8),
itemBuilder: (c, i) => ActionChip(
label: Text(quickPrompts[i], style: const TextStyle(fontSize: 11.5, color: AppColors.primaryBlue)),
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
decoration: const InputDecoration(hintText: 'Ask Abrovia AI Counsellor...'),
),
),
const SizedBox(width: 8),
CircleAvatar(
radius: 23,
backgroundColor: AppColors.primaryBlue,
child: IconButton(
icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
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




