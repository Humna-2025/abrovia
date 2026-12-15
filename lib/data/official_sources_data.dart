import '../models/app_models.dart';

class OfficialPortal {
  final String id;
  final String title;
  final String organization;
  final String country;
  final String flag;
  final String domain;
  final String url;
  final String category; // Scholarship, Attestation, Visa
  final String fundingSummary;
  final String deadlineWindow;
  final String eligibilitySummary;
  final List<String> requiredDocs;

  const OfficialPortal({
    required this.id,
    required this.title,
    required this.organization,
    required this.country,
    required this.flag,
    required this.domain,
    required this.url,
    required this.category,
    required this.fundingSummary,
    required this.deadlineWindow,
    required this.eligibilitySummary,
    required this.requiredDocs,
  });
}

class VisaGuideItem {
  final String country;
  final String flag;
  final String visaType;
  final String financialProof;
  final String processingTime;
  final String officialUrl;
  final List<String> steps;

  const VisaGuideItem({
    required this.country,
    required this.flag,
    required this.visaType,
    required this.financialProof,
    required this.processingTime,
    required this.officialUrl,
    required this.steps,
  });
}

class OfficialKnowledgeBase {
  static const List<OfficialPortal> officialPortals = [
    OfficialPortal(
      id: 'hec',
      title: 'HEC Pakistan Foreign Scholarships & Attestation',
      organization: 'Higher Education Commission (HEC) Pakistan',
      country: 'Pakistan',
      flag: '🇵🇰',
      domain: 'hec.gov.pk',
      url: 'https://www.hec.gov.pk/english/scholarshipsgrants/lao/pages/default.aspx',
      category: 'Scholarship & Attestation',
      fundingSummary: 'Nominates Pakistani/AJK nationals for CSC China, Stipendium Hungaricum, Commonwealth & foreign G2G grants',
      deadlineWindow: 'Varies by bilateral program (Oct – Feb)',
      eligibilitySummary: 'Pakistani/AJK citizen; valid HEC HAT (MS/PhD) or USAT (BS) score required on e-portal',
      requiredDocs: [
        'CNIC / B-Form & Pakistani Passport',
        'HEC Attested Matric, Inter & BS/MS Degrees',
        'Valid HAT / USAT Test Scorecard',
        'Medical Fitness Certificate & Police Clearance',
      ],
    ),
    OfficialPortal(
      id: 'daad',
      title: 'DAAD Germany Scholarship Database',
      organization: 'Deutscher Akademischer Austauschdienst (DAAD)',
      country: 'Germany',
      flag: '🇩🇪',
      domain: 'daad.de',
      url: 'https://www.daad.pk/en/find-funding/scholarship-database/',
      category: 'Scholarship',
      fundingSummary: '€934/month (Masters) or €1,300/month (PhD) + travel allowance, health insurance & tuition waiver',
      deadlineWindow: 'Aug – Nov annually (EPOS / Study Scholarships)',
      eligibilitySummary: '16-year HEC-recognized Bachelor degree; strong CGPA; IELTS 6.5 or German B2/C1 depending on course',
      requiredDocs: [
        'Europass CV & Motivation Letter',
        'HEC Attested Transcripts & Degree',
        'IELTS / TOEFL or MOI Certificate',
        'Two Academic Recommendation Letters',
      ],
    ),
    OfficialPortal(
      id: 'erasmus',
      title: 'Erasmus Mundus Joint Masters Catalogue',
      organization: 'European Education and Culture Executive Agency (EACEA)',
      country: 'European Union',
      flag: '🇪🇺',
      domain: 'erasmus-plus.ec.europa.eu',
      url: 'https://erasmus-plus.ec.europa.eu/opportunities/individuals/students/erasmus-mundus-joint-masters',
      category: 'Scholarship',
      fundingSummary: '€1,400/month full living stipend + 100% tuition waiver + travel & visa installation allowance across 2+ EU countries',
      deadlineWindow: 'Oct – Jan annually (for Sept intake)',
      eligibilitySummary: 'Completed 16-year Bachelor degree before enrollment; IELTS 6.5+ / TOEFL iBT 90+',
      requiredDocs: [
        'Passport & Proof of Residence',
        'Official Bachelor Degree & Transcripts',
        'IELTS / TOEFL Scorecard',
        '2 Reference Letters & Program-Specific SOP',
      ],
    ),
    OfficialPortal(
      id: 'turkiye',
      title: 'Türkiye Bursları Government Scholarships',
      organization: 'Presidency for Turks Abroad and Related Communities (YTB)',
      country: 'Türkiye',
      flag: '🇹🇷',
      domain: 'turkiyeburslari.gov.tr',
      url: 'https://turkiyeburslari.gov.tr',
      category: 'Scholarship',
      fundingSummary: 'Full tuition + monthly stipend + free university dormitory + 1-year Turkish language course + return flight + health insurance',
      deadlineWindow: '10 Jan – 20 Feb annually',
      eligibilitySummary: 'Min 70% marks for BS, 75% for MS/PhD (90% for Health Sciences); Age under 21 (BS), 30 (MS), 35 (PhD)',
      requiredDocs: [
        'Valid Passport or National ID (CNIC)',
        'Matric, FSc / BS Transcripts & Certificates',
        'Letter of Intent (SOP) & 2 Reference Letters',
        'IELTS/GRE (only if required by chosen Turkish university)',
      ],
    ),
    OfficialPortal(
      id: 'china',
      title: 'China CSC Government Scholarships',
      organization: 'China Scholarship Council (Campus China)',
      country: 'China',
      flag: '🇨🇳',
      domain: 'campuschina.org',
      url: 'https://campuschina.org',
      category: 'Scholarship',
      fundingSummary: 'Full tuition + free on-campus accommodation + CNY 3,000/mo (MS) or CNY 3,500/mo (PhD) + medical insurance',
      deadlineWindow: 'Nov – Mar annually (Type A via HEC & Type B direct to university)',
      eligibilitySummary: 'Pakistani citizen in good health; under 25 (BS), 35 (MS), 40 (PhD); English Proficiency Certificate (MOI) accepted',
      requiredDocs: [
        'CSC Online Application Form + HEC LAO Form (for Type A)',
        'Notarized Highest Degree & Transcripts',
        'Study Plan / Research Proposal (800+ words)',
        'Foreigner Physical Examination Form & Police Clearance',
      ],
    ),
    OfficialPortal(
      id: 'uk',
      title: 'British Council Study UK & GREAT Scholarships',
      organization: 'British Council & UK Government GREAT Campaign',
      country: 'United Kingdom',
      flag: '🇬🇧',
      domain: 'britishcouncil.pk',
      url: 'https://www.britishcouncil.pk/study-uk/scholarships-funding/great-scholarships-pakistan',
      category: 'Scholarship',
      fundingSummary: 'Minimum £10,000 towards 1-year UK taught Master tuition fees at participating UK universities (plus Chevening & Commonwealth routes)',
      deadlineWindow: 'Feb – May annually (varies by participating UK university)',
      eligibilitySummary: 'Pakistani passport holder & permanent resident; undergraduate degree; university offer letter; IELTS/UKVI English requirement',
      requiredDocs: [
        'Pakistani Passport & University Admission Offer',
        'Bachelor Degree & Transcripts',
        'IELTS Academic / UKVI SELT Score',
        'Personal Statement & Ambassadorial Motivation Essay',
      ],
    ),
  ];

