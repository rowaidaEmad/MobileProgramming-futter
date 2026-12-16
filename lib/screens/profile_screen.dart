import '../widgets/dark_mode_tile.dart';
import 'sensor_lab_screen.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/presence_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;
  String? _error;
  bool _busy = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen(
          (snapshot) {
            if (!mounted) return;
            setState(() {
              profile = snapshot.data();
              loaded = true;
              _error = null;
            });
          },
          onError: (Object error) {
            if (!mounted) return;
            setState(() {
              loaded = true;
              _error = 'Could not load your profile.';
            });
          },
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await PresenceService.stop().timeout(const Duration(seconds: 8));
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not finish sign out. Reconnect and retry.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (!loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = Center(child: Text(_error!));
    } else if (profile == null) {
      body = const Center(child: Text('No profile yet'));
    } else {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Name: ${profile!['name']}'),
          Text('Email: ${profile!['email']}'),
          Text('Phone: ${profile!['phone']}'),
          Text('Travel style: ${profile!['travelStyle']}'),
          Text('User ID: ${profile!['userId']}'),
          Text(
            'Created: ${profile!['createdAt'] is Timestamp ? (profile!['createdAt'] as Timestamp).toDate().toLocal() : 'Waiting to sync'}',
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Sensor Lab',
            icon: const Icon(Icons.sensors),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SensorLabScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _busy ? null : _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const DarkModeTile(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
