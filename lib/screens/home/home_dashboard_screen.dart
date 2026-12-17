import 'package:abrovia/screens/explore/budget_calculator_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/data/mock_data.dart';
import 'package:abrovia/models/app_models.dart';
import 'package:abrovia/services/ai_matching_service.dart';
import 'package:abrovia/services/notification_service.dart';
import 'package:abrovia/widgets/abrovia_widgets.dart';
import 'package:abrovia/screens/auth/profile_setup_screen.dart';
import 'package:abrovia/screens/explore/detail_screens.dart';
import 'package:abrovia/screens/explore/explore_screen.dart';
import 'package:abrovia/screens/explore/official_portals_screen.dart';
import 'package:abrovia/screens/ai/ai_counsellor_screen.dart';
import 'package:abrovia/screens/profile/document_vault_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    NotificationService.checkUpcomingDeadlines();
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const AbroviaLogo(size: 32),
        actions: [
          IconButton(icon: const Icon(Icons.calculate_outlined), tooltip: 'PKR Budget Calculator', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const BudgetCalculatorScreen()))),
          IconButton(icon: const Icon(Icons.folder_outlined),
            tooltip: 'Document Vault',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const DocumentVaultScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Scholarship Alerts',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const NotificationsScreen())),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: user != null ? FirebaseFirestore.instance.collection('students').doc(user.uid).snapshots() : null,
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? {};
            final rawName = (data['name'] as String?)?.trim();
            final name = (rawName != null && rawName.isNotEmpty)
                ? rawName
: (user?.displayName?.trim().isNotEmpty == true ? user!.displayName!.trim() : 'Student');
final degree = (data['degree'] as String?)?.trim() ?? '';
final field = (data['fieldOfStudy'] as String?)?.trim() ?? '';
final cgpa = (data['cgpa'] as String?)?.trim() ?? '';
final ieltsStatus = (data['ieltsStatus'] as String?)?.trim() ?? '';
final english = (data['englishTest'] as String?)?.trim() ?? '';
final countries = data['preferredCountries'] as List?;
final completionPct = AiMatchingService.computeProfileCompletion(data);
final displayEnglish = english.isNotEmpty ? english : (ieltsStatus.isNotEmpty ? ieltsStatus : 'Not Uploaded');
final academicParts = [];
if (degree.isNotEmpty) academicParts.add(degree);
if (field.isNotEmpty) academicParts.add(field);
academicParts.add('CGPA: ${cgpa.isNotEmpty ? cgpa : 'Not Set'}');
academicParts.add('IELTS: $displayEnglish');
final scoredUnis = MockData.universities.map((u) {
final eval = AiMatchingService.evaluateUniversity(
u,
cgpaStr: cgpa,
englishStr: english,
ieltsStatus: ieltsStatus,
degreeStr: degree,
fieldStr: field,
preferredCountries: countries,
);
return {'uni': u, 'eval': eval};
}).toList();
scoredUnis.sort((a, b) => (b['eval'] as MatchEvaluation).matchPercent.compareTo((a['eval'] as MatchEvaluation).matchPercent));
final matchedCount = scoredUnis.where((item) => (item['eval'] as MatchEvaluation).matchPercent >= 50).length;
return SingleChildScrollView(
padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Assalamualaikum $name', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
const SizedBox(height: 3),
Text(academicParts.join(' | '), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
const SizedBox(height: 14),
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
gradient: const LinearGradient(colors: [AppColors.darkNavy, AppColors.primaryBlue], begin: Alignment.topLeft, end: Alignment.bottomRight),
borderRadius: BorderRadius.circular(18),
),
child: Row(
children: [
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('Profile Completion & AI Match', style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 12, fontWeight: FontWeight.w600)),
const SizedBox(height: 4),
Text(
matchedCount > 0 ? '$matchedCount Matched Universities' : 'Complete profile for AI matches',
style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800),
),
const SizedBox(height: 10),
SizedBox(
height: 34,
child: ElevatedButton(
onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ProfileSetupScreen())),
style: ElevatedButton.styleFrom(
backgroundColor: Colors.white,
foregroundColor: AppColors.primaryBlue,
minimumSize: const Size(125, 34),
padding: const EdgeInsets.symmetric(horizontal: 12),
),
child: const Text('Update Profile', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
),
),
],
),
),
const SizedBox(width: 12),
Container(
width: 68,
height: 68,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: Colors.white.withValues(alpha: 0.14),
border: Border.all(color: Colors.white, width: 3),
),
alignment: Alignment.center,
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Text('$completionPct%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
const Text('Profile', style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 9.5, fontWeight: FontWeight.w600)),
],
),
),
],
),
),
const SizedBox(height: 18),
const SectionHeader(title: 'Quick Services'),
const SizedBox(height: 10),
Row(
children: [
_quickTile(context, Icons.public_rounded, 'Official\nScholarships', () => Navigator.push(context, MaterialPageRoute(builder: (c) => const OfficialPortalsScreen(initialFilter: 1)))),
const SizedBox(width: 10),
_quickTile(context, Icons.verified_user_outlined, 'Visa & HEC\nAttestation', () => Navigator.push(context, MaterialPageRoute(builder: (c) => const OfficialPortalsScreen(initialFilter: 2)))),
const SizedBox(width: 10),
_quickTile(context, Icons.support_agent_rounded, 'AI Study\nGuide', () => Navigator.push(context, MaterialPageRoute(builder: (c) => const AiCounsellorScreen()))),
],
),
const SizedBox(height: 18),
SectionHeader(
title: 'Study Destinations',
),
const SizedBox(height: 10),
SizedBox(
height: 98,
child: ListView.separated(
scrollDirection: Axis.horizontal,
itemCount: MockData.destinations.length,
separatorBuilder: (c, i) => const SizedBox(width: 10),
itemBuilder: (c, i) {
final item = MockData.destinations[i];
final countryName = item['name']!;
final count = MockData.universities.where((u) => u.country.toLowerCase() == countryName.toLowerCase()).length;
return GestureDetector(
onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ExploreScreen())),
child: Container(
width: 112,
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight)),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
CircleAvatar(
radius: 12,
backgroundColor: AppColors.softBlueBg,
child: Text(item['flag']!, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.primaryBlue)),
),
Container(
padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
decoration: BoxDecoration(color: AppColors.softBlueBg, borderRadius: BorderRadius.circular(8)),
child: Text(item['tag']!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
),
],
),
Text(countryName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
Text(count > 0 ? '$count Listed' : 'Visa Guide', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
],
),
),
);
},
),
),
const SizedBox(height: 18),
SectionHeader(
title: 'Recommended Universities',
),
const SizedBox(height: 10),
...scoredUnis.take(3).map((entry) {
final uni = entry['uni'] as UniversityModel;
final eval = entry['eval'] as MatchEvaluation;
return GestureDetector(
onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => UniversityDetailScreen(university: uni))),
child: Container(
margin: const EdgeInsets.only(bottom: 10),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight)),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Text(uni.flag, style: const TextStyle(fontSize: 26)),
const SizedBox(width: 10),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(uni.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
Text('${uni.city}, ${uni.country} | QS #${uni.qsRank}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
],
),
),
MatchBadge(percent: eval.matchPercent),
],
),
const SizedBox(height: 8),
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(
eval.eligibilityStatus,
style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: eval.eligibilityStatus == 'Eligible' ? AppColors.accentGreen : AppColors.primaryBlue),
),
Text('Min CGPA ${uni.minCgpa} | IELTS ${uni.minIelts}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
],
),
],
),
),
);
}),
],
),
);
},
),
),
);
}
Widget _quickTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
return Expanded(
child: InkWell(
onTap: onTap,
borderRadius: BorderRadius.circular(14),
child: Container(
padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight)),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
CircleAvatar(radius: 18, backgroundColor: AppColors.softBlueBg, child: Icon(icon, size: 19, color: AppColors.primaryBlue)),
const SizedBox(height: 8),
Text(title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, height: 1.2, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
],
),
),
),
);
}
}
class NotificationsScreen extends StatefulWidget {
const NotificationsScreen({super.key});
@override
State createState() => _NotificationsScreenState();
}
class _NotificationsScreenState extends State {
@override
Widget build(BuildContext context) {
final items = NotificationService.appAlerts;
return Scaffold(
appBar: AppBar(
title: const Text('Scholarship Alerts'),
actions: [
IconButton(
icon: const Icon(Icons.refresh_rounded),
tooltip: 'Check Deadlines',
onPressed: () async {
await NotificationService.checkUpcomingDeadlines(forceNotify: true);
if (mounted) setState(() {});
},
),
],
),
body: ListView.separated(
padding: const EdgeInsets.all(16),
itemCount: items.length,
separatorBuilder: (c, i) => const SizedBox(height: 10),
itemBuilder: (c, i) {
final item = items[i];
return Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderLight)),
child: Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const CircleAvatar(radius: 18, backgroundColor: AppColors.softBlueBg, child: Icon(Icons.campaign_rounded, size: 19, color: AppColors.primaryBlue)),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(item['title']!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
const SizedBox(height: 4),
Text(item['body']!, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
const SizedBox(height: 5),
Text(item['time']!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
],
),
),
],
),
);
},
),
);
}
}




