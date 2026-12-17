import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/models/app_models.dart';
import 'package:abrovia/widgets/abrovia_widgets.dart';

class UniversityDetailScreen extends StatefulWidget {
  final UniversityModel university;
  const UniversityDetailScreen({super.key, required this.university});

  @override
  State<UniversityDetailScreen> createState() => _UniversityDetailScreenState();
}

class _UniversityDetailScreenState extends State<UniversityDetailScreen> {
  bool _saving = false;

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
    return Scaffold(
      appBar: AppBar(title: Text(university.country)),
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
                        Text(university.flag, style: const TextStyle(fontSize: 30)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(university.name,
                                  style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800)),
                              Text('${university.city}, ${university.country}',
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        MatchBadge(percent: university.matchPercent),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.softBlueBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('QS World Rank #${university.qsRank}',
                              style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _infoTile('Top Program', university.topProgram),
              _infoTile('Tuition Fee',
                  '${university.tuitionPerYear} (${university.pkrEquivalent})'),
              _infoTile('Minimum Eligibility',
                  'CGPA ${university.minCgpa}+ | IELTS ${university.minIelts}'),
              _infoTile('Upcoming Intake', university.intake),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _saving ? null : _startApplication,
                icon: const Icon(Icons.add_task_rounded, size: 18),
                label: Text(_saving ? 'Adding to Tracker...' : 'Start Application'),
              ),
            ],
          ),
        ),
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
          Text(label,
              style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class ScholarshipDetailScreen extends StatelessWidget {
  final ScholarshipModel scholarship;
  const ScholarshipDetailScreen({super.key, required this.scholarship});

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
                        Text(scholarship.flag,
                            style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(scholarship.title,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    MatchBadge(percent: scholarship.matchPercent),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _tile('Coverage & Stipend',
                  '${scholarship.fundingType} | ${scholarship.monthlyStipend}'),
              _tile('Application Deadline', scholarship.deadline),
              _tile('Academic Criteria',
                  'Min CGPA ${scholarship.minCgpa} | ${scholarship.languageReq}'),
              _tile('Pakistani Applicant Note', scholarship.eligibilityNote),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Scholarship saved to your shortlist!'),
                      backgroundColor: AppColors.accentGreen,
                    ),
                  );
                },
icon: const Icon(Icons.bookmark_add_outlined, size: 18),
label: const Text('Save Scholarship'),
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
Text(label,
style: const TextStyle(
fontSize: 11.5,
color: AppColors.textSecondary,
fontWeight: FontWeight.w600)),
const SizedBox(height: 4),
Text(val,
style:
const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
],
),
);
}
}
