import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'assessment_screen.dart';
import 'home_screen.dart';
import 'profile_setup_screen.dart';
import 'welcome_screen.dart';

class AuthGate extends StatelessWidget {
  AuthGate({super.key});

  final AuthService _authService = AuthService();
  final DatabaseService _databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const WelcomeScreen();
        }

        return StreamBuilder<UserProfile?>(
          stream: _databaseService.watchUserProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }

            if (profileSnapshot.hasError) {
              return const _ErrorScreen();
            }

            final profile = profileSnapshot.data;

            if (profile == null || !profile.profileCompleted) {
              return const ProfileSetupScreen();
            }

            if (!profile.assessmentCompleted) {
              return const AssessmentScreen();
            }

            return HomeScreen();
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF8F4F5),
      body: Center(child: CircularProgressIndicator(color: Color(0xFF800020))),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF8F4F5),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'We could not load your account. Please try again.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: Colors.black87),
          ),
        ),
      ),
    );
  }
}
