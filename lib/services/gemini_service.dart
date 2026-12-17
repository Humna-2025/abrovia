import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:abrovia/data/mock_data.dart';
import 'package:abrovia/services/ai_matching_service.dart';

class GeminiService {
  static const String _envKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  static const String _fallbackKey = 'YOUR_GEMINI_API_KEY';

  static String get _effectiveKey => _envKey.isNotEmpty ? _envKey : _fallbackKey;
  static bool get hasValidKey => _effectiveKey.isNotEmpty && _effectiveKey != 'YOUR_GEMINI_API_KEY';

  static Future<String> askCounsellor({
    required String userMessage,
    required Map<String, dynamic> profileData,
    required List<Map<String, String>> history,
    List<Map<String, dynamic>> activeApps = const [],
  }) async {
    final name = (profileData['name'] as String?)?.trim().isNotEmpty == true ? profileData['name'] as String : 'Student';
    final degree = (profileData['degree'] as String?)?.trim().isNotEmpty == true ? profileData['degree'] as String : 'Not selected yet';
    final field = (profileData['fieldOfStudy'] as String?)?.trim().isNotEmpty == true ? profileData['fieldOfStudy'] as String : 'Not specified';
    final cgpa = (profileData['cgpa'] as String?)?.trim().isNotEmpty == true ? profileData['cgpa'] as String : 'Not provided';
    final ieltsStatus = (profileData['ieltsStatus'] as String?) ?? 'IELTS Not Taken Yet';
    final english = (profileData['englishTest'] as String?) ?? ieltsStatus;
    final countries = (profileData['preferredCountries'] as List<dynamic>?)?.join(', ') ?? 'None selected';
    final completionPct = AiMatchingService.computeProfileCompletion(profileData);

    final uniCatalog = MockData.universities
        .map((u) => '${u.name} (${u.country}): Program=${u.topProgram}, MinCGPA=${u.minCgpa}, MinIELTS=${u.minIelts}, Tuition=${u.tuitionPerYear} (${u.pkrEquivalent}), Deadline=${u.intake}')
        .join('\n');

    final schCatalog = MockData.scholarships
        .map((s) => '${s.title} (${s.country}): ${s.fundingType}, Stipend=${s.monthlyStipend}, MinCGPA=${s.minCgpa}, Req=${s.languageReq}, Deadline=${s.deadline}')
        .join('\n');

    if (hasValidKey) {
      try {
        final model = GenerativeModel(
          model: 'gemini-2.5-flash',
          apiKey: _effectiveKey,
          systemInstruction: Content.system(
            'You are Abrovia AI Counsellor & Study Abroad Guide for Pakistani students. '
            'Use ONLY the verified student profile and catalog below. Never invent deadlines, costs, or scholarship percentages. '
            'If CGPA or IELTS is missing, tell the student clearly what is missing and guide their next step.\n'
            'STUDENT PROFILE:\n'
            '- Name: $name\n- Profile Completion: $completionPct%\n- Target Degree: $degree\n- Field: $field\n'
            '- CGPA: $cgpa\n- IELTS Status: $ieltsStatus ($english)\n- Preferred Countries: $countries\n'
            '- Active Applications: ${activeApps.length}\n\n'
            'VERIFIED UNIVERSITIES:\n$uniCatalog\n\n'
            'VERIFIED SCHOLARSHIPS:\n$schCatalog',
          ),
        );

        final recentHistory = history.length > 6 ? history.sublist(history.length - 6) : history;
        final contents = <Content>[
          ...recentHistory.map((m) => m['sender'] == 'user'
              ? Content.text(m['text'] ?? '')
              : Content.model([TextPart(m['text'] ?? '')])),
          Content.text(userMessage),
        ];

        final response = await model.generateContent(contents);
        final reply = response.text?.trim();
        if (reply != null && reply.isNotEmpty) return reply;
      } catch (e) {
        debugPrint('Gemini API error: $e');
      }
    }

    return _profileAwareFallback(
      userMessage: userMessage,
      name: name,
      degree: degree,
      cgpaStr: cgpa,
      ieltsStatus: ieltsStatus,
      english: english,
      completionPct: completionPct,
      countries: profileData['preferredCountries'] as List<dynamic>?,
    );
  }

