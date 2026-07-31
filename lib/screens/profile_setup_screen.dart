import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/database_service.dart';
import '../widgets/maroon_button.dart';
import '../widgets/maroon_text_field.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _databaseService = DatabaseService();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();
  final _interestsController = TextEditingController();

  String? _relationshipGoal;
  bool _isSaving = false;

  final List<String> _relationshipGoals = [
    'Long-term relationship',
    'Marriage',
    'Casual dating',
    'Friendship',
    'Still figuring it out',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate() || _isSaving) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your session has expired. Please log in again.'),
        ),
      );
      return;
    }

    final interests = _interestsController.text
        .split(',')
        .map((interest) => interest.trim())
        .where((interest) => interest.isNotEmpty)
        .toSet()
        .toList();

    if (interests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least one interest.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _databaseService.saveProfile(
        uid: user.uid,
        name: _nameController.text,
        age: int.parse(_ageController.text.trim()),
        location: _locationController.text,
        bio: _bioController.text,
        interests: interests,
        relationshipGoal: _relationshipGoal!,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved successfully!')),
      );
    } on FirebaseException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'We could not save your profile.'),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4F5),
      appBar: AppBar(
        title: const Text('Profile Setup'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        foregroundColor: const Color(0xFF800020),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tell us about yourself',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF800020),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your profile helps us find connections based on what matters to you.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),
                MaroonTextField(
                  controller: _nameController,
                  label: 'Full name',
                  icon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }

                    if (value.trim().length < 2) {
                      return 'Please enter a valid name';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 18),
                MaroonTextField(
                  controller: _ageController,
                  label: 'Age',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final age = int.tryParse(value?.trim() ?? '');

                    if (age == null) {
                      return 'Please enter a valid age';
                    }

                    if (age < 18) {
                      return 'You must be at least 18 years old';
                    }

                    if (age > 120) {
                      return 'Please enter a valid age';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 18),
                MaroonTextField(
                  controller: _locationController,
                  label: 'Location',
                  icon: Icons.location_on_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your location';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _bioController,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 200,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please write a short bio';
                    }

                    if (value.trim().length < 10) {
                      return 'Your bio must be at least 10 characters';
                    }

                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: 'Short bio',
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 70),
                      child: Icon(Icons.edit_note_outlined),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF800020),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                MaroonTextField(
                  controller: _interestsController,
                  label: 'Interests',
                  icon: Icons.favorite_border,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter at least one interest';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 6),
                const Padding(
                  padding: EdgeInsets.only(left: 12),
                  child: Text(
                    'Separate interests with commas, such as Soccer, Fitness, Coding.',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _relationshipGoal,
                  decoration: InputDecoration(
                    labelText: 'Relationship goal',
                    prefixIcon: const Icon(Icons.people_outline),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF800020),
                        width: 2,
                      ),
                    ),
                  ),
                  items: _relationshipGoals.map((goal) {
                    return DropdownMenuItem<String>(
                      value: goal,
                      child: Text(goal),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _relationshipGoal = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a relationship goal';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 28),
                MaroonButton(
                  text: _isSaving ? 'Saving...' : 'Continue to Assessment',
                  onPressed: _continue,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
