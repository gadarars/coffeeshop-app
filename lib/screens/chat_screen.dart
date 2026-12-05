import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../data/chat_id.dart';
import '../data/last_seen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.peerId, required this.peerName});

  final String peerId;
  final String peerName;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();

  final String _myId = FirebaseAuth.instance.currentUser!.uid;
  late final CollectionReference<Map<String, dynamic>> _messages =
      FirebaseFirestore.instance
          .collection('chats')
          .doc(chatIdFor(_myId, widget.peerId))
          .collection('messages');

  // Created once, so a rebuild (e.g. the keyboard opening) doesn't resubscribe.
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _messageStream =
      _messages.orderBy('sentAt', descending: true).limit(50).snapshots();
  late final Stream<DatabaseEvent> _peerStatus =
      FirebaseDatabase.instance.ref('status/${widget.peerId}').onValue;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  String? _validateMessage(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Type a message';
    if (text.length > 500) return 'At most 500 characters';
    return null;
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    // Not awaited: offline messages wait in the local queue.
    _messages.add({
      'from': _myId,
      'text': _textController.text.trim(),
      'sentAt': FieldValue.serverTimestamp(),
    }).then<void>(
      (_) {},
      onError: (Object e) => debugPrint('Not sent: $e'),
    );
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.peerName),
            StreamBuilder<DatabaseEvent>(
              stream: _peerStatus,
              builder: (context, snapshot) => Text(
                presenceText(snapshot.data?.snapshot.value),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _messageStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Could not load messages.'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(child: Text('No messages yet'));
                  }
                  return ListView.builder(
                    reverse: true, // index 0 (newest) at the bottom
                    padding: const EdgeInsets.all(12),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final m = docs[index].data();
                      final mine = m['from'] == _myId;
                      return Align(
                        alignment: mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: mine
                                ? colors.primaryContainer
                                : colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(m['text'] ?? ''),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _textController,
                        decoration: const InputDecoration(
                          labelText: 'Message',
                          border: OutlineInputBorder(),
                        ),
                        validator: _validateMessage,
                        onFieldSubmitted: (_) => _send(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send),
                      tooltip: 'Send',
                      onPressed: _send,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