    static String _profileAwareFallback({
    required String userMessage,
    required String name,
    required String degree,
    required String cgpaStr,
    required String ieltsStatus,
    required String english,
    required int completionPct,
    List<dynamic>? countries,
  }) {
    final q = userMessage.toLowerCase();
    final parsedCgpa = AiMatchingService.parseCgpaOrNull(cgpaStr);

    if (q.contains('statement of purpose') || q.contains('sop')) {
      final uniMatch = RegExp(r'applying to (.+?) for (.+?)\.', caseSensitive: false).firstMatch(userMessage);
      final targetUni = uniMatch?.group(1) ?? 'your target international university';
      final targetProg = uniMatch?.group(2) ?? 'Computer Science';
      final motivMatch = RegExp(r'achievements/projects: (.+?)\. Use', caseSensitive: false).firstMatch(userMessage);
      final motiv = motivMatch?.group(1) ?? 'strong passion for research and software engineering';
      final gpaLine = parsedCgpa != null ? 'maintaining a cumulative GPA of ${parsedCgpa.toStringAsFixed(2)}/4.00' : 'building a solid academic foundation';

      return 'STATEMENT OF PURPOSE\n'
          'Applicant: $name | Program: $targetProg | Institution: $targetUni\n\n'
          '1. Introduction & Motivation\n'
          'My fascination with how intelligent software systems solve real-world problems has driven my academic journey in $targetProg. '
          'I am applying to $targetUni to deepen my technical expertise and contribute to impactful research, inspired by $motiv.\n\n'
          '2. Academic Background & Technical Preparation\n'
          'During my studies in Pakistan, I developed strong analytical and programming skills while $gpaLine. '
          'Through hands-on coursework and practical development projects, I gained experience in software design, data-driven problem solving, and collaborative engineering.\n\n'
          '3. Why $targetUni\n'
          '$targetUni stands out for its research-oriented curriculum, modern laboratories, and international academic environment. '
          'Joining this program will allow me to bridge theoretical concepts with industry-grade innovation.\n\n'
          '4. Future Career Goals\n'
          'Upon completing my studies at $targetUni, I aim to advance research and technology development in Pakistan and globally, '
          'creating scalable solutions that benefit society. Thank you for considering my application.\n\n'
          'Sincerely,\n$name';
    }

    if (q.contains('next step') || q.contains('complete my profile') || q.contains('prepare my documents')) {
      final steps = <String>[];
      if (degree == 'Not selected yet') steps.add('1. Select your Target Degree (BS, Master’s, or PhD) in Academic Profile Setup.');
      if (parsedCgpa == null) steps.add('${steps.length + 1}. Enter your CGPA or scan your transcript in ML Kit OCR Document Vault.');
      if (ieltsStatus != 'IELTS Completed') steps.add('${steps.length + 1}. Book/complete IELTS (target 6.5+) and update your score from "$ieltsStatus".');
      if (countries == null || countries.isEmpty) steps.add('${steps.length + 1}. Select your Preferred Study Destinations to unlock tailored country matches.');
      steps.add('${steps.length + 1}. Attest your degree/transcript via HEC (eservices.hec.gov.pk) & MOFA Apostille (apostille.mofa.gov.pk).');
      return 'Assalamualaikum $name! Your profile is currently $completionPct% complete (CGPA: $cgpaStr | $english).\n\nYour Personalized Next Steps:\n${steps.join('\n')}';
    }

    if (q.contains('ielts') && (q.contains('not taken') || q.contains('without') || q.contains('can i'))) {
      return 'Assalamualaikum $name! Since your status is "$ieltsStatus":\n'
          '• Germany: Most public English-taught programs strictly require IELTS 6.0–6.5 or TOEFL iBT before final admission.\n'
          '• Malaysia & Hungary: Select universities (such as Universiti Malaya or Stipendium Hungaricum tracks) accept a Medium of Instruction (MOI) certificate conditionally, though IELTS 6.0+ is strongly recommended.\n'
          '• Next Step: Register for IELTS Academic and update your score in Profile Setup once completed.';
    }

    if (q.contains('daad') && q.contains('erasmus')) {
      final gpaNote = parsedCgpa != null
          ? (parsedCgpa >= 3.20
              ? 'Your CGPA (${parsedCgpa.toStringAsFixed(2)}) meets the typical 3.20+ competitive threshold.'
              : 'Your current CGPA (${parsedCgpa.toStringAsFixed(2)}) is slightly below the 3.20+ typical cutoff for DAAD/Erasmus, making Türkiye Bursları (2.80+ min) and Stipendium Hungaricum (2.80+ min) stronger matches.')
          : 'Enter your CGPA first so I can verify exact scholarship cutoffs.';
      return 'Assalamualaikum $name! Scholarship Eligibility Breakdown:\n'
          '• $gpaNote\n'
          '• DAAD Germany: €934–€1,300/mo stipend + insurance + travel (Min CGPA 3.20, IELTS 6.5).\n'
          '• Erasmus Mundus: €1,400/mo stipend + full tuition waiver (Min CGPA 3.20, IELTS 6.5).\n'
          '• Türkiye Bursları: Full tuition + dorm + flights + stipend (Min CGPA 2.80, IELTS 6.0/MOI).\n'
          '• Note: Your IELTS status is currently "$ieltsStatus" — complete IELTS 6.5 to apply.';
    }

    if (q.contains('cgpa') || q.contains('gpa') || q.contains('match') || q.contains('eligible') || q.contains('best universities')) {
      final eligible = MockData.universities.where((u) {
        final req = AiMatchingService.parseCgpaOrNull(u.minCgpa) ?? 3.0;
        return parsedCgpa != null && parsedCgpa >= req;
      }).toList();

      final buffer = StringBuffer();
      buffer.writeln('Assalamualaikum $name! Based on your actual Abrovia profile (Completion: $completionPct%):');
      buffer.writeln('• CGPA: ${parsedCgpa != null ? parsedCgpa.toStringAsFixed(2) : "Not Provided"}');
      buffer.writeln('• IELTS: $english');
      buffer.writeln('• Target Degree: $degree\n');

      if (parsedCgpa == null) {
        buffer.writeln('Next Step: Enter your CGPA in Academic Profile Setup or scan your transcript in Document Vault so I can evaluate exact university eligibility.');
      } else if (eligible.isEmpty) {
        buffer.writeln('Your current CGPA (${parsedCgpa.toStringAsFixed(2)}) is below the 3.20+ minimum of top-100 universities in our shortlist.');
      } else {
        buffer.writeln('Verified Universities Matching Your CGPA (${parsedCgpa.toStringAsFixed(2)}):');
        for (final u in eligible) {
          final pct = AiMatchingService.scoreUniversity(
            u,
            cgpaStr: cgpaStr,
            englishStr: english,
            ieltsStatus: ieltsStatus,
            preferredCountries: countries,
          );
          buffer.writeln('• ${u.name} (${u.country}) — Min CGPA ${u.minCgpa}, Min IELTS ${u.minIelts} | Compatibility: $pct%');
        }
        if (ieltsStatus != 'IELTS Completed') {
          buffer.writeln('\nImportant: Your IELTS status is "$ieltsStatus". Completing IELTS 6.5+ is required before submitting applications.');
        }
      }
      return buffer.toString().trim();
    }

    if (q.contains('daad') || q.contains('germany') || q.contains('blocked')) {
      return '🇩🇪 Germany & DAAD Verified Guidance:\n• DAAD Grants: €934–€1,300/month stipend, health insurance & travel allowance (Min CGPA 3.20, IELTS 6.5, HEC-attested 16-year degree).\n• German National Visa: Requires €11,904/year Blocked Account, university admission letter, and MOFA Apostille.';
    }
    if (q.contains('hec') || q.contains('mofa') || q.contains('attest')) {
      return '🇵🇰 HEC & MOFA Attestation Steps:\n1. Verify Matric/Inter certificates via IBCC.\n2. Apply for degree/transcript attestation at eservices.hec.gov.pk.\n3. Book MOFA Hague Apostille at apostille.mofa.gov.pk.';
    }
    if (q.contains('erasmus')) {
      return '🇪🇺 Erasmus Mundus Joint Masters (EMJM):\n• Study across 2–3 European universities with €1,400/month stipend, 100% tuition waiver, and travel allowance.';
    }
    if (q.contains('china') || q.contains('csc')) {
      return '🇨🇳 CSC China Government Scholarship:\n• Covers full tuition, university hostel, medical insurance & ¥3,000–¥3,500/month stipend via campuschina.org.';
    }
    if (q.contains('turk') || q.contains('burslar')) {
      return '🇹🇷 Turkiye Burslari (Turkish Government Scholarship):\n• Fully funded for BS, MS & PhD: covers full tuition, 1-year Turkish language course, dormitory, return flights, health insurance & monthly stipend via turkiyeburslari.gov.tr.';
    }
    if (q.contains('uk') || q.contains('chevening') || q.contains('cas')) {
      return '🇬🇧 UK Student Visa & Chevening:\n• Chevening covers full 1-year Masters tuition + £1,347/mo stipend (requires 2 years work experience).\n• UK Student Visa requires CAS letter, 28-day bank statement, IOM TB test & IHS health surcharge.';
    }
    return 'Assalamualaikum $name! Your profile is $completionPct% complete (CGPA: $cgpaStr | $english). Ask me "Which universities match my CGPA?", or ask about DAAD Germany, Erasmus Mundus, CSC China, Turkiye Burslari, Chevening UK, or HEC/MOFA Visa steps.';
  }
}
