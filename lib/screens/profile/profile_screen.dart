import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_data.dart';
import '../auth/login_signup_screen.dart';
import 'document_vault_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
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
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primaryBlue,
                      child: Text('AT',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18)),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(MockData.studentName,
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                          Text(MockData.studentCity,
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary)),
                          SizedBox(height: 4),
                          Text('CGPA: ${MockData.cgpa} • ${MockData.ieltsScore}',
                              style: TextStyle(
                                  fontSize: 12,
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
                context,
                Icons.folder_shared_outlined,
                'OCR Document Vault',
                'Transcripts, IELTS TRF, Passport',
                    () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const DocumentVaultScreen()),
                ),
              ),
              _menuTile(
                context,
                Icons.school_outlined,
                'Target Program & Budget',
                '${MockData.targetDegree} • ${MockData.budgetRange}',
                    () {},
              ),
              _menuTile(
                context,
                Icons.logout_rounded,
                'Sign Out',
                'Return to login screen',
                    () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const LoginSignupScreen()),
                      (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.softBlueBg,
          child: Icon(icon, color: AppColors.primaryBlue, size: 20),
        ),
        title: Text(title,
            style:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

