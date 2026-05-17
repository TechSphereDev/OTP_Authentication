import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Multi-select state
  final Set<String> _selectedMessages = {};
  bool _isSelectionMode = false;

  Set<String> get selectedMessages => _selectedMessages;
  bool get isSelectionMode => _isSelectionMode;

  // Toggle selection mode
  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;
    if (!_isSelectionMode) {
      _selectedMessages.clear();
    }
    notifyListeners();
  }

  // Toggle message selection
  void toggleMessageSelection(String messageId) {
    if (_selectedMessages.contains(messageId)) {
      _selectedMessages.remove(messageId);
      if (_selectedMessages.isEmpty) {
        _isSelectionMode = false;
      }
    } else {
      _selectedMessages.add(messageId);
    }
    notifyListeners();
  }

  // Delete single message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _firestore.collection("messages").doc(messageId).delete();
    } catch (e) {
      debugPrint("Error deleting message: $e");
    }
  }

  // Delete multiple messages
  Future<void> deleteSelectedMessages() async {
    try {
      final batch = _firestore.batch();

      for (final messageId in _selectedMessages) {
        batch.delete(_firestore.collection("messages").doc(messageId));
      }

      await batch.commit();
      _selectedMessages.clear();
      _isSelectionMode = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting messages: $e");
    }
  }

  // Send message
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    try {
      await _firestore.collection("messages").add({
        "text": text.trim(),
        "time": Timestamp.now(),
        "sender": "Danish",
      });
    } catch (e) {
      debugPrint("Error sending message: $e");
    }
  }

  // Stream of messages
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessagesStream() {
    return _firestore
        .collection("messages")
        .orderBy("time", descending: false)
        .snapshots();
  }
}
