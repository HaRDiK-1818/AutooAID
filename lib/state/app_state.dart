import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppState extends ChangeNotifier {
  
  String? _userRole; // 'user' or 'mechanic'
  String? _userId;
  String? _userName;
  String? _userEmail;
  bool _isLoggedIn = false;
  
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Trial status - hardcoded to 30% as requested
  final double _trialPercentage = 30.0;
  
  // Getters
  String? get userRole => _userRole;
  String? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  bool get isLoggedIn => _isLoggedIn;
  double get trialPercentage => _trialPercentage;
  
  // Login method with Firebase authentication
  Future<void> login(String email, String password) async {
    try {
      // Sign in with Firebase Auth
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        _userId = userCredential.user!.uid;
        _userEmail = userCredential.user!.email;
        _userName = userCredential.user!.displayName ?? email.split('@')[0];
        
        // Get user role from Firestore
        try {
          final userDoc = await _firestore.collection('users').doc(_userId).get();
          if (userDoc.exists) {
            _userRole = userDoc.data()?['userType'] ?? 'user';
          } else {
            // If user doesn't exist in Firestore, determine role based on email
            _userRole = email.contains('mechanic') || email.contains('garage') ? 'mechanic' : 'user';
          }
        } catch (e) {
          // Fallback to email-based role determination
          _userRole = email.contains('mechanic') || email.contains('garage') ? 'mechanic' : 'user';
        }
        
        _isLoggedIn = true;
        notifyListeners();
      }
    } catch (e) {
      // If Firebase auth fails, fall back to mock authentication for demo purposes
      // Firebase auth failed, using mock authentication
      
      if (email.contains('mechanic') || email.contains('garage')) {
        _userRole = 'mechanic';
      } else {
        _userRole = 'user';
      }
      
      _userId = 'mock_user_${DateTime.now().millisecondsSinceEpoch}';
      _userName = email.split('@')[0];
      _userEmail = email;
      _isLoggedIn = true;
      
      notifyListeners();
    }
  }
  
  // Logout method
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      // Firebase sign out failed
    }
    
    _userRole = null;
    _userId = null;
    _userName = null;
    _userEmail = null;
    _isLoggedIn = false;
    notifyListeners();
  }
  
  // Update user info
  void updateUserInfo({String? name, String? email}) {
    if (name != null) _userName = name;
    if (email != null) _userEmail = email;
    notifyListeners();
  }
  
  // Check if user is already logged in
  Future<void> checkAuthState() async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        _userId = user.uid;
        _userEmail = user.email;
        _userName = user.displayName ?? user.email?.split('@')[0];
        
        // Get user role from Firestore
        try {
          final userDoc = await _firestore.collection('users').doc(_userId).get();
          if (userDoc.exists) {
            _userRole = userDoc.data()?['userType'] ?? 'user';
          } else {
            _userRole = _userEmail?.contains('mechanic') == true || _userEmail?.contains('garage') == true ? 'mechanic' : 'user';
          }
        } catch (e) {
          _userRole = _userEmail?.contains('mechanic') == true || _userEmail?.contains('garage') == true ? 'mechanic' : 'user';
        }
        
        _isLoggedIn = true;
        notifyListeners();
      }
    } catch (e) {
      // Error checking auth state
    }
  }
}
