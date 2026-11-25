import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../data/last_seen.dart';

// Shared by each buddy row and the bonus chat AppBar.
class PresenceStatus extends StatelessWidget {
  final String userId;
  const PresenceStatus({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$userId').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Status unavailable');
        final value = snapshot.data?.snapshot.value;
        final data = value is Map ? value : null;
        final online = data?['state'] == 'online';
        final lastSeen = data?['lastSeen'];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.circle,
              size: 10,
              color: online ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                online
                    ? 'Online'
                    : 'Last seen ${lastSeenText(lastSeen is num ? lastSeen.toInt() : null)}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        );
      },
    );
  }
}
