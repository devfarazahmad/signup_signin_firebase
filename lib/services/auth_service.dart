import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:login_signup/core/data/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Sign in with email and password
  Future<User?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } catch (e) {
      print('Sign in error: ${e.toString()}');
      rethrow; // Rethrow to handle in ViewModel
    }
  }

  // Register with email and password
  Future<User?> registerWithEmailAndPassword(
      String email, String password, UserModel user) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      
      // Save user data to Firestore
      await _firestore
          .collection('users')
          .doc(result.user?.uid)
          .set(user.toMap());
      
      return result.user;
    } catch (e) {
      print('Registration error: ${e.toString()}');
      rethrow; // Rethrow to handle in ViewModel
    }
  }

  // Update user profile
  Future<void> updateUserProfile(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toMap());
    } catch (e) {
      print('Profile update error: ${e.toString()}');
      rethrow;
    }
  }

  // Get current user stream
  Stream<UserModel?> get currentUser {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user != null) {
        return getUserData(user.uid);
      }
      return null;
    });
  }

  // Get user data by ID
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, uid);
      }
      return null;
    } catch (e) {
      print('Get user data error: ${e.toString()}');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Sign out error: ${e.toString()}');
      rethrow;
    }
  }

  // Get current user ID
  String? get currentUserId {
    return _auth.currentUser?.uid;
  }

  // Get current user data once
  Future<UserModel?> getCurrentUserData() async {
    final uid = currentUserId;
    if (uid != null) {
      return await getUserData(uid);
    }
    return null;
  }
}