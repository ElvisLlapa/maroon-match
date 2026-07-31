import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class DatabaseService {
  DatabaseService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<UserProfile?> watchUserProfile(String uid) {
    return _users.doc(uid).snapshots().map((document) {
      final data = document.data();

      if (!document.exists || data == null) {
        return null;
      }

      return UserProfile.fromMap(data);
    });
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final document = await _users.doc(uid).get();
    final data = document.data();

    if (!document.exists || data == null) {
      return null;
    }

    return UserProfile.fromMap(data);
  }

  Future<void> saveProfile({
    required String uid,
    required String name,
    required int age,
    required String location,
    required String bio,
    required List<String> interests,
    required String relationshipGoal,
  }) {
    return _users.doc(uid).update({
      'name': name.trim(),
      'age': age,
      'location': location.trim(),
      'bio': bio.trim(),
      'interests': interests,
      'relationshipGoal': relationshipGoal,
      'profileCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveAssessment({
    required String uid,
    required String communicationStyle,
    required String socialEnergy,
    required String conflictResolution,
    required String relationshipValue,
    required String longTermGoal,
  }) {
    return _users.doc(uid).update({
      'assessment': {
        'communicationStyle': communicationStyle,
        'socialEnergy': socialEnergy,
        'conflictResolution': conflictResolution,
        'relationshipValue': relationshipValue,
        'longTermGoal': longTermGoal,
      },
      'assessmentCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
