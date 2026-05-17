import 'package:authh/Streambuilder2/Common/chatinputstate.dart';
import 'package:authh/Streambuilder2/Common/messagebubble.dart';
import 'package:authh/Streambuilder2/chatprovider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserChatt extends StatefulWidget {
  const UserChatt({super.key});

  @override
  State<UserChatt> createState() => _UserChatState();
}

class _UserChatState extends State<UserChatt> {
  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Danish Chat"),
        actions: chatProvider.isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Delete Messages"),
                        content: Text(
                          "Delete ${chatProvider.selectedMessages.length} selected message(s)?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () {
                              chatProvider.deleteSelectedMessages();
                              Navigator.pop(ctx);
                            },
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: chatProvider.toggleSelectionMode,
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: chatProvider.getMessagesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No messages"));
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();
                    final messageId = messages[index].id;
                    final sender = data["sender"]?.toString() ?? "Unknown";
                    final text = data["text"]?.toString() ?? "";
                    final isMe = sender == "Danish";

                    return MessageBubble(
                      messageId: messageId,
                      sender: sender,
                      text: text,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          // Input field
          const ChatInput(),
        ],
      ),
    );
  }
}
