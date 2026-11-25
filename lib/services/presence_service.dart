import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

// Sheet 5 Task 5: RTDB's server handles unexpected disconnects.
class PresenceService {
  static StreamSubscription<DatabaseEvent>? _sub;
  static DatabaseReference? _ref;
  static bool _active = true;
  static int _session = 0;

  static Map<String, Object> _status(String state) => {
    'state': state,
    'lastSeen': ServerValue.timestamp,
  };

  static Future<void> start() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (_ref?.key == user.uid && _sub != null) return;
    await _sub?.cancel();
    final session = ++_session;
    final ref = FirebaseDatabase.instance.ref('status/${user.uid}');
    _ref = ref;
    _sub = FirebaseDatabase.instance.ref('.info/connected').onValue.listen((
      event,
    ) async {
      if (event.snapshot.value != true || session != _session) return;
      try {
        // Register FIRST, so even a sudden loss of signal writes offline.
        await ref.onDisconnect().set(_status('offline'));
        if (session != _session) return;
        await ref.set(_status(_active ? 'online' : 'offline'));
      } catch (error) {
        debugPrint('Presence: $error');
      }
    }, onError: (Object error) => debugPrint('Presence: $error'));
  }

  static Future<void> setOnline() async {
    _active = true;
    // The connected listener writes again after a reconnection.
    if (_ref != null) await _ref!.set(_status('online'));
  }

  static Future<void> setOffline() async {
    _active = false;
    if (_ref != null) await _ref!.set(_status('offline'));
  }

  static Future<void> stop() async {
    ++_session;
    await _sub?.cancel();
    _sub = null;
    // Still authenticated here: mark offline before cancelling the safety net.
    await _ref?.set(_status('offline'));
    await _ref?.onDisconnect().cancel();
    _ref = null;
  }
}
