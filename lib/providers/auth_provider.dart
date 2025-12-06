import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  // Initialiser - écouter les changements d'auth
  void initialize() {
    _authService.authStateChanges
        .listen((firebase_auth.User? firebaseUser) async {
      if (firebaseUser != null) {
        _currentUser = await _authService.getUserData(firebaseUser.uid);
      } else {
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  // Inscription
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required UserType userType,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      _currentUser = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        userType: userType,
      );

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Connexion

  Future<void> signIn(String email, String password) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      _currentUser = await _authService.signIn(
        email: email,
        password: password,
      );

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // Mettre à jour le profil
  Future<void> updateProfile({String? fullName, String? phone}) async {
    if (_currentUser == null) return;

    try {
      _setLoading(true);
      await _authService.updateProfile(
        uid: _currentUser!.id,
        fullName: fullName,
        phone: phone,
      );

      // Recharger les données
      _currentUser = await _authService.getUserData(_currentUser!.id);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Réinitialiser mot de passe
  Future<void> resetPassword(String email) async {
    try {
      _setLoading(true);
      await _authService.resetPassword(email);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
