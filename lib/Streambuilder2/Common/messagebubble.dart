import 'package:authh/Streambuilder2/chatprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MessageBubble extends StatelessWidget {
  final String messageId;
  final String sender;
  final String text;
  final bool isMe;

  const MessageBubble({
    super.key,
    required this.messageId,
    required this.sender,
    required this.text,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final isSelected = chatProvider.selectedMessages.contains(messageId);

    return GestureDetector(
      onLongPress: () {
        chatProvider.toggleMessageSelection(messageId);
      },
      onTap: () {
        if (chatProvider.isSelectionMode) {
          chatProvider.toggleMessageSelection(messageId);
        }
      },
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.shade700
                : isMe
                ? Colors.blue
                : Colors.grey,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: Colors.white, width: 2)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sender,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(text, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
