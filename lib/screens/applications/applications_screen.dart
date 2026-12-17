import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/screens/explore/explore_screen.dart';
class ApplicationsScreen extends StatelessWidget {
const ApplicationsScreen({super.key});
static const List<Map<String, dynamic>> _stages = [
{
'status': 'Draft',
'progress': 0.25,
'nextStep': 'Upload HEC-attested transcript & IELTS proof',
},
{
'status': 'Docs Review',
'progress': 0.55,
'nextStep': 'Complete MOFA Apostille & SOP review',
},
{
'status': 'Submitted',
'progress': 0.85,
'nextStep': 'Awaiting university admission decision',
},
{
'status': 'Offer Received',
'progress': 1.0,
'nextStep': 'Proceed to Blocked Account & Embassy Visa',
},
];
Future _updateStage(
DocumentReference<Map<String, dynamic>> docRef, Map<String, dynamic> stage) async {
await docRef.update({
'status': stage['status'],
'progress': stage['progress'],
'nextStep': stage['nextStep'],
});
}
@override
Widget build(BuildContext context) {
final user = FirebaseAuth.instance.currentUser;
return Scaffold(
appBar: AppBar(title: const Text('Application Tracker')),
body: SafeArea(
child: user == null
? const Center(
child: Padding(
padding: EdgeInsets.all(24),
child: Text(
'Sign in with an account to save and track your university applications.',
textAlign: TextAlign.center,
),
),
)
: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
stream: FirebaseFirestore.instance
.collection('students')
.doc(user.uid)
.collection('applications')
.orderBy('createdAt', descending: true)
.snapshots(),
builder: (context, snapshot) {
if (snapshot.connectionState == ConnectionState.waiting) {
return const Center(child: CircularProgressIndicator());
}
final docs = snapshot.data?.docs ?? [];
if (docs.isEmpty) {
return Center(
child: Padding(
padding: const EdgeInsets.all(24),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(Icons.assignment_outlined,
size: 48, color: AppColors.textSecondary),
const SizedBox(height: 12),
const Text(
'No Active Applications Yet',
style: TextStyle(
fontSize: 16, fontWeight: FontWeight.w800),
),
const SizedBox(height: 6),
const Text(
'Open Explore, select a university, and tap Start Application to track your progress here.',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 12.5,
color: AppColors.textSecondary),
),
const SizedBox(height: 16),
ElevatedButton.icon(
onPressed: () => Navigator.push(
context,
MaterialPageRoute(
builder: (c) => const ExploreScreen()),
),
icon: const Icon(Icons.explore_outlined, size: 18),
label: const Text('Browse Universities'),
),
],
),
),
);
}
return ListView.separated(
padding: const EdgeInsets.all(16),
itemCount: docs.length,
separatorBuilder: (c, i) => const SizedBox(height: 12),
itemBuilder: (c, i) {
final doc = docs[i];
final data = doc.data();
final flag = (data['flag'] as String?) ?? '🎓';
final uniName =
(data['universityName'] as String?) ?? 'University';
final program =
(data['programName'] as String?) ?? 'Program';
final status = (data['status'] as String?) ?? 'Draft';
final progress =
((data['progress'] as num?) ?? 0.25).toDouble();
final nextStep = (data['nextStep'] as String?) ??
'Prepare required documents';
final deadline =
(data['deadline'] as String?) ?? 'Upcoming';
final isDone = status == 'Offer Received' || status == 'Submitted';
final badgeColor = isDone
? AppColors.accentGreen
: AppColors.primaryBlue;
return Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: AppColors.borderLight),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Text(flag, style: const TextStyle(fontSize: 22)),
const SizedBox(width: 10),
Expanded(
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Text(uniName,
style: const TextStyle(
fontSize: 14,
fontWeight: FontWeight.w700)),
Text(program,
style: const TextStyle(
fontSize: 12,
color: AppColors.textSecondary)),
],
),
),
Container(
padding: const EdgeInsets.symmetric(
horizontal: 10, vertical: 4),
decoration: BoxDecoration(
color: badgeColor.withValues(alpha: 0.12),
borderRadius: BorderRadius.circular(20),
),
child: Text(status,
style: TextStyle(
fontSize: 11,
fontWeight: FontWeight.w700,
color: badgeColor)),
),
IconButton(
icon: const Icon(Icons.delete_outline_rounded,
size: 20, color: AppColors.accentRed),
tooltip: 'Remove Application',
onPressed: () => doc.reference.delete(),
),
],
),
const SizedBox(height: 10),
ClipRRect(
borderRadius: BorderRadius.circular(8),
child: LinearProgressIndicator(
value: progress,
minHeight: 7,
backgroundColor: AppColors.softBlueBg,
color: badgeColor,
),
),
const SizedBox(height: 8),
Text('Next: $nextStep | Intake: $deadline',
style: const TextStyle(
fontSize: 12,
color: AppColors.textSecondary)),
const SizedBox(height: 10),
SingleChildScrollView(
scrollDirection: Axis.horizontal,
child: Row(
children: _stages.map((stage) {
final selected = status == stage['status'];
return Padding(
padding: const EdgeInsets.only(right: 6),
child: ChoiceChip(
label: Text(stage['status'] as String),
selected: selected,
selectedColor: AppColors.primaryBlue,
labelStyle: TextStyle(
fontSize: 11,
fontWeight: FontWeight.w700,
color: selected
? Colors.white
: AppColors.textPrimary,
),
onSelected: (val) =>
_updateStage(doc.reference, stage),
),
);
}).toList(),
),
),
],
),
);
},
);
},
),
),
);
}
}