  static const List<VisaGuideItem> visaGuides = [
    VisaGuideItem(
      country: 'Germany',
      flag: '🇩🇪',
      visaType: 'National Student Visa (Section 16b)',
      financialProof: 'Blocked Account (Sperrkonto) €11,904/year (~PKR 36.2 Lac) or DAAD Award Letter',
      processingTime: '6 – 12 weeks (Embassy Islamabad / Consulate Karachi)',
      officialUrl: 'https://diplo.de',
      steps: [
        'Receive German university admission letter (Zulassungsbescheid)',
        'Open German Blocked Account (Expatrio / Fintiba) and deposit €11,904',
        'Get Matric, Inter, and BS degrees attested by IBCC, HEC, and MOFA',
        'Book appointment on German Embassy Consular Services Portal & submit biometrics',
      ],
    ),
    VisaGuideItem(
      country: 'United Kingdom',
      flag: '🇬🇧',
      visaType: 'UK Student Route Visa (Tier 4)',
      financialProof: 'Unpaid Tuition + £1,334/mo (London) or £1,023/mo (Outside London) for 9 months held 28 days',
      processingTime: '3 – 4 weeks (VFS Global Gerrys Pakistan)',
      officialUrl: 'https://www.gov.uk',
      steps: [
        'Accept unconditional offer & pay tuition deposit to receive CAS number',
        'Complete IOM UK Tuberculosis (TB) Test in Islamabad, Lahore, Mirpur, or Karachi',
        'Maintain 28-day bank statement in student or parent name',
        'Pay IHS healthcare surcharge, submit online GOV.UK form & visit VFS Gerrys',
      ],
    ),
    VisaGuideItem(
      country: 'European Union (Erasmus)',
      flag: '🇪🇺',
      visaType: 'National Long-Stay Study Visa (Type D)',
      financialProof: 'EACEA Erasmus Mundus Scholarship Grant Letter (€1,400/mo) — waives personal bank balance',
      processingTime: '3 – 6 weeks via host country embassy / VFS',
      officialUrl: 'https://europa.eu',
      steps: [
        'Download signed EACEA Scholarship Award & Consortium Admission Letter',
        'Attest academic documents from HEC & MOFA (plus Apostille if required by host EU state)',
        'Arrange Schengen travel & health insurance (covered by Erasmus consortium)',
        'Submit Type-D visa file at the first host country embassy in Islamabad',
      ],
    ),
    VisaGuideItem(
      country: 'China',
      flag: '🇨🇳',
      visaType: 'X1 Long-Term Student Visa (>180 days)',
      financialProof: 'JW201 / JW202 Visa Form + CSC Full Scholarship Admission Notice',
      processingTime: '1 – 2 weeks (Gerrys Visa Drop-box Pakistan)',
      officialUrl: 'https://campuschina.org',
      steps: [
        'Receive original Admission Notice & JW201/JW202 form from Chinese university',
        'Complete Foreigner Physical Examination Form at authorized hospital',
        'Fill COVA online Chinese visa form & book Gerrys submission slot',
        'Convert X1 visa to Residence Permit within 30 days of arriving in China',
      ],
    ),
    VisaGuideItem(
      country: 'Türkiye',
      flag: '🇹🇷',
      visaType: 'Turkish Student Visa (Education)',
      financialProof: 'Türkiye Bursları Official Acceptance & Scholarship Certificate',
      processingTime: '2 – 4 weeks (Anatolia Travel Services Pakistan)',
      officialUrl: 'https://turkiyeburslari.gov.tr',
      steps: [
        'Download Türkiye Bursları Award Letter & University Acceptance Certificate',
        'Get Matric/FSc equivalence & HEC/MOFA document verification',
        'Submit passport, biometric photos & scholarship certificate at Anatolia Visa Center',
        'Apply for Turkish Student Residence Permit (İkamet) upon arrival',
      ],
    ),
  ];

