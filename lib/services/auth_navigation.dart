import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/sign_up_screen.dart';
import '../screens/welcome_screen.dart';
import 'presence_service.dart';

Future<void> openAfterAuth(
  BuildContext context, {
  bool fromStart = false,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;
  try {
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    DocumentSnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await ref.get().timeout(const Duration(seconds: 30));
    } catch (_) {
      // Returning travelers can still open a previously cached profile offline.
      snapshot = await ref.get(const GetOptions(source: Source.cache));
      if (!snapshot.exists) rethrow;
    }
    await PresenceService.start();
    if (!context.mounted) return;
    final Widget screen = snapshot.exists
        ? WelcomeScreen(name: snapshot.data()!['name'] as String)
        : const SignUpScreen();
    final route = MaterialPageRoute<void>(builder: (context) => screen);
    if (fromStart) {
      Navigator.push(context, route); // Preserve Start for sign-out's popUntil.
    } else {
      Navigator.pushReplacement(context, route);
    }
  } catch (error) {
    debugPrint('Profile navigation: $error');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Could not read your profile. Check that Firebase emulators are running and retry.',
        ),
      ),
    );
  }
}
