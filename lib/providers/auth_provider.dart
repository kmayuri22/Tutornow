import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  bool _isLoading = false;
  StreamSubscription<UserModel?>? _userSubscription;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    _userSubscription?.cancel();
    
    if (firebaseUser == null) {
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    } else {
      _isLoading = true;
      notifyListeners();
      
      // Stream user details from Firestore for live updates (e.g. isVerified status change)
      _userSubscription = _firestoreService.streamUserDetails(firebaseUser.uid).listen((userModel) {
        _currentUser = userModel;
        _isLoading = false;
        notifyListeners();
      });
    }
  }

  // Register
  Future<void> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    _setLoading(true);
    try {
      await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
        role: role,
      );
    } catch (e) {
      _setLoading(false);
      rethrow;
    }
  }

  // Sign in
  Future<void> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.signInWithEmailAndPassword(email, password);
    } catch (e) {
      _setLoading(false);
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    _userSubscription?.cancel();
    await _authService.signOut();
    _currentUser = null;
    _setLoading(false);
  }

  // Toggle tutor availability
  Future<void> toggleAvailability(bool available) async {
    if (_currentUser != null && _currentUser!.role == UserRole.tutor) {
      UserModel updated = _currentUser!.copyWith(isAvailable: available);
      await _firestoreService.updateUserProfile(updated);
    }
  }

  // Update tutor verification document URL
  Future<void> uploadVerificationDocs(String docsUrl) async {
    if (_currentUser != null && _currentUser!.role == UserRole.tutor) {
      UserModel updated = _currentUser!.copyWith(verificationDocsUrl: docsUrl);
      await _firestoreService.updateUserProfile(updated);
    }
  }

  // Helper loading toggle
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
