import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static bool _googleInitialized = false;

  static User? get currentUser => _auth.currentUser;

  static Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await cred.user?.updateDisplayName(name.trim());
    await _saveUserToFirestore(cred.user!, name.trim());
    return cred;
  }

  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  static Future<UserCredential?> signInWithGoogle() async {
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
    if (cred.user != null) {
      await _saveUserToFirestore(
        cred.user!,
        cred.user!.displayName ?? 'Student',
      );
    }
    return cred;
  }

  static Future<void> _saveUserToFirestore(User user, String name) async {
    await _db.collection('students').doc(user.uid).set({
      'uid': user.uid,
      'name': name,
      'email': user.email ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> saveAcademicProfile({
    required String degree,
    required String fieldOfStudy,
    required String cgpa,
    required String englishTest,
    required List<String> countries,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _db.collection('students').doc(uid).set({
      'degree': degree,
      'fieldOfStudy': fieldOfStudy.trim(),
      'cgpa': cgpa.trim(),
      'englishTest': englishTest,
      'preferredCountries': countries,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> signOut() async {
    if (_googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }
}
