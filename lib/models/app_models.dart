class UniversityModel {
  final String id;
  final String name;
  final String country;
  final String city;
  final String flag;
  final int qsRank;
  final String tuitionPerYear;
  final String pkrEquivalent;
  final String minCgpa;
  final String minIelts;
  final int matchPercent;
  final String intake;
  final String topProgram;
  final bool scholarshipAvailable;

  const UniversityModel({
    required this.id,
    required this.name,
    required this.country,
    required this.city,
    required this.flag,
    required this.qsRank,
    required this.tuitionPerYear,
    required this.pkrEquivalent,
    required this.minCgpa,
    required this.minIelts,
    required this.matchPercent,
    required this.intake,
    required this.topProgram,
    required this.scholarshipAvailable,
  });
}

class ScholarshipModel {
  final String id;
  final String title;
  final String country;
  final String flag;
  final String fundingType;
  final String monthlyStipend;
  final String deadline;
  final String minCgpa;
  final String languageReq;
  final int matchPercent;
  final String eligibilityNote;

  const ScholarshipModel({
    required this.id,
    required this.title,
    required this.country,
    required this.flag,
    required this.fundingType,
    required this.monthlyStipend,
    required this.deadline,
    required this.minCgpa,
    required this.languageReq,
    required this.matchPercent,
    required this.eligibilityNote,
  });
}

class ApplicationItem {
  final String id;
  final String universityName;
  final String programName;
  final String country;
  final String flag;
  final String status;
  final double progress;
  final String nextStep;
  final String deadline;

  const ApplicationItem({
    required this.id,
    required this.universityName,
    required this.programName,
    required this.country,
    required this.flag,
    required this.status,
    required this.progress,
    required this.nextStep,
    required this.deadline,
  });
}

class DocumentItem {
  final String title;
  final String subtitle;
  final String status; // Verified, Uploaded, Pending
  final String date;

  const DocumentItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
  });
}

