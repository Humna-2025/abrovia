import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class AiCounsellorScreen extends StatefulWidget {
  const AiCounsellorScreen({super.key});

  @override
  State<AiCounsellorScreen> createState() => _AiCounsellorScreenState();
}

class _AiCounsellorScreenState extends State<AiCounsellorScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'ai',
      'text':
      'Assalam-o-Alaikum Ayesha! Based on your 3.68 CGPA and IELTS 7.0, you have a 94% match for TUM & RWTH Aachen in Germany. Ask me anything about blocked accounts, HEC attestation, or scholarships!',
    },
  ];

  void _send(String text) {
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add({'sender': 'user', 'text': text.trim()});
      _messages.add({
        'sender': 'ai',
        'text':
        'For Germany Winter 2026: You will need a blocked account of €11,904 (~PKR 36.2 Lac), HEC-attested BS degree/transcripts, and uni-assist VPD at least 6 weeks before the deadline.',
      });
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final quickPrompts = [
      'Germany Blocked Account PKR?',
      'HEC & MOFA Attestation steps',
      'DAAD Scholarship eligibility',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Abrovia AI Counsellor')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (_, i) {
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
                          height: 1.4,
                          color:
                          isUser ? Colors.white : AppColors.textPrimary,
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
                      decoration: const InputDecoration(
                        hintText: 'Ask about visas, fees, or SOP...',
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

