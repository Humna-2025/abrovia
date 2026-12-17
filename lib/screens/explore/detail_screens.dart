import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/models/app_models.dart';
import 'package:abrovia/services/ai_matching_service.dart';
import 'package:abrovia/widgets/abrovia_widgets.dart';
import 'package:abrovia/widgets/in_app_browser_screen.dart';

class UniversityDetailScreen extends StatefulWidget {
  final UniversityModel university;
  const UniversityDetailScreen({super.key, required this.university});

  @override
  State<UniversityDetailScreen> createState() => _UniversityDetailScreenState();
}

class _UniversityDetailScreenState extends State<UniversityDetailScreen> {
  bool _saving = false;

  String _officialPortalUrl(UniversityModel u) {
    final n = u.name.toLowerCase();
    if (n.contains('munich') || n.contains('tum')) return 'https://tum.de';
    if (n.contains('rwth') || n.contains('aachen')) return 'https://rwth-aachen.de';
    if (n.contains('berlin')) return 'https://tu.berlin';
    if (n.contains('kaist')) return 'https://kaist.ac.kr';
    if (n.contains('manchester')) return 'https://manchester.ac.uk';
    if (n.contains('melbourne')) return 'https://unimelb.edu.au';
    if (n.contains('toronto')) return 'https://utoronto.ca';
    if (n.contains('lorand') || n.contains('elte')) return 'https://elte.hu';
    if (n.contains('metu') || n.contains('middle east')) return 'https://metu.edu.tr';
    if (n.contains('malaya')) return 'https://um.edu.my';
    return 'https://daad.de';
  }

  Future<void> _startApplication() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in with an account to track applications.'),
          backgroundColor: AppColors.accentRed,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final appsRef = FirebaseFirestore.instance
          .collection('students')
          .doc(user.uid)
          .collection('applications');

