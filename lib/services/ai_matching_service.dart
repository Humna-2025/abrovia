import 'dart:math';
import 'package:abrovia/models/app_models.dart';

class AiMatchingService {
  static double? parseCgpaOrNull(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final match = RegExp(r'([0-4](?:\.\d{1,3})?)').firstMatch(raw.trim());
    final val = double.tryParse(match?.group(1) ?? '');
    if (val == null || val <= 0 || val > 4.0) return null;
    return val;
  }

  static double? parseIeltsOrNull(String? raw, {String? ieltsStatus}) {
    if (ieltsStatus == 'IELTS Not Taken Yet' || ieltsStatus == 'Planning to Take IELTS') {
      return null;
    }
    if (raw == null || raw.trim().isEmpty) return null;
    final lower = raw.toLowerCase();
    if (lower.contains('not taken') || lower.contains('planning')) return null;
    if (lower.contains('moi')) return 6.5;
    if (lower.contains('pte')) {
      final pte = int.tryParse(RegExp(r'(\d{2})').firstMatch(raw)?.group(1) ?? '');
      if (pte == null) return null;
      return pte >= 65 ? 7.0 : 6.0;
    }
    final match = RegExp(r'([4-9](?:\.0|\.5)?)').firstMatch(raw);
    return double.tryParse(match?.group(1) ?? '');
  }

  static int computeProfileCompletion(Map<String, dynamic> data) {
    int filled = 0;
    const int totalFields = 6;
    if ((data['name'] as String?)?.trim().isNotEmpty == true) filled++;
    if ((data['degree'] as String?)?.trim().isNotEmpty == true) filled++;
    if ((data['fieldOfStudy'] as String?)?.trim().isNotEmpty == true) filled++;
    if (parseCgpaOrNull(data['cgpa'] as String?) != null) filled++;
    final status = data['ieltsStatus'] as String?;
    final score = parseIeltsOrNull(data['englishTest'] as String?, ieltsStatus: status);
    if (status == 'IELTS Completed' && score != null) filled++;
    final countries = data['preferredCountries'] as List<dynamic>?;
    if (countries != null && countries.isNotEmpty) filled++;
    return ((filled / totalFields) * 100).round();
  }

  static int computeOverallReadiness({
    required String? cgpaStr,
    required String? englishStr,
    String? ieltsStatus,
    List<dynamic>? countries,
  }) {
    final cgpa = parseCgpaOrNull(cgpaStr);
    final ielts = parseIeltsOrNull(englishStr, ieltsStatus: ieltsStatus);
    if (cgpa == null && ielts == null) return 0;

    double score = 0.0;
    if (cgpa != null) {
      score += ((cgpa.clamp(2.0, 4.0) - 2.0) / 2.0) * 52.0;
    }
    if (ielts != null) {
      score += ((ielts.clamp(5.0, 9.0) - 5.0) / 4.0) * 42.0;
    }
    if (countries != null && countries.isNotEmpty) {
      score += 6.0;
    }
    return score.round().clamp(0, 99);
  }

  static int scoreUniversity(
    UniversityModel uni, {
    required String? cgpaStr,
    required String? englishStr,
    String? ieltsStatus,
    List<dynamic>? preferredCountries,
  }) {
    final studentCgpa = parseCgpaOrNull(cgpaStr);
    final reqCgpa = parseCgpaOrNull(uni.minCgpa) ?? 3.0;
    final studentIelts = parseIeltsOrNull(englishStr, ieltsStatus: ieltsStatus);
    final reqIelts = parseIeltsOrNull(uni.minIelts) ?? 6.5;

    if (studentCgpa == null && studentIelts == null) return 0;

    final prefMatch = (preferredCountries != null &&
            preferredCountries.any((c) => c.toString().toLowerCase() == uni.country.toLowerCase()))
        ? 1.0
        : 0.55;

    final effectiveCgpa = studentCgpa ?? 0.0;
    final effectiveIelts = studentIelts ?? 0.0;

    final vStudent = [effectiveCgpa / 4.0, effectiveIelts / 9.0, prefMatch];
    final vUni = [reqCgpa / 4.0, reqIelts / 9.0, 1.0];

    final dot = vStudent[0] * vUni[0] + vStudent[1] * vUni[1] + vStudent[2] * vUni[2];
    final magA = sqrt(vStudent[0] * vStudent[0] + vStudent[1] * vStudent[1] + vStudent[2] * vStudent[2]);
    final magB = sqrt(vUni[0] * vUni[0] + vUni[1] * vUni[1] + vUni[2] * vUni[2]);
    final cosine = (magA > 0 && magB > 0) ? (dot / (magA * magB)) : 0.0;

    double penalty = 0;
    if (studentCgpa == null) {
      penalty += 22;
    } else if (studentCgpa < reqCgpa) {
      penalty += (reqCgpa - studentCgpa) * 22;
    }
    if (studentIelts == null) {
      penalty += 18;
    } else if (studentIelts < reqIelts) {
      penalty += (reqIelts - studentIelts) * 14;
    }

    return ((cosine * 98) - penalty).round().clamp(15, 98);
  }

  static int scoreScholarship(
    ScholarshipModel sch, {
    required String? cgpaStr,
    required String? englishStr,
    String? ieltsStatus,
    List<dynamic>? preferredCountries,
  }) {
    final studentCgpa = parseCgpaOrNull(cgpaStr);
    final reqCgpa = parseCgpaOrNull(sch.minCgpa) ?? 3.0;
    final studentIelts = parseIeltsOrNull(englishStr, ieltsStatus: ieltsStatus);

    if (studentCgpa == null && studentIelts == null) return 0;

    double score = 60.0;
    if (studentCgpa != null) {
      if (studentCgpa >= reqCgpa) {
        score += min(18.0, (studentCgpa - reqCgpa) * 20.0 + 8.0);
      } else {
        score -= (reqCgpa - studentCgpa) * 24.0;
      }
    } else {
      score -= 15.0;
    }

    if (studentIelts != null && studentIelts >= 6.5) {
      score += 10.0;
    } else if (studentIelts == null) {
      score -= 12.0;
    }

    if (preferredCountries != null &&
        preferredCountries.any((c) => c.toString().toLowerCase() == sch.country.toLowerCase())) {
      score += 6.0;
    }
    return score.round().clamp(15, 98);
  }
}
