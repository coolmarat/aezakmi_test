import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_model.dart';
import '../constants/app_strings.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  bool get isLoggedIn => currentUser != null;

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception(AppStrings.unknownError);
      }

      final userModel = UserModel(
        uid: credential.user!.uid,
        email: email.trim(),
        name: name.trim(),
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(userModel.toFirestore());

      await credential.user!.updateDisplayName(name.trim());

      return userModel;
    } on FirebaseException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<User> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception(AppStrings.unknownError);
      }

      return credential.user!;
    } on FirebaseException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String get currentUserName {
    return currentUser?.displayName ??
        currentUser?.email?.split('@').first ??
        'User';
  }

  Exception _handleAuthException(FirebaseException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception(AppStrings.userNotFound);
      case 'wrong-password':
        return Exception(AppStrings.wrongPassword);
      case 'email-already-in-use':
        return Exception(AppStrings.emailAlreadyInUse);
      case 'weak-password':
        return Exception(AppStrings.weakPassword);
      case 'invalid-email':
        return Exception(AppStrings.emailInvalid);
      case 'network-request-failed':
        return Exception(AppStrings.networkError);
      default:
        return Exception(e.message ?? AppStrings.unknownError);
    }
  }
}
