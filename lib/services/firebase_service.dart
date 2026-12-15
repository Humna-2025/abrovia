import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class StudentProfileData {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String degree;
  final String fieldOfStudy;
  final String cgpa;
  final String ieltsOverall;
  final String ieltsBreakdown;
  final String budget;
  final List<String> preferredCountries;
  final bool onboardingCompleted;
  final bool isGuest;

  const StudentProfileData({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.degree = "Bachelor's (BS)",
    this.fieldOfStudy = 'Computer Science',
    this.cgpa = '3.50',
    this.ieltsOverall = '6.5',
    this.ieltsBreakdown = 'L:6.5 R:6.5 W:6.0 S:6.5',
    this.budget = 'PKR 2.5M / yr',
    this.preferredCountries = const ['Germany', 'UK'],
    this.onboardingCompleted = false,
    this.isGuest = false,
  });

  factory StudentProfileData.guest() {
    return const StudentProfileData(
      uid: 'guest_demo',
      name: 'Guest Student',
      email: 'guest@abrovia.app',
      degree: "Master's (MS)",
      fieldOfStudy: 'Computer Science / AI',
      cgpa: '3.60',
      ieltsOverall: '7.0',
      ieltsBreakdown: 'L:7.0 R:7.0 W:6.5 S:7.0',
      budget: 'PKR 2.5M / yr',
      preferredCountries: ['Germany', 'UK', 'China'],
      onboardingCompleted: true,
      isGuest: true,
    );
  }

  factory StudentProfileData.fromMap(Map<String, dynamic> map, User? user) {
    return StudentProfileData(
      uid: map['uid'] ?? user?.uid ?? '',
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? map['name']
          : (user?.displayName ?? 'Student'),
      email: map['email'] ?? user?.email ?? '',
      photoUrl: map['photoUrl'] ?? user?.photoURL ?? '',
      degree: map['degree'] ?? "Bachelor's (BS)",
      fieldOfStudy: map['fieldOfStudy'] ?? 'Computer Science',
      cgpa: map['cgpa'] ?? '',
      ieltsOverall: map['ieltsOverall'] ?? '6.5',
      ieltsBreakdown: map['ieltsBreakdown'] ?? '',
      budget: map['budget'] ?? 'PKR 2.5M / yr',
      preferredCountries: List<String>.from(map['preferredCountries'] ?? ['Germany']),
      onboardingCompleted: map['onboardingCompleted'] == true,
      isGuest: false,
    );
  }
}

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static bool _googleInitialized = false;

  static StudentProfileData activeProfile = StudentProfileData.guest();

  static User? get currentUser => _auth.currentUser;

  static Future<StudentProfileData> loadCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      activeProfile = StudentProfileData.guest();
      return activeProfile;
    }

    final doc = await _db.collection('students').doc(user.uid).get();
    if (doc.exists && doc.data() != null) {
      activeProfile = StudentProfileData.fromMap(doc.data()!, user);
    } else {
      activeProfile = StudentProfileData(
        uid: user.uid,
        name: user.displayName ?? 'Student',
        email: user.email ?? '',
        photoUrl: user.photoURL ?? '',
        onboardingCompleted: false,
      );
      await _saveBaseUser(user, activeProfile.name);
    }
    return activeProfile;
  }

  static Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await cred.user?.updateDisplayName(name.trim());
    await _saveBaseUser(cred.user!, name.trim());
    await loadCurrentUserProfile();
    return false; // Needs onboarding
  }

  static Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    final profile = await loadCurrentUserProfile();
    return profile.onboardingCompleted;
  }

  static Future<bool?> signInWithGoogle() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }

    final GoogleSignInAccount googleUser =
    await GoogleSignIn.instance.authenticate();

    final String? idToken = googleUser.authentication.idToken;
    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user;
    if (user == null) return null;

    await _saveBaseUser(user, user.displayName ?? googleUser.displayName ?? 'Student');
    final profile = await loadCurrentUserProfile();
    return profile.onboardingCompleted;
  }

  static void enterGuestMode() {
    activeProfile = StudentProfileData.guest();
  }

  static Future<void> _saveBaseUser(User user, String name) async {
    await _db.collection('students').doc(user.uid).set({
      'uid': user.uid,
      'name': name,
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> saveAcademicProfile({
    required String fullName,
    required String degree,
    required String fieldOfStudy,
    required String cgpa,
    required String ieltsOverall,
    required String ieltsBreakdown,
    required String budget,
    required List<String> countries,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      activeProfile = StudentProfileData(
        uid: 'guest_demo',
        name: fullName.trim().isEmpty ? 'Guest Student' : fullName.trim(),
        email: 'guest@abrovia.app',
        degree: degree,
        fieldOfStudy: fieldOfStudy.trim(),
        cgpa: cgpa.trim(),
        ieltsOverall: ieltsOverall,
        ieltsBreakdown: ieltsBreakdown.trim(),
        budget: budget.trim(),
        preferredCountries: countries,
        onboardingCompleted: true,
        isGuest: true,
      );
      return;
    }

    if (fullName.trim().isNotEmpty && fullName.trim() != user.displayName) {
      await user.updateDisplayName(fullName.trim());
    }

    await _db.collection('students').doc(user.uid).set({
      'uid': user.uid,
      'name': fullName.trim().isEmpty ? (user.displayName ?? 'Student') : fullName.trim(),
      'email': user.email ?? '',
      'degree': degree,
      'fieldOfStudy': fieldOfStudy.trim(),
      'cgpa': cgpa.trim(),
      'ieltsOverall': ieltsOverall,
      'ieltsBreakdown': ieltsBreakdown.trim(),
      'budget': budget.trim(),
      'preferredCountries': countries,
      'onboardingCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await loadCurrentUserProfile();
  }

  static Future<void> signOut() async {
    if (_googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
    activeProfile = StudentProfileData.guest();
  }
}
