import 'dart:math';
import 'package:abrovia/models/app_models.dart';

class MatchEvaluation {
  final int matchPercent;
  final String eligibilityStatus;
  final int estimatedTotalEur;
  final int maxScholarshipEur;
  final int remainingContributionEur;
  final String scholarshipProbability;

  const MatchEvaluation({
    required this.matchPercent,
    required this.eligibilityStatus,
    required this.estimatedTotalEur,
    required this.maxScholarshipEur,
    required this.remainingContributionEur,
    required this.scholarshipProbability,
  });
}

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
    if (lower.contains('not taken') || lower.contains('not uploaded') || lower.contains('planning')) {
      return null;
    }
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

  static MatchEvaluation evaluateUniversity(
    UniversityModel uni, {
    required String? cgpaStr,
    required String? englishStr,
    String? ieltsStatus,
    String? degreeStr,
    String? fieldStr,
    List<dynamic>? preferredCountries,
  }) {
    final studentCgpa = parseCgpaOrNull(cgpaStr);
    final studentIelts = parseIeltsOrNull(englishStr, ieltsStatus: ieltsStatus);
    final totalEur = uni.annualTuitionEur + uni.annualLivingEur;
    final maxSchEur = uni.scholarshipAvailable ? uni.scholarshipCoverageEur : 0;
    final remainingWithGrant = max(0, totalEur - maxSchEur);

    if (studentCgpa == null && studentIelts == null) {
      return MatchEvaluation(
        matchPercent: 0,
        eligibilityStatus: 'Incomplete Profile (Enter CGPA/IELTS)',
        estimatedTotalEur: totalEur,
        maxScholarshipEur: maxSchEur,
        remainingContributionEur: remainingWithGrant,
        scholarshipProbability: 'Unknown (Profile Missing)',
      );
    }

    final prefMatch = (preferredCountries != null &&
            preferredCountries.any((c) => c.toString().toLowerCase() == uni.country.toLowerCase()))
        ? 1.0
        : 0.6;
    final degreeMatch = (degreeStr != null &&
            degreeStr.isNotEmpty &&
            uni.degreeLevel.toLowerCase().contains(degreeStr.toLowerCase().split(' ').first))
        ? 1.0
        : 0.8;

    final effCgpa = studentCgpa ?? 0.0;
    final effIelts = studentIelts ?? 0.0;

    final vStudent = [effCgpa / 4.0, effIelts / 9.0, prefMatch, degreeMatch];
    final vUni = [uni.minCgpaVal / 4.0, uni.minIeltsVal / 9.0, 1.0, 1.0];

    final dot = vStudent[0] * vUni[0] + vStudent[1] * vUni[1] + vStudent[2] * vUni[2] + vStudent[3] * vUni[3];
    final magA = sqrt(vStudent[0] * vStudent[0] + vStudent[1] * vStudent[1] + vStudent[2] * vStudent[2] + vStudent[3] * vStudent[3]);
    final magB = sqrt(vUni[0] * vUni[0] + vUni[1] * vUni[1] + vUni[2] * vUni[2] + vUni[3] * vUni[3]);
    final cosine = (magA > 0 && magB > 0) ? (dot / (magA * magB)) : 0.0;

    double penalty = 0;
    bool meetsCgpa = false;
    bool meetsIelts = false;

    if (studentCgpa == null) {
      penalty += 22;
    } else if (studentCgpa >= uni.minCgpaVal) {
      meetsCgpa = true;
    } else {
      penalty += (uni.minCgpaVal - studentCgpa) * 28;
    }

    if (studentIelts == null) {
      penalty += 16;
    } else if (studentIelts >= uni.minIeltsVal) {
      meetsIelts = true;
    } else {
      penalty += (uni.minIeltsVal - studentIelts) * 16;
    }

    final pct = ((cosine * 98) - penalty).round().clamp(15, 98);

    String status;
    if (meetsCgpa && meetsIelts) {
      status = 'Eligible';
    } else if (meetsCgpa && studentIelts == null) {
      status = 'Conditional (IELTS Pending)';
    } else if (studentCgpa != null && studentCgpa >= uni.minCgpaVal - 0.15) {
      status = 'Borderline / Conditional';
    } else {
      status = 'Below Min Requirement';
    }

    String schProb;
    if (!uni.scholarshipAvailable) {
      schProb = 'No Major Grant Listed';
    } else if (meetsCgpa && meetsIelts && (studentCgpa ?? 0) >= 3.45) {
      schProb = 'Competitive (Strong Profile)';
    } else if (meetsCgpa) {
      schProb = 'Moderate (Needs Strong SOP)';
    } else {
      schProb = 'Low (Below Grant Cutoff)';
    }

    return MatchEvaluation(
      matchPercent: pct,
      eligibilityStatus: status,
      estimatedTotalEur: totalEur,
      maxScholarshipEur: maxSchEur,
      remainingContributionEur: remainingWithGrant,
      scholarshipProbability: schProb,
    );
  }

  static int scoreUniversity(
    UniversityModel uni, {
    required String? cgpaStr,
    required String? englishStr,
    String? ieltsStatus,
    String? degreeStr,
    List<dynamic>? preferredCountries,
  }) {
    return evaluateUniversity(
      uni,
      cgpaStr: cgpaStr,
      englishStr: englishStr,
      ieltsStatus: ieltsStatus,
      degreeStr: degreeStr,
      preferredCountries: preferredCountries,
    ).matchPercent;
  }

  static int scoreScholarship(
    ScholarshipModel sch, {
    required String? cgpaStr,
    required String? englishStr,
    String? ieltsStatus,
    List<dynamic>? preferredCountries,
  }) {
    final studentCgpa = parseCgpaOrNull(cgpaStr);
    final studentIelts = parseIeltsOrNull(englishStr, ieltsStatus: ieltsStatus);

    if (studentCgpa == null && studentIelts == null) return 0;

    double score = 60.0;
    if (studentCgpa != null) {
      if (studentCgpa >= sch.minCgpaVal) {
        score += min(20.0, (studentCgpa - sch.minCgpaVal) * 22.0 + 8.0);
      } else {
        score -= (sch.minCgpaVal - studentCgpa) * 26.0;
      }
    } else {
      score -= 18.0;
    }

    if (studentIelts != null && studentIelts >= sch.minIeltsVal) {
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
