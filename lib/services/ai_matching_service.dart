import 'dart:math';
import 'package:abrovia/models/app_models.dart';

class AiMatchingService {
  static double parseCgpa(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 3.50;
    final match = RegExp(r'([0-4]\.\d{1,2})').firstMatch(raw);
    return double.tryParse(match?.group(1) ?? '') ?? 3.50;
  }

  static double parseIelts(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 6.5;
    final lower = raw.toLowerCase();
    if (lower.contains('moi')) return 6.5;
    if (lower.contains('pte')) {
      final pte = int.tryParse(RegExp(r'(\d{2})').firstMatch(raw)?.group(1) ?? '') ?? 65;
      return pte >= 65 ? 7.0 : 6.0;
    }
    final match = RegExp(r'([4-9](?:\.0|\.5)?)').firstMatch(raw);
    return double.tryParse(match?.group(1) ?? '') ?? 6.5;
  }

  static int computeOverallReadiness({
    required String? cgpaStr,
    required String? englishStr,
    required List<dynamic>? countries,
  }) {
    final cgpa = parseCgpa(cgpaStr).clamp(2.0, 4.0);
    final ielts = parseIelts(englishStr).clamp(5.0, 9.0);
    final countryBonus = (countries != null && countries.isNotEmpty) ? 6.0 : 0.0;

    final cgpaScore = ((cgpa - 2.0) / 2.0) * 52.0;
    final ieltsScore = ((ielts - 5.0) / 4.0) * 42.0;
    return (cgpaScore + ieltsScore + countryBonus).round().clamp(55, 99);
  }

  static int scoreUniversity(
    UniversityModel uni, {
    required String? cgpaStr,
    required String? englishStr,
    required List<dynamic>? preferredCountries,
  }) {
    final studentCgpa = parseCgpa(cgpaStr);
    final reqCgpa = parseCgpa(uni.minCgpa);
    final studentIelts = parseIelts(englishStr);
    final reqIelts = parseIelts(uni.minIelts);

    // Feature vectors [normalized CGPA, normalized IELTS, country preference]
    final prefMatch = (preferredCountries != null &&
            preferredCountries.any((c) =>
                c.toString().toLowerCase() == uni.country.toLowerCase()))
        ? 1.0
        : 0.55;

    final vStudent = [studentCgpa / 4.0, studentIelts / 9.0, prefMatch];
    final vUni = [reqCgpa / 4.0, reqIelts / 9.0, 1.0];

    final dot = vStudent[0] * vUni[0] + vStudent[1] * vUni[1] + vStudent[2] * vUni[2];
    final magA = sqrt(vStudent[0] * vStudent[0] + vStudent[1] * vStudent[1] + vStudent[2] * vStudent[2]);
    final magB = sqrt(vUni[0] * vUni[0] + vUni[1] * vUni[1] + vUni[2] * vUni[2]);
    final cosine = (magA > 0 && magB > 0) ? (dot / (magA * magB)) : 0.85;

    double penalty = 0;
    if (studentCgpa < reqCgpa) penalty += (reqCgpa - studentCgpa) * 18;
    if (studentIelts < reqIelts) penalty += (reqIelts - studentIelts) * 12;

    return ((cosine * 98) - penalty).round().clamp(52, 98);
  }

  static int scoreScholarship(
    ScholarshipModel sch, {
    required String? cgpaStr,
    required String? englishStr,
    required List<dynamic>? preferredCountries,
  }) {
    final studentCgpa = parseCgpa(cgpaStr);
    final reqCgpa = parseCgpa(sch.minCgpa);
    final studentIelts = parseIelts(englishStr);

    double score = 74.0;
    if (studentCgpa >= reqCgpa) {
      score += min(14.0, (studentCgpa - reqCgpa) * 20.0 + 6.0);
    } else {
      score -= (reqCgpa - studentCgpa) * 20.0;
    }
    if (studentIelts >= 6.5) score += 6.0;
    if (preferredCountries != null &&
        preferredCountries.any((c) =>
            c.toString().toLowerCase() == sch.country.toLowerCase())) {
      score += 5.0;
    }
    return score.round().clamp(50, 98);
  }
}
