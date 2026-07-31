import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/database_service.dart';
import '../widgets/maroon_button.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _databaseService = DatabaseService();

  bool _isSaving = false;

  String? _communicationStyle;
  String? _socialEnergy;
  String? _conflictResolution;
  String? _relationshipValue;
  String? _longTermGoal;

  final List<String> _communicationOptions = [
    'Direct and honest',
    'Thoughtful and careful',
    'Emotionally expressive',
    'Calm and reserved',
  ];

  final List<String> _socialEnergyOptions = [
    'Very social and outgoing',
    'A balance of both',
    'Quiet and independent',
    'Social in small groups',
  ];

  final List<String> _conflictOptions = [
    'Discuss it calmly',
    'Take time before talking',
    'Address it immediately',
    'Find a compromise',
  ];

  final List<String> _relationshipValueOptions = [
    'Trust',
    'Communication',
    'Loyalty',
    'Personal growth',
    'Shared experiences',
  ];

  final List<String> _longTermGoalOptions = [
    'Build a committed partnership',
    'Get married and build a family',
    'Grow together while staying independent',
    'Explore a meaningful relationship',
  ];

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

    setState(() {
      _isSaving = true;
    });

    try {
      await _databaseService.saveAssessment(
        uid: user.uid,
        communicationStyle: _communicationStyle!,
        socialEnergy: _socialEnergy!,
        conflictResolution: _conflictResolution!,
        relationshipValue: _relationshipValue!,
        longTermGoal: _longTermGoal!,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Assessment completed successfully!')),
      );
    } on FirebaseException catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'We could not save your assessment.'),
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

  Widget _buildQuestion({
    required String number,
    required String question,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7D9DD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Question $number',
            style: const TextStyle(
              color: Color(0xFF800020),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            question,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Select an answer',
              filled: true,
              fillColor: const Color(0xFFF8F4F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E2E2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF800020),
                  width: 2,
                ),
              ),
            ),
            items: options.map((option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(option),
              );
            }).toList(),
            onChanged: onChanged,
            validator: (answer) {
              if (answer == null) {
                return 'Please select an answer';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4F5),
      appBar: AppBar(
        title: const Text('Compatibility Assessment'),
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
                  'What matters to you?',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF800020),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Answer these five questions so we can understand your relationship style.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),
                _buildQuestion(
                  number: '1 of 5',
                  question: 'How would you describe your communication style?',
                  value: _communicationStyle,
                  options: _communicationOptions,
                  onChanged: (value) {
                    setState(() {
                      _communicationStyle = value;
                    });
                  },
                ),
                _buildQuestion(
                  number: '2 of 5',
                  question: 'What best describes your social energy?',
                  value: _socialEnergy,
                  options: _socialEnergyOptions,
                  onChanged: (value) {
                    setState(() {
                      _socialEnergy = value;
                    });
                  },
                ),
                _buildQuestion(
                  number: '3 of 5',
                  question: 'How do you prefer to resolve conflict?',
                  value: _conflictResolution,
                  options: _conflictOptions,
                  onChanged: (value) {
                    setState(() {
                      _conflictResolution = value;
                    });
                  },
                ),
                _buildQuestion(
                  number: '4 of 5',
                  question: 'What do you value most in a relationship?',
                  value: _relationshipValue,
                  options: _relationshipValueOptions,
                  onChanged: (value) {
                    setState(() {
                      _relationshipValue = value;
                    });
                  },
                ),
                _buildQuestion(
                  number: '5 of 5',
                  question: 'What is your main long-term relationship goal?',
                  value: _longTermGoal,
                  options: _longTermGoalOptions,
                  onChanged: (value) {
                    setState(() {
                      _longTermGoal = value;
                    });
                  },
                ),
                MaroonButton(
                  text: _isSaving ? 'Saving...' : 'Complete Assessment',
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
