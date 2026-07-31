import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.age,
    this.location,
    this.bio,
    this.interests = const [],
    this.relationshipGoal,
    this.profileCompleted = false,
    this.assessmentCompleted = false,
    this.assessment = const {},
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String name;
  final String email;
  final int? age;
  final String? location;
  final String? bio;
  final List<String> interests;
  final String? relationshipGoal;
  final bool profileCompleted;
  final bool assessmentCompleted;
  final Map<String, dynamic> assessment;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    return UserProfile(
      uid: data['uid'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      age: data['age'] as int?,
      location: data['location'] as String?,
      bio: data['bio'] as String?,
      interests: List<String>.from(data['interests'] ?? []),
      relationshipGoal: data['relationshipGoal'] as String?,
      profileCompleted: data['profileCompleted'] as bool? ?? false,
      assessmentCompleted: data['assessmentCompleted'] as bool? ?? false,
      assessment: Map<String, dynamic>.from(data['assessment'] ?? {}),
      createdAt: data['createdAt'] as Timestamp?,
      updatedAt: data['updatedAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'age': age,
      'location': location,
      'bio': bio,
      'interests': interests,
      'relationshipGoal': relationshipGoal,
      'profileCompleted': profileCompleted,
      'assessmentCompleted': assessmentCompleted,
      'assessment': assessment,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
