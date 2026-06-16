import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/realtime_db_service.dart';

class ChatProvider extends ChangeNotifier {
  final RealtimeDbService _dbService = RealtimeDbService();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  // Listen to message logs in a specific room
  void listenToRoom(String roomId) {
    _isLoading = true;
    
    _dbService.streamMessages(roomId).listen((msgs) {
      _messages = msgs;
      _isLoading = false;
      notifyListeners();
    });
  }

  // Send message
  Future<void> sendChatMessage({
    required String roomId,
    required String senderId,
    required String senderName,
    required String content,
    String type = 'text',
  }) async {
    ChatMessage msg = ChatMessage(
      messageId: '',
      senderId: senderId,
      senderName: senderName,
      content: content,
      timestamp: DateTime.now(),
      type: type,
    );

    await _dbService.sendMessage(roomId, msg);
  }
}