  static const List<Map<String, dynamic>> hecChecklist = [
    {
      'title': '1. IBCC Equivalence & Attestation (Matric & FSc/A-Levels)',
      'portal': 'https://ibcc.edu.pk',
      'details': 'Verify SSC & HSSC certificates through your BISE board and get IBCC attestation before applying to HEC.',
    },
    {
      'title': '2. HEC Degree & Transcript Attestation (e-Portal)',
      'portal': 'https://hec.gov.pk',
      'details': 'Create an account on HEC e-Services, upload CNIC + Matric/Inter + BS/MS degrees, and choose courier or urgent walk-in slot.',
    },
    {
      'title': '3. HAT / USAT Test Registration (ETC HEC)',
      'portal': 'https://etc.hec.gov.pk/',
      'details': 'Mandatory for HEC Learning Opportunities Abroad (CSC China, Hungarian, Commonwealth scholarships). Minimum 50% score required.',
    },
    {
      'title': '4. MOFA Attestation & Apostille (Ministry of Foreign Affairs)',
      'portal': 'https://mofa.gov.pk',
      'details': 'Required after HEC/IBCC attestation for Germany, EU Erasmus, China, and Türkiye embassy visa submissions.',
    },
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
      id: 'u3',
      name: 'University College London (UCL) — GREAT UK',
      country: 'United Kingdom',
      city: 'London',
      flag: '🇬🇧',
      qsRank: 9,
      tuitionPerYear: '£34,000 (£10k GREAT Grant)',
      pkrEquivalent: '~PKR 86 Lac after Grant',
      minCgpa: '3.50',
      minIelts: '7.0',
      matchPercent: 88,
      intake: 'Sep 2026',
      topProgram: 'MSc Machine Learning',
      scholarshipAvailable: true,
    ),
    UniversityModel(
      id: 'u4',
      name: 'Tsinghua University (CSC Eligible)',
      country: 'China',
      city: 'Beijing',
      flag: '🇨🇳',
      qsRank: 20,
      tuitionPerYear: 'Full CSC Scholarship',
      pkrEquivalent: 'PKR 0 (CNY 3,000 Stipend)',
      minCgpa: '3.30',
      minIelts: '6.5 / MOI',
      matchPercent: 91,
      intake: 'Sep 2026',
      topProgram: 'Master of Advanced Computing',
      scholarshipAvailable: true,
    ),
    UniversityModel(
      id: 'u5',
      name: 'Middle East Technical University (METU)',
      country: 'Türkiye',
      city: 'Ankara',
      flag: '🇹🇷',
      qsRank: 285,
      tuitionPerYear: 'Full Türkiye Bursları',
      pkrEquivalent: 'PKR 0 + Stipend + Dorm',
      minCgpa: '3.00',
      minIelts: 'English Medium',
      matchPercent: 90,
      intake: 'Sep 2026',
      topProgram: 'MS Computer Engineering',
      scholarshipAvailable: true,
    ),
  ];
}

