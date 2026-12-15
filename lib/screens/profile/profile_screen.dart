import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/services/firebase_service.dart';
import 'package:abrovia/screens/auth/login_signup_screen.dart';
import 'package:abrovia/screens/auth/profile_setup_screen.dart';
import 'package:abrovia/screens/explore/official_portals_screen.dart';
import 'package:abrovia/screens/profile/document_vault_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Profile & Settings')),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: user != null
              ? FirebaseFirestore.instance
                  .collection('students')
                  .doc(user.uid)
                  .snapshots()
              : null,
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? {};
            final name = (data['name'] as String?)?.isNotEmpty == true
                ? data['name'] as String
                : (user?.displayName?.isNotEmpty == true
                    ? user!.displayName!
                    : 'Guest Student');
            final email = user?.email ?? 'Guest Session';
            final degree = (data['degree'] as String?) ?? "Master's (MS)";
            final field =
                (data['fieldOfStudy'] as String?) ?? 'Computer Science';
            final cgpa = (data['cgpa'] as String?) ?? '3.60';
            final english = (data['englishTest'] as String?) ?? 'IELTS 6.5';
            final initials = name
                .trim()
                .split(' ')
                .where((e) => e.isNotEmpty)
                .take(2)
                .map((e) => e[0].toUpperCase())
                .join();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primaryBlue,
                          child: Text(
                            initials.isEmpty ? 'ST' : initials,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800)),
                              Text(email,
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text('$degree ($field) • CGPA $cgpa • $english',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.primaryBlue,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _menuTile(
                    Icons.edit_note_rounded,
                    'Edit Academic Profile & IELTS',
                    'Update BS/MS degree, CGPA, and countries',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileSetupScreen()),
                    ),
                  ),
                  _menuTile(
                    Icons.public_rounded,
                    'Official Scholarship Websites',
                    'DAAD, HEC, Erasmus, CSC, Türkiye, Chevening',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const OfficialPortalsScreen(initialFilter: 1)),
                    ),
                  ),
                  _menuTile(
                    Icons.verified_user_outlined,
                    'Visa & HEC Attestation Portals',
                    'HEC e-Services, MOFA Apostille, German & UK Visas',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const OfficialPortalsScreen(initialFilter: 2)),
                    ),
                  ),
                  _menuTile(
                    Icons.folder_shared_outlined,
                    'Document Vault',
                    'Transcripts, IELTS TRF, Passport checklist',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DocumentVaultScreen()),
                    ),
                  ),
                  _menuTile(
                    Icons.logout_rounded,
                    'Logout',
                    'Sign out of your Firebase account',
                    () async {
                      await FirebaseService.signOut();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginSignupScreen()),
                        (route) => false,
                      );
                    },
                    isDestructive: true,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDestructive
              ? AppColors.accentRed.withValues(alpha: 0.12)
              : AppColors.softBlueBg,
          child: Icon(icon,
              color: isDestructive ? AppColors.accentRed : AppColors.primaryBlue,
              size: 20),
        ),
        title: Text(title,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDestructive
                    ? AppColors.accentRed
                    : AppColors.textPrimary)),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
