import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:abrovia/core/theme/app_theme.dart';
import 'package:abrovia/data/mock_data.dart';
import 'package:abrovia/services/ai_matching_service.dart';
import 'package:abrovia/widgets/abrovia_widgets.dart';
import 'package:abrovia/screens/explore/detail_screens.dart';
import 'package:abrovia/screens/explore/official_portals_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _tab = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI University & Grant Match'),
        actions: [
          IconButton(
            icon: const Icon(Icons.public_rounded),
            tooltip: 'Official Websites',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const OfficialPortalsScreen(initialFilter: 1)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: user != null
              ? FirebaseFirestore.instance
                  .collection('students')
                  .doc(user.uid)
                  .snapshots()
              : null,
          builder: (context, snapshot) {
            final p = snapshot.data?.data() ?? {};
            final cgpa = p['cgpa'] as String?;
            final english = p['englishTest'] as String?;
            final countries = p['preferredCountries'] as List<dynamic>?;

            final filteredUnis = MockData.universities
                .where((u) =>
                    u.name.toLowerCase().contains(_query.toLowerCase()) ||
                    u.country.toLowerCase().contains(_query.toLowerCase()) ||
                    u.topProgram.toLowerCase().contains(_query.toLowerCase()))
                .toList();

            final filteredSch = MockData.scholarships
                .where((s) =>
                    s.title.toLowerCase().contains(_query.toLowerCase()) ||
                    s.country.toLowerCase().contains(_query.toLowerCase()))
                .toList();

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Column(
                children: [
                  TextField(
                    onChanged: (val) => setState(() => _query = val),
                    decoration: const InputDecoration(
                      hintText: 'Search university, country, or scholarship...',
                      prefixIcon: Icon(Icons.search_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _segmentButton('Universities (${filteredUnis.length})', 0),
                      const SizedBox(width: 10),
                      _segmentButton('Scholarships (${filteredSch.length})', 1),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _tab == 0
                        ? ListView.separated(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: filteredUnis.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final uni = filteredUnis[i];
                              final liveScore = AiMatchingService.scoreUniversity(
                                uni,
                                cgpaStr: cgpa,
                                englishStr: english,
                                preferredCountries: countries,
                              );
                              return GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        UniversityDetailScreen(university: uni),
                                  ),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border:
                                        Border.all(color: AppColors.borderLight),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(uni.flag,
                                              style:
                                                  const TextStyle(fontSize: 22)),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(uni.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w700)),
                                                Text(
                                                    '${uni.city}, ${uni.country} • QS #${uni.qsRank}',
                                                    style: const TextStyle(
                                                        fontSize: 12,
                                                        color: AppColors
                                                            .textSecondary)),
                                              ],
                                            ),
                                          ),
                                          MatchBadge(percent: liveScore),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(uni.topProgram,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.primaryBlue)),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(uni.pkrEquivalent,
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: filteredSch.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final sch = filteredSch[i];
                              final liveScore =
                                  AiMatchingService.scoreScholarship(
                                sch,
                                cgpaStr: cgpa,
                                englishStr: english,
                                preferredCountries: countries,
                              );
                              return GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ScholarshipDetailScreen(
                                        scholarship: sch),
                                  ),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border:
                                        Border.all(color: AppColors.borderLight),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(sch.flag,
                                              style:
                                                  const TextStyle(fontSize: 22)),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(sch.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight:
                                                        FontWeight.w700)),
                                          ),
                                          MatchBadge(percent: liveScore),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${sch.fundingType} • ${sch.monthlyStipend}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.primaryBlue,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 4),
                                      Text('Deadline: ${sch.deadline}',
                                          style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                              );
                            },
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

  Widget _segmentButton(String label, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: active ? AppColors.primaryBlue : AppColors.borderLight),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
