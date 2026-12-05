import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../data/last_seen.dart';
import 'chat_screen.dart';

/// Everyone with a profile (Firestore), each with live presence (RTDB).
class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Coffee Buddies')),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .orderBy('name')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load buddies.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(child: Text('No buddies yet'));
            }
            final alone = docs.length == 1 && docs.first.id == myId;
            return ListView.builder(
              itemCount: docs.length + (alone ? 1 : 0),
              itemBuilder: (context, index) => index == docs.length
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Only you so far. When someone else creates an account, '
                        'they appear here and you can tap them to chat.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : BuddyTile(
                      key: ValueKey(docs[index].id),
                      id: docs[index].id,
                      name: docs[index].data()['name'] ?? '',
                      favoriteDrink: docs[index].data()['favoriteDrink'] ?? '',
                      isMe: docs[index].id == myId,
                    ),
            );
          },
        ),
      ),
    );
  }
}

class BuddyTile extends StatelessWidget {
  const BuddyTile({
    super.key,
    required this.id,
    required this.name,
    required this.favoriteDrink,
    required this.isMe,
  });

  final String id;
  final String name;
  final String favoriteDrink;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$id').onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value;
        final online = value is Map && value['state'] == 'online';

        return ListTile(
          leading: Icon(
            Icons.circle,
            size: 14,
            color: online ? Colors.green : Colors.grey,
          ),
          title: Text(isMe ? '$name (you)' : name),
          subtitle: Text('$favoriteDrink · ${presenceText(value)}'),
          onTap: isMe
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ChatScreen(peerId: id, peerName: name),
                  ),
                ),
        );
      },
    );
  }
}
