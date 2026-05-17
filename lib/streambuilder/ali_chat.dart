import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AliChat extends StatefulWidget {
  const AliChat({super.key});

  @override
  State<AliChat> createState() => _AliChatState();
}

class _AliChatState extends State<AliChat> {
  TextEditingController messageController = TextEditingController();

  Future<void> sendMessage() async {
    if (messageController.text.trim().isNotEmpty) {
      await FirebaseFirestore.instance.collection("messages").add({
        "text": messageController.text.trim(),
        "time": DateTime.now(),
        "sender": "Ali",
      });

      messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ali Chat')),

      body: Column(
        children: [
          /// Messages List
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('messages')
                  .orderBy("time")
                  .snapshots(),

              builder: (context, snapshot) {
                /// Loading
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: messages.length,

                  itemBuilder: (context, index) {
                    final data = messages[index].data();

                    final sender = data['sender'] ?? "unknown";
                    final text = data['text'] ?? "";

                    bool isMe = sender == "Ali";

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,

                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.all(10),

                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey,
                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sender,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              text,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// Message Input
          Padding(
            padding: const EdgeInsets.all(8.0),

            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,

                    decoration: const InputDecoration(
                      hintText: "Enter message",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),

                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