      final existing = await appsRef
          .where('universityId', isEqualTo: widget.university.id)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.university.name} is already in your Application Tracker.'),
            backgroundColor: AppColors.primaryBlue,
          ),
        );
      } else {
        await appsRef.add({
          'uid': user.uid,
          'universityId': widget.university.id,
          'universityName': widget.university.name,
          'programName': widget.university.topProgram,
          'country': widget.university.country,
          'flag': widget.university.flag,
          'status': 'Draft',
          'progress': 0.25,
          'nextStep': 'Upload HEC-attested transcript & IELTS proof',
          'deadline': widget.university.intake,
          'createdAt': FieldValue.serverTimestamp(),
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added ${widget.university.name} to your live Application Tracker!'),
            backgroundColor: AppColors.accentGreen,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save application: $e'),
          backgroundColor: AppColors.accentRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final university = widget.university;
    final user = FirebaseAuth.instance.currentUser;
    final portalUrl = _officialPortalUrl(university);

    return Scaffold(
      appBar: AppBar(title: Text(university.country)),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: user != null
              ? FirebaseFirestore.instance.collection('students').doc(user.uid).snapshots()
              : null,
          builder: (context, snapshot) {
            final p = snapshot.data?.data() ?? {};
            final eval = AiMatchingService.evaluateUniversity(
              university,
              cgpaStr: p['cgpa'] as String?,
              englishStr: p['englishTest'] as String?,
              ieltsStatus: p['ieltsStatus'] as String?,
              degreeStr: p['degree'] as String?,
              fieldStr: p['fieldOfStudy'] as String?,
              preferredCountries: p['preferredCountries'] as List<dynamic>?,
            );

            final pkrRemaining = (eval.remainingContributionEur * 305 / 100000).toStringAsFixed(1);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(university.flag, style: const TextStyle(fontSize: 30)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(university.name,
                                      style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                                  Text('${university.city}, ${university.country}',
                                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            MatchBadge(percent: eval.matchPercent),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.softBlueBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('QS World Rank #${university.qsRank}',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: eval.eligibilityStatus == 'Eligible'
                                    ? AppColors.softGreenBg
                                    : AppColors.softBlueBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(eval.eligibilityStatus,
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: eval.eligibilityStatus == 'Eligible'
                                          ? const Color(0xFF065F46)
                                          : AppColors.primaryBlue)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _infoTile('Top Program', university.topProgram),
                  _infoTile('Minimum Eligibility', 'CGPA ${university.minCgpa}+ | IELTS ${university.minIelts}'),
                  _infoTile('Upcoming Intake & Deadline', university.intake),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.softBlueBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Verified Financial & Scholarship Breakdown (Annual)',
style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.darkNavy)),
const SizedBox(height: 8),
_costRow('Tuition Fee:', '${university.tuitionPerYear} (${university.pkrEquivalent})'),
_costRow('Est. Living + Tuition Total:', 'EUR ${eval.estimatedTotalEur}/yr'),
_costRow('Scholarship Coverage:', university.scholarshipAvailable ? 'Up to EUR ${eval.maxScholarshipEur}/yr' : 'None listed'),
_costRow('Scholarship Probability:', eval.scholarshipProbability),
const Divider(height: 14),
_costRow(
'Remaining Student Contribution:',
'EUR ${eval.remainingContributionEur}/yr (~PKR $pkrRemaining Lac)',
bold: true,
),
],
),
),
const SizedBox(height: 6),
ElevatedButton.icon(
onPressed: _saving ? null : _startApplication,
icon: const Icon(Icons.add_task_rounded, size: 18),
label: Text(_saving ? 'Adding to Tracker...' : 'Start Application (Track Progress)'),
),
const SizedBox(height: 10),
SizedBox(
width: double.infinity,
child: OutlinedButton.icon(
onPressed: () => Navigator.push(
context,
MaterialPageRoute(
builder: (c) => InAppBrowserScreen(
title: '${university.name} Portal',
url: portalUrl,
),
),
),
icon: const Icon(Icons.open_in_browser_rounded, size: 18, color: AppColors.primaryBlue),
label: const Text('Open Official University Portal',
style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
),
),
],
),
);
},
),
),
);
}
Widget _costRow(String label, String val, {bool bold = false}) {
return Padding(
padding: const EdgeInsets.only(bottom: 4),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
Flexible(
child: Text(
val,
textAlign: TextAlign.end,
style: TextStyle(
fontSize: 12.5,
fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
color: bold ? AppColors.primaryBlue : AppColors.textPrimary,
),
),
),
],
),
);
}
Widget _infoTile(String label, String value) {
return Container(
width: double.infinity,
margin: const EdgeInsets.only(bottom: 10),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: AppColors.borderLight),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
const SizedBox(height: 4),
Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
],
),
);
}
}
class ScholarshipDetailScreen extends StatelessWidget {
final ScholarshipModel scholarship;
const ScholarshipDetailScreen({super.key, required this.scholarship});
String _scholarshipUrl(ScholarshipModel s) {
final t = s.title.toLowerCase();
if (t.contains('daad')) return 'daad.de';
if (t.contains('erasmus')) return 'europa.eu';
if (t.contains('hungaricum')) return 'stipendiumhungaricum.hu';
if (t.contains('chevening')) return 'chevening.org';
if (t.contains('csc') || t.contains('china')) return 'campuschina.org';
if (t.contains('turk') || t.contains('burslar')) return 'turkiyeburslari.gov.tr';
return 'hec.gov.pk';
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Scholarship Details')),
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(16),
border: Border.all(color: AppColors.borderLight),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Text(scholarship.flag, style: const TextStyle(fontSize: 28)),
const SizedBox(width: 10),
Expanded(
child: Text(scholarship.title,
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
),
],
),
const SizedBox(height: 10),
MatchBadge(percent: scholarship.matchPercent),
],
),
),
const SizedBox(height: 14),
_tile('Coverage & Stipend', '${scholarship.fundingType} | ${scholarship.monthlyStipend}'),
_tile('Application Deadline', scholarship.deadline),
_tile('Academic Criteria', 'Min CGPA ${scholarship.minCgpa} | ${scholarship.languageReq}'),
_tile('Pakistani Applicant Note', scholarship.eligibilityNote),
const SizedBox(height: 18),
ElevatedButton.icon(
onPressed: () => Navigator.push(
context,
MaterialPageRoute(
builder: (c) => InAppBrowserScreen(
title: scholarship.title,
url: _scholarshipUrl(scholarship),
),
),
),
icon: const Icon(Icons.open_in_browser_rounded, size: 18),
label: const Text('Open Official Scholarship Portal'),
),
],
),
),
),
);
}
Widget _tile(String label, String val) {
return Container(
width: double.infinity,
margin: const EdgeInsets.only(bottom: 10),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: AppColors.borderLight),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
const SizedBox(height: 4),
Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
],
),
);
}
}
