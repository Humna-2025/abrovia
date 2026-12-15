import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  // Paste your free Gemini API key from https://google.com
  static const String _apiKey = 'YOUR_GEMINI_API_KEY';

  static bool get hasValidKey =>
      _apiKey.isNotEmpty && _apiKey != 'YOUR_GEMINI_API_KEY';

  static Future<String> askCounsellor({
    required String userMessage,
    required String studentSummary,
  }) async {
    if (!hasValidKey) {
      return _offlineFallback(userMessage);
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
        systemInstruction: Content.system(
          'You are Abrovia AI Counsellor, an expert study-abroad advisor for Pakistani students. '
          'Give accurate, concise, practical guidance on universities, DAAD Germany, HEC Pakistan attestation, '
          'MOFA Apostille, Erasmus Mundus, CSC China, Türkiye Bursları, UK Chevening, blocked accounts, and visas. '
          'Student profile: $studentSummary',
        ),
      );
      final response = await model.generateContent([Content.text(userMessage)]);
      return response.text?.trim().isNotEmpty == true
          ? response.text!.trim()
          : _offlineFallback(userMessage);
    } catch (_) {
      return _offlineFallback(userMessage);
    }
  }

  static String _offlineFallback(String q) {
    final query = q.toLowerCase();
    if (query.contains('daad') || query.contains('germany') || query.contains('blocked')) {
      return '🇩🇪 Germany & DAAD Guide:\n• DAAD covers €934/month + health insurance + flights.\n• Student Visa requires €11,904/year Blocked Account, HEC-attested 16-year degree, and uni-assist VPD.';
    } else if (query.contains('hec') || query.contains('mofa') || query.contains('attest')) {
      return '🇵🇰 HEC & MOFA Attestation Steps:\n1. Apply at eservices.hec.gov.pk with Matric, Inter & BS transcripts.\n2. Complete courier/walk-in verification.\n3. Get MOFA Apostille at apostille.mofa.gov.pk.';
    } else if (query.contains('erasmus')) {
      return '🇪🇺 Erasmus Mundus Joint Masters:\n• Study across 2–3 European universities with €1,400/month stipend and 100% tuition waiver.';
    } else if (query.contains('china') || query.contains('csc')) {
      return '🇨🇳 CSC China Government Scholarship:\n• Covers full tuition, free hostel, medical insurance & ¥3,000–¥3,500/mo stipend via campuschina.org.';
    } else if (query.contains('turkey') || query.contains('turkiye') || query.contains('burslari')) {
      return '🇹🇷 Türkiye Bursları:\n• Fully funded for BS, MS & PhD including 1-year Turkish language course, dorm, flights & monthly stipend.';
    } else if (query.contains('uk') || query.contains('chevening')) {
      return '🇬🇧 UK Student Visa & Chevening:\n• Chevening covers full tuition + £1,347/mo (requires 2 yrs work exp). Standard UK visa requires CAS, 28-day bank statement & IOM TB test.';
    }
    return 'I am your Abrovia AI Counsellor! Ask me about DAAD Germany, HEC/MOFA attestation, Erasmus Mundus, CSC China, Türkiye Bursları, or UK Visas.';
  }
}
