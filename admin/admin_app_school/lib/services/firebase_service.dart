import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static String? get currentUserId => _auth.currentUser?.uid;

  static Future<UserModel?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (credential.user != null) {
      return await getUserProfile(credential.user!.uid);
    }
    return null;
  }

  static Future<UserModel?> signUp(
      String email, String password, String fullName, String role) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    if (credential.user != null) {
      final user = UserModel(
        id: credential.user!.uid,
        email: email.trim(),
        fullName: fullName.trim(),
        role: role,
        createdAt: DateTime.now(),
      );
      await createUserProfile(user);

      try {
        if (role == 'student') {
          await _firestore.collection('students').doc(user.id).set({
            'id': user.id,
            'user_id': user.id,
            'full_name': user.fullName,
            'email': user.email,
            'is_active': true,
          });
        } else if (role == 'teacher') {
          await _firestore.collection('teachers').doc(user.id).set({
            'id': user.id,
            'user_id': user.id,
            'full_name': user.fullName,
            'email': user.email,
            'is_active': true,
          });
        }
      } catch (e) {
        print('Error creating role-specific profile: $e');
      }

      return user;
    }
    return null;
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static Future<UserModel?> getUserProfile(String userId, {String? defaultRole}) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        final data = Map<String, dynamic>.from(doc.data()!);
        data['id'] = userId;
        return UserModel.fromJson(data);
      }
    } catch (e) {
      print('Error fetching user profile from Firestore: $e');
    }

    // Fallback if profile doc not created yet
    final currentUser = _auth.currentUser;
    if (currentUser != null && currentUser.uid == userId) {
      final fallbackRole = defaultRole ?? 'admin';
      final user = UserModel(
        id: userId,
        email: currentUser.email ?? '',
        fullName: currentUser.displayName ?? (currentUser.email?.split('@').first ?? 'User'),
        role: fallbackRole,
        createdAt: DateTime.now(),
      );
      await createUserProfile(user);
      return user;
    }
    return null;
  }

  static Future<void> createUserProfile(UserModel user) async {
    await _firestore.collection('users').doc(user.id).set(user.toJson());
  }
}
