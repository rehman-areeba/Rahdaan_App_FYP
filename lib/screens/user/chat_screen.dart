import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/chat_service.dart'; // ✅ correct

class ChatScreen extends StatefulWidget {
  final String providerId; 
  final String providerName;

  const ChatScreen({
    super.key,
    required this.providerId,
    required this.providerName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _controller = TextEditingController();

  String? chatId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    initChat();
  }

  Future<void> initChat() async {
    try {
      final id = await _chatService.createOrGetChat(widget.providerId);
      if (!mounted) return;
      setState(() {
        chatId = id;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      debugPrint("Chat init error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.providerName)),
        body: const Center(child: Text("Please log in to chat")),
      );
    }

    final userId = user.uid;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.providerName),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatId == null
              ? const Center(child: Text("Chat not available"))
              : Column(
                  children: [

                    // 🔥 MESSAGES
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('chats')
                            .doc(chatId)
                            .collection('messages')
                            .orderBy('createdAt', descending: false)
                            .snapshots(),

                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return const Center(
                              child: Text("No messages yet"),
                            );
                          }

                          final messages = snapshot.data!.docs;

                          return ListView.builder(
                            padding: const EdgeInsets.all(10),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final msg = messages[index].data()
                                  as Map<String, dynamic>;

                              final isMe = msg['senderId'] == userId;

                              return Align(
                                alignment: isMe
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isMe
                                        ? primary
                                        : Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    msg['text'] ?? "",
                                    style: TextStyle(
                                      color: isMe
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),

                    // 🔥 INPUT
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 5,
                            color: Colors.black12,
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              decoration: InputDecoration(
                                hintText: "Type message...",
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                              ),
                            ),
                          ),

                          const SizedBox(width: 6),

                          CircleAvatar(
                            backgroundColor: primary,
                            child: IconButton(
                              icon: const Icon(Icons.send,
                                  color: Colors.white),
                              onPressed: () async {
                                final text =
                                    _controller.text.trim();

                                if (text.isEmpty) return;

                                try {
                                  await _chatService.sendMessage(
                                    chatId!,
                                    text,
                                  );
                                  _controller.clear();
                                } catch (e) {
                                  debugPrint("Send error: $e");
                                }
                              },
                            ),
                          )
                        ],
                      ),
                    )
                  ],
                ),
    );
  }
}