import 'package:flutter/material.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/data/official_sources_data.dart';
import 'package:abrovia/services/firebase_service.dart';
import 'package:abrovia/widgets/abrovia_widgets.dart';
import 'package:abrovia/screens/explore/detail_screens.dart';
import 'package:abrovia/screens/explore/official_scholarships_screen.dart';
import 'package:abrovia/screens/explore/visa_hec_guide_screen.dart';
import 'package:abrovia/screens/profile/document_vault_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
const HomeDashboardScreen({super.key});

@override
Widget build(BuildContext context) {
final profile = FirebaseService.activeProfile;
final firstName = profile.name.split(' ').first;

return Scaffold(
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
const AbroviaLogo(size: 36),
Row(
children: [
IconButton(
onPressed: () => Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const DocumentVaultScreen()),
),
icon: const Icon(Icons.folder_shared_outlined,
color: AppColors.textPrimary),
tooltip: 'Document Vault',
),
IconButton(
onPressed: () => Navigator.push(
context,
MaterialPageRoute(
builder: (_) => const NotificationsScreen()),
),
icon: const Badge(
smallSize: 8,
child: Icon(Icons.notifications_none_rounded,
color: AppColors.textPrimary),
),
),
],
),
],
),
const SizedBox(height: 14),

// Personalized Student Banner Card
Container(
width:
