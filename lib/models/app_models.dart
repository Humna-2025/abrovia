class UniversityModel {
  final String id;
  final String name;
  final String country;
  final String city;
  final String flag;
  final int qsRank;
  final String tuitionPerYear;
  final int annualTuitionEur;
  final int annualLivingEur;
  final String pkrEquivalent;
  final double minCgpaVal;
  final String minCgpa;
  final double minIeltsVal;
  final String minIelts;
  final int matchPercent;
  final String intake;
  final String deadline;
  final String topProgram;
  final String degreeLevel;
  final String officialUrl;
  final String applicationPortalUrl;
  final String availableScholarship;
  final int scholarshipCoverageEur;
  final String scholarshipCoverageNote;
  final List<String> requiredDocs;
  final bool scholarshipAvailable;

  const UniversityModel({
    required this.id,
    required this.name,
    required this.country,
    required this.city,
    required this.flag,
    required this.qsRank,
    required this.tuitionPerYear,
    required this.annualTuitionEur,
    required this.annualLivingEur,
    required this.pkrEquivalent,
    required this.minCgpaVal,
    required this.minCgpa,
    required this.minIeltsVal,
    required this.minIelts,
    required this.matchPercent,
    required this.intake,
    required this.deadline,
    required this.topProgram,
    required this.degreeLevel,
    required this.officialUrl,
    required this.applicationPortalUrl,
    required this.availableScholarship,
    required this.scholarshipCoverageEur,
    required this.scholarshipCoverageNote,
    required this.requiredDocs,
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
  final double minCgpaVal;
  final String minCgpa;
  final double minIeltsVal;
  final String languageReq;
  final String degreeLevels;
  final int matchPercent;
  final String eligibilityNote;
  final String officialUrl;

  const ScholarshipModel({
    required this.id,
    required this.title,
    required this.country,
    required this.flag,
    required this.fundingType,
    required this.monthlyStipend,
    required this.deadline,
    required this.minCgpaVal,
    required this.minIeltsVal,
    required this.minCgpa,
    required this.languageReq,
    required this.degreeLevels,
    required this.matchPercent,
    required this.eligibilityNote,
    required this.officialUrl,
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
  final String status;
  final String date;

  const DocumentItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
  });
}
