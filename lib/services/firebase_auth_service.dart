import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required UserType userType,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userModel = UserModel(
        id: credential.user!.uid,
        fullName: fullName,
        email: email,
        phone: phone,
        userType: userType,
        createdAt: DateTime.now(),
        isVerified: false,
      );

      await _firestore.collection('users').doc(userModel.id).set({
        'fullName': userModel.fullName,
        'email': userModel.email,
        'phone': userModel.phone,
        'userType': userModel.userType.toString(),
        'createdAt': Timestamp.fromDate(userModel.createdAt),
        'isVerified': userModel.isVerified,
      });

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final doc =
          await _firestore.collection('users').doc(credential.user!.uid).get();

      if (!doc.exists) {
        throw Exception('Utilisateur non trouvé');
      }

      final data = doc.data();
      if (data == null) {
        throw Exception('Données utilisateur introuvables');
      }

      return UserModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) return null;

      final data = doc.data();
      if (data == null) return null;

      return UserModel.fromFirestore(doc);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile({
    required String uid,
    String? fullName,
    String? phone,
  }) async {
    final updates = <String, dynamic>{};

    if (fullName != null) updates['fullName'] = fullName;
    if (phone != null) updates['phone'] = phone;

    if (updates.isNotEmpty) {
      await _firestore.collection('users').doc(uid).update(updates);
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé';
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'invalid-email':
        return 'Email invalide';
      case 'operation-not-allowed':
        return 'Opération non autorisée';
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      default:
        return 'Erreur: ${e.message}';
    }
  }
}
