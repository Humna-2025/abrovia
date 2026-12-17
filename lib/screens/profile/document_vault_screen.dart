import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/services/ocr_service.dart';
class DocumentVaultScreen extends StatefulWidget {
const DocumentVaultScreen({super.key});
@override
State createState() => _DocumentVaultScreenState();
}
class _DocumentVaultScreenState extends State {
bool _scanning = false;
Future _confirmOverwrite(String fieldLabel, String oldVal, String newVal) async {
final res = await showDialog(
context: context,
builder: (ctx) => AlertDialog(
title: Text('Update $fieldLabel?'),
content: Text(
'Your profile currently has $fieldLabel: $oldVal.\n'
'ML Kit OCR extracted $fieldLabel: $newVal from your document.\n\n'
'Do you want to update your profile to $newVal?',
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx, false),
child: const Text('Keep Existing'),
),
ElevatedButton(
onPressed: () => Navigator.pop(ctx, true),
child: const Text('Update to Extracted'),
),
],
),
);
return res == true;
}
Future _scanDocument(bool fromCamera) async {
final user = FirebaseAuth.instance.currentUser;
if (user == null) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Please sign in with an account to upload and verify documents.'),
backgroundColor: AppColors.accentRed,
),
);
return;
}
setState(() => _scanning = true);
try {
final result = await OcrService.pickAndScan(fromCamera: fromCamera);
if (result == null || !mounted) return;
final studentRef =
FirebaseFirestore.instance.collection('students').doc(user.uid);
final snap = await studentRef.get();
final existing = snap.data() ?? {};
final profileUpdates = <String, dynamic>{
'uid': user.uid,
'updatedAt': FieldValue.serverTimestamp(),
};
String? syncedCgpa;
if (result.detectedCgpa != null && result.detectedCgpa!.isNotEmpty) {
final oldCgpa = (existing['cgpa'] as String?)?.trim() ?? '';
if (oldCgpa.isNotEmpty && oldCgpa != result.detectedCgpa) {
final accept = await _confirmOverwrite('CGPA', oldCgpa, result.detectedCgpa!);
if (accept) {
profileUpdates['cgpa'] = result.detectedCgpa;
syncedCgpa = result.detectedCgpa;
} else {
syncedCgpa = oldCgpa;
}
} else {
profileUpdates['cgpa'] = result.detectedCgpa;
syncedCgpa = result.detectedCgpa;
}
}
String? syncedIelts;
if (result.detectedIelts != null && result.detectedIelts!.isNotEmpty) {
final newIelts = 'IELTS ${result.detectedIelts}';
final oldIelts = (existing['englishTest'] as String?)?.trim() ?? '';
final hasOldScore = oldIelts.startsWith('IELTS ') &&
oldIelts != 'IELTS Not Taken Yet';
if (hasOldScore && oldIelts != newIelts) {
final accept = await _confirmOverwrite('IELTS Score', oldIelts, newIelts);
if (accept) {
profileUpdates['ieltsStatus'] = 'IELTS Completed';
profileUpdates['englishTest'] = newIelts;
syncedIelts = newIelts;
} else {
syncedIelts = oldIelts;
}
} else {
profileUpdates['ieltsStatus'] = 'IELTS Completed';
profileUpdates['englishTest'] = newIelts;
syncedIelts = newIelts;
}
}
await studentRef.set(profileUpdates, SetOptions(merge: true));
await studentRef.collection('documents').add({
'uid': user.uid,
'documentType': result.documentType,
'extractedCgpa': result.detectedCgpa ?? '',
'syncedCgpa': syncedCgpa ?? (existing['cgpa'] ?? ''),
'extractedIelts': result.detectedIelts ?? '',
'syncedIelts': syncedIelts ?? '',
'status': 'Verified',
'rawSnippet': result.rawText.length > 200
? '${result.rawText.substring(0, 200)}...'
: result.rawText,
'uploadedAt': FieldValue.serverTimestamp(),
});
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('ML Kit OCR verified: ${result.documentType}'),
backgroundColor: AppColors.accentGreen,
),
);
} catch (e) {
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Scan error: $e'),
backgroundColor: AppColors.accentRed,
),
);
} finally {
if (mounted) setState(() => _scanning = false);
}
}
void _showSourceSheet() {
showModalBottomSheet(
context: context,
shape: const RoundedRectangleBorder(
borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
),
builder: (ctx) => SafeArea(
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
const Text(
'Scan Document with ML Kit OCR',
style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
),
const SizedBox(height: 12),
ListTile(
leading: const CircleAvatar(
backgroundColor: AppColors.softBlueBg,
child: Icon(Icons.camera_alt_rounded,
color: AppColors.primaryBlue),
),
title: const Text('Capture with Camera',
style: TextStyle(fontWeight: FontWeight.w700)),
subtitle: const Text('Take a photo of transcript or IELTS TRF'),
onTap: () {
Navigator.pop(ctx);
_scanDocument(true);
},
),
ListTile(
leading: const CircleAvatar(
backgroundColor: AppColors.softBlueBg,
child: Icon(Icons.photo_library_rounded,
color: AppColors.primaryBlue),
),
title: const Text('Choose from Gallery',
style: TextStyle(fontWeight: FontWeight.w700)),
subtitle: const Text('Select an existing document image'),
onTap: () {
Navigator.pop(ctx);
_scanDocument(false);
},
),
],
),
),
),
);
}
@override
Widget build(BuildContext context) {
final user = FirebaseAuth.instance.currentUser;
return Scaffold(
appBar: AppBar(title: const Text('ML Kit OCR Document Vault')),
body: SafeArea(
child: user == null
? const Center(
child: Padding(
padding: EdgeInsets.all(24),
child: Text(
'Sign in with an account to upload and verify your academic documents.',
textAlign: TextAlign.center,
),
),
)
: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
stream: FirebaseFirestore.instance
.collection('students')
.doc(user.uid)
.collection('documents')
.orderBy('uploadedAt', descending: true)
.snapshots(),
builder: (context, snapshot) {
final docs = snapshot.data?.docs ?? [];
return ListView(
padding: const EdgeInsets.all(16),
children: [
Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: AppColors.softBlueBg,
borderRadius: BorderRadius.circular(14),
),
child: const Row(
children: [
Icon(Icons.document_scanner_rounded,
color: AppColors.primaryBlue),
SizedBox(width: 10),
Expanded(
child: Text(
'Upload your transcript or IELTS certificate. Extracted CGPA and band scores sync directly to your profile.',
style: TextStyle(
fontSize: 12.5, color: AppColors.darkNavy),
),
),
],
),
),
const SizedBox(height: 16),
if (snapshot.connectionState == ConnectionState.waiting)
const Padding(
padding: EdgeInsets.symmetric(vertical: 24),
child: Center(child: CircularProgressIndicator()),
)
else if (docs.isEmpty)
Container(
padding: const EdgeInsets.all(20),
margin: const EdgeInsets.only(bottom: 14),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: AppColors.borderLight),
),
child: const Column(
children: [
Icon(Icons.folder_open_rounded,
size: 40, color: AppColors.textSecondary),
SizedBox(height: 8),
Text(
'No Documents Uploaded Yet',
style: TextStyle(
fontSize: 14, fontWeight: FontWeight.w700),
),
SizedBox(height: 4),
Text(
'Scan your university transcript or IELTS TRF below to extract and verify your academic records.',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 12,
color: AppColors.textSecondary),
),
],
),
)
else
...docs.map((docSnap) {
final d = docSnap.data();
final docType =
(d['documentType'] as String?) ?? 'Document';
final extCgpa = (d['extractedCgpa'] as String?) ?? '';
final extIelts =
(d['extractedIelts'] as String?) ?? '';
final snippet = (d['rawSnippet'] as String?) ?? '';
return Container(
margin: const EdgeInsets.only(bottom: 12),
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: AppColors.softGreenBg,
borderRadius: BorderRadius.circular(14),
border: Border.all(color: AppColors.accentGreen),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
const Icon(Icons.verified_rounded,
color: AppColors.accentGreen, size: 20),
const SizedBox(width: 8),
Expanded(
child: Text(
docType,
style: const TextStyle(
fontSize: 14,
fontWeight: FontWeight.w800,
color: Color(0xFF065F46)),
),
),
const Text(
'Verified',
style: TextStyle(
fontSize: 11.5,
fontWeight: FontWeight.w700,
color: Color(0xFF065F46)),
),
],
),
if (extCgpa.isNotEmpty) ...[
const SizedBox(height: 6),
Text('Extracted CGPA: $extCgpa',
style: const TextStyle(
fontSize: 12.5,
fontWeight: FontWeight.w700)),
],
if (extIelts.isNotEmpty) ...[
const SizedBox(height: 4),
Text('Extracted IELTS Band: $extIelts',
style: const TextStyle(
fontSize: 12.5,
fontWeight: FontWeight.w700)),
],
if (snippet.isNotEmpty) ...[
const SizedBox(height: 6),
Text(
snippet,
style: const TextStyle(
fontSize: 11.5,
color: AppColors.textPrimary),
),
],
],
),
);
}),
const SizedBox(height: 8),
ElevatedButton.icon(
onPressed: _scanning ? null : _showSourceSheet,
icon: const Icon(Icons.document_scanner_rounded,
size: 18),
label: Text(_scanning
? 'Scanning with ML Kit...'
: 'Scan Transcript / IELTS with AI OCR'),
),
],
);
},
),
),
);
}
}
