import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../user/chat_screen.dart';

class ProviderChatList extends StatelessWidget {
  const ProviderChatList({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Chats")),
        body: const Center(child: Text("Please log in to view chats")),
      );
    }

    final providerId = user.uid;

    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Chats"),
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('participants', arrayContains: providerId)
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final chats = snapshot.data!.docs;

          if (chats.isEmpty) {
            return const Center(
              child: Text("No Chats Yet"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index].data();

              // final chatId = chats[index].id;

              // 🔥 SAFE DATA
              final userName = chat['userName'] ?? "Customer";
              final lastMessage = chat['lastMessage'] ?? "";
              final time = chat['lastMessageTime'];

              final userId = getOtherUserId(
                chat['participants'],
                providerId,
              );

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        providerId: userId,
                        providerName: userName,
                      ),
                    ),
                  );
                },

                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                      )
                    ],
                  ),

                  child: Row(
                    children: [

                      // 👤 AVATAR
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [primary, gold],
                          ),
                        ),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),

                      const SizedBox(width: 12),

                      // 📄 TEXT
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // ⏰ TIME
                      Text(
                        formatTime(time),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 🔥 GET OTHER USER ID
  String getOtherUserId(List participants, String currentUserId) {
    return participants.firstWhere((id) => id != currentUserId);
  }

  // 🔥 FORMAT TIME
  String formatTime(dynamic timestamp) {
    if (timestamp == null) return "";

    final dt = (timestamp as Timestamp).toDate();

    return "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
  }
}