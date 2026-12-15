import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class StudentProfile {
  final String uid;
  final String name;
  final String email;
  final String degree;
  final String fieldOfStudy;
  final String cgpa;
  final String ieltsScore;
  final List<String> preferredCountries;
  final bool onboardingCompleted;
  final bool isGuest;

  const StudentProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.degree,
    required this.fieldOfStudy,
    required this.cgpa,
    required this.ieltsScore,
    required this.preferredCountries,
    required this.onboardingCompleted,
    this.isGuest = false,
  });

  factory StudentProfile.guest() {
    return const StudentProfile(
      uid: 'guest_demo',
      name: 'Guest Student',
      email: 'guest@abrovia.app',
      degree: "Master's (MS)",
      fieldOfStudy: 'Computer Science',
      cgpa: '3.50',
      ieltsScore: 'IELTS 6.5',
      preferredCountries: ['Germany', 'United Kingdom'],
      onboardingCompleted: true,
      isGuest: true,
    );
  }

  factory StudentProfile.fromMap(Map<String, dynamic> data, User user) {
    final rawName = (data['name'] as String?)?.trim();
    final fallbackName = (user.displayName ?? '').trim().isNotEmpty
        ? user.displayName!.trim()
        : (user.email?.split('@').first ?? 'Student');
    return StudentProfile(
      uid: user.uid,
      name: (rawName != null && rawName.isNotEmpty) ? rawName : fallbackName,
      email: (data['email'] as String?) ?? user.email ?? '',
      degree: (data['degree'] as String?) ?? '',
      fieldOfStudy: (data['fieldOfStudy'] as String?) ?? '',
      cgpa: (data['cgpa'] as String?) ?? '',
      ieltsScore: (data['englishTest'] as String?) ?? '',
      preferredCountries: List<String>.from(data['preferredCountries'] ?? const []),
      onboardingCompleted: data['onboardingCompleted'] == true,
      isGuest: false,
    );
  }
}

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static bool _googleInitialized = false;
  static bool isGuestMode = false;

  static User? get currentUser => _auth.currentUser;

  static Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    isGuestMode = false;
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await cred.user?.updateDisplayName(name.trim());
    await _db.collection('students').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'name': name.trim(),
      'email': email.trim(),
      'onboardingCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return cred;
  }

  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    isGuestMode = false;
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  static Future<UserCredential?> signInWithGoogle() async {
    isGuestMode = false;
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }

    final GoogleSignInAccount googleUser =
    await GoogleSignIn.instance.authenticate();

    final String? idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Google Sign-In did not return an ID token. Check SHA-1 in Firebase.',
      );
    }

    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    final user = cred.user;
    if (user != null) {
      final docRef = _db.collection('students').doc(user.uid);
      final snap = await docRef.get();
      final displayName = (googleUser.displayName ?? user.displayName ?? '').trim();
      await docRef.set({
        'uid': user.uid,
        'name': displayName.isNotEmpty ? displayName : (user.email?.split('@').first ?? 'Student'),
        'email': user.email ?? googleUser.email,
        'photoUrl': user.photoURL ?? '',
        if (!snap.exists) 'onboardingCompleted': false,
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return cred;
  }

  static Future<bool> hasCompletedOnboarding() async {
    if (isGuestMode) return true;
    final user = _auth.currentUser;
    if (user == null) return false;
    final snap = await _db.collection('students').doc(user.uid).get();
    if (!snap.exists) return false;
    return snap.data()?['onboardingCompleted'] == true;
  }

  static Future<StudentProfile> getStudentProfile() async {
    if (isGuestMode || _auth.currentUser == null) {
      return StudentProfile.guest();
    }
    final user = _auth.currentUser!;
    final snap = await _db.collection('students').doc(user.uid).get();
    if (!snap.exists || snap.data() == null) {
      return StudentProfile.fromMap({}, user);
    }
    return StudentProfile.fromMap(snap.data()!, user);
  }

  static Stream<StudentProfile> streamStudentProfile() {
    if (isGuestMode || _auth.currentUser == null) {
      return Stream.value(StudentProfile.guest());
    }
    final user = _auth.currentUser!;
    return _db.collection('students').doc(user.uid).snapshots().map((snap) {
      return StudentProfile.fromMap(snap.data() ?? {}, user);
    });
  }

  static Future<void> saveAcademicProfile({
    required String fullName,
    required String degree,
    required String fieldOfStudy,
    required String cgpa,
    required String englishTest,
    required List<String> countries,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    if (fullName.trim().isNotEmpty) {
      await user.updateDisplayName(fullName.trim());
    }
    await _db.collection('students').doc(user.uid).set({
      'uid': user.uid,
      'name': fullName.trim().isNotEmpty
          ? fullName.trim()
          : (user.displayName ?? 'Student'),
      'email': user.email ?? '',
      'degree': degree,
      'fieldOfStudy': fieldOfStudy.trim(),
      'cgpa': cgpa.trim(),
      'englishTest': englishTest,
      'preferredCountries': countries,
      'onboardingCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> signOut() async {
    isGuestMode = false;
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }
}
