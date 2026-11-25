import 'package:flutter/material.dart';

import '../utils/validators.dart';
import 'welcome_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/presence_service.dart';

// Task 1
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _travelStyleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.text = FirebaseAuth.instance.currentUser!.email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _travelStyleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Your Profile')),
      // Task 2
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: Validators.validateName, // Task 3
              ),
              TextFormField(
                controller: _emailController,
                readOnly: true,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: Validators.validateEmail, // Task 3
              ),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                validator: Validators.validatePhone, // Task 3
              ),
              TextFormField(
                controller: _travelStyleController,
                decoration: const InputDecoration(labelText: 'Travel style'),
                validator: Validators.validateTravelStyle, // Task 3
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                // Task 4
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final id = FirebaseAuth.instance.currentUser!.uid;
                    // Do not await: the profile is queued locally when offline.
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(id)
                        .set({
                          'userId': id,
                          'name': _nameController.text.trim(),
                          'email': _emailController.text.trim(),
                          'phone': _phoneController.text.trim(),
                          'travelStyle': _travelStyleController.text.trim(),
                          'createdAt': FieldValue.serverTimestamp(),
                        })
                        .catchError(
                          (Object error) => debugPrint('Profile save: $error'),
                        );
                    PresenceService.start().catchError(
                      (Object error) => debugPrint('Presence: $error'),
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            WelcomeScreen(name: _nameController.text.trim()),
                      ),
                    );
                  }
                },
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
