import '../models/app_models.dart';

class MockData {
  static const String studentName = "Ayesha Tariq";
  static const String studentCity = "Rawalpindi, Pakistan";
  static const String targetDegree = "MS Computer Science / AI";
  static const String cgpa = "3.68 / 4.00";
  static const String ieltsScore = "7.0 Band";
  static const String budgetRange = "PKR 2.5M / yr";

  static const List<Map<String, String>> destinations = [
    {"name": "Germany", "flag": "🇩🇪", "unis": "42 Unis", "tag": "Low Tuition"},
    {"name": "UK", "flag": "🇬🇧", "unis": "68 Unis", "tag": "1-Yr Masters"},
    {"name": "Australia", "flag": "🇦🇺", "unis": "34 Unis", "tag": "PSW Visa"},
    {"name": "Canada", "flag": "🇨🇦", "unis": "29 Unis", "tag": "Co-op"},
    {"name": "Hungary", "flag": "🇭🇺", "unis": "18 Unis", "tag": "Stipendium"},
    {"name": "Malaysia", "flag": "🇲🇾", "unis": "22 Unis", "tag": "Affordable"},
  ];

  static const List<UniversityModel> universities = [
    UniversityModel(
      id: 'u1',
      name: 'Technical University of Munich (TUM)',
      country: 'Germany',
      city: 'Munich',
      flag: '🇩🇪',
      qsRank: 28,
      tuitionPerYear: '€2,000 / sem',
      pkrEquivalent: '~PKR 6.0 Lac / sem',
      minCgpa: '3.30',
      minIelts: '6.5',
      matchPercent: 94,
      intake: 'Winter 2026',
      topProgram: 'M.Sc. Informatics & AI',
      scholarshipAvailable: true,
    ),
    UniversityModel(
      id: 'u2',
      name: 'University of Melbourne',
      country: 'Australia',
      city: 'Melbourne',
      flag: '🇦🇺',
      qsRank: 13,
      tuitionPerYear: 'AUD 48,500 / yr',
      pkrEquivalent: '~PKR 88 Lac / yr',
      minCgpa: '3.50',
      minIelts: '6.5',
      matchPercent: 89,
      intake: 'July 2026',
      topProgram: 'Master of Computer Science',
      scholarshipAvailable: true,
    ),
    UniversityModel(
      id: 'u3',
      name: 'RWTH Aachen University',
      country: 'Germany',
      city: 'Aachen',
      flag: '🇩🇪',
      qsRank: 99,
      tuitionPerYear: '€0 (Semester Fee €310)',
      pkrEquivalent: '~PKR 95,000 / sem',
      minCgpa: '3.20',
      minIelts: '6.5',
      matchPercent: 92,
      intake: 'Winter 2026',
      topProgram: 'M.Sc. Data Science',
      scholarshipAvailable: true,
    ),
    UniversityModel(
      id: 'u4',
      name: 'University of Manchester',
      country: 'UK',
      city: 'Manchester',
      flag: '🇬🇧',
      qsRank: 34,
      tuitionPerYear: '£31,000 / yr',
      pkrEquivalent: '~PKR 1.1 Cr / yr',
      minCgpa: '3.30',
      minIelts: '6.5',
      matchPercent: 86,
      intake: 'Sep 2026',
      topProgram: 'MSc Advanced Computer Science',
      scholarshipAvailable: true,
    ),
  ];

  static const List<ScholarshipModel> scholarships = [
    ScholarshipModel(
      id: 's1',
      title: 'DAAD Study Scholarships (All Disciplines)',
      country: 'Germany',
      flag: '🇩🇪',
      fundingType: 'Fully Funded',
      monthlyStipend: '€934 / month + Flights',
      deadline: '16 Nov 2026',
      minCgpa: '3.20',
      languageReq: 'IELTS 6.5',
      matchPercent: 95,
      eligibilityNote: 'HEC attested 16-year BS degree required',
    ),
    ScholarshipModel(
      id: 's2',
      title: 'Stipendium Hungaricum Scholarship',
      country: 'Hungary',
      flag: '🇭🇺',
      fundingType: 'Fully Funded',
      monthlyStipend: 'HUF 43,700 + Dorm + Tuition',
      deadline: '15 Jan 2027',
      minCgpa: '3.00',
      languageReq: 'IELTS 6.0 / MOI',
      matchPercent: 91,
      eligibilityNote: 'Apply via HEC Portal & Tempus Foundation',
    ),
    ScholarshipModel(
      id: 's3',
      title: 'Chevening UK Government Scholarship',
      country: 'UK',
      flag: '🇬🇧',
      fundingType: 'Fully Funded',
      monthlyStipend: 'Full Tuition + £1,347/mo',
      deadline: '04 Nov 2026',
      minCgpa: '3.00',
      languageReq: '2 Yrs Work Exp',
      matchPercent: 82,
      eligibilityNote: 'Requires 2,800 hours work experience',
    ),
  ];

  static const List<ApplicationItem> applications = [
    ApplicationItem(
      id: 'a1',
      universityName: 'TU Munich (TUM)',
      programName: 'M.Sc. Informatics',
      country: 'Germany',
      flag: '🇩🇪',
      status: 'Docs Review',
      progress: 0.75,
      nextStep: 'Upload VPD from uni-assist',
      deadline: '31 May 2026',
    ),
    ApplicationItem(
      id: 'a2',
      universityName: 'RWTH Aachen',
      programName: 'M.Sc. Data Science',
      country: 'Germany',
      flag: '🇩🇪',
      status: 'Submitted',
      progress: 1.0,
      nextStep: 'Awaiting Admission Committee',
      deadline: 'Submitted',
    ),
    ApplicationItem(
      id: 'a3',
      universityName: 'University of Melbourne',
      programName: 'Master of CS',
      country: 'Australia',
      flag: '🇦🇺',
      status: 'Draft',
      progress: 0.40,
      nextStep: 'Finalize Statement of Purpose',
      deadline: '30 Apr 2026',
    ),
  ];

  static const List<DocumentItem> documents = [
    DocumentItem(
      title: 'BS Transcript & Degree (HEC Attested)',
      subtitle: 'OCR Verified • CGPA 3.68 Extracted',
      status: 'Verified',
      date: '10 Dec 2026',
    ),
    DocumentItem(
      title: 'IELTS Academic TRF',
      subtitle: 'OCR Verified • Overall 7.0 (L:7.5 R:7.0 W:6.5 S:7.0)',
      status: 'Verified',
      date: '05 Dec 2026',
    ),
    DocumentItem(
      title: 'Pakistani Passport (Bio Page)',
      subtitle: 'Valid until Oct 2031',
      status: 'Uploaded',
      date: '01 Dec 2026',
    ),
    DocumentItem(
      title: 'Statement of Purpose (SOP)',
      subtitle: 'Draft ready for AI review',
      status: 'Pending',
      date: 'Action needed',
    ),
  ];
}

