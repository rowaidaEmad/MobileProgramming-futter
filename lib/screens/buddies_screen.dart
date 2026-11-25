import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/presence_status.dart';
import 'chat_screen.dart';

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Buddies')),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .orderBy('name')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Could not load travelers. Check the Firebase connection.',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final travelers = snapshot.data!.docs;
            if (travelers.isEmpty) {
              return const Center(child: Text('No travelers yet'));
            }
            return ListView.builder(
              itemCount: travelers.length,
              itemBuilder: (context, index) =>
                  BuddyTile(traveler: travelers[index]),
            );
          },
        ),
      ),
    );
  }
}

// Its own RTDB listener keeps each traveler's status live.
class BuddyTile extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> traveler;
  const BuddyTile({super.key, required this.traveler});
  @override
  Widget build(BuildContext context) {
    final data = traveler.data();
    final isMe = traveler.id == FirebaseAuth.instance.currentUser!.uid;
    final name = data['name'] as String? ?? 'Traveler';
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text('$name${isMe ? ' (you)' : ''}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data['travelStyle'] as String? ?? ''),
            PresenceStatus(userId: traveler.id),
          ],
        ),
        trailing: isMe ? null : const Icon(Icons.chat_bubble_outline),
        onTap: isMe
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ChatScreen(peerId: traveler.id, peerName: name),
                ),
              ),
      ),
    );
  }
}
