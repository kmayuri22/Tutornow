import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/chat_model.dart';
import '../shared/components.dart';

class ChatView extends StatefulWidget {
  final String roomId;
  final String otherUserName;

  const ChatView({
    Key? key,
    required this.roomId,
    required this.otherUserName,
  }) : super(key: key);

  @override
  _ChatViewState createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).listenToRoom(widget.roomId);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final chatProv = Provider.of<ChatProvider>(context, listen: false);
    final user = auth.currentUser!;

    _messageController.clear();

    try {
      await chatProv.sendChatMessage(
        roomId: widget.roomId,
        senderId: user.uid,
        senderName: user.name,
        content: text,
      );
      
      // Auto scroll to bottom
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 60,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final chatProv = Provider.of<ChatProvider>(context);
    final currentUserId = Provider.of<AuthProvider>(context).currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              child: Text(widget.otherUserName[0]),
            ),
            const SizedBox(width: 12),
            Text(widget.otherUserName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Message Area
          Expanded(
            child: chatProv.isLoading && chatProv.messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : chatProv.messages.isEmpty
                    ? Center(
                        child: Text(
                          'No messages yet. Send a note to say hi!',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: chatProv.messages.length,
                        itemBuilder: (ctx, idx) {
                          final msg = chatProv.messages[idx];
                          final isMe = msg.senderId == currentUserId;
                          return _buildMessageBubble(context, msg, isMe);
                        },
                      ),
          ),

          // Message Input Field Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type message...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton(
                    onPressed: _sendMessage,
                    elevation: 0,
                    mini: true,
                    backgroundColor: theme.colorScheme.primary,
                    child: const Icon(Icons.send, color: Colors.white, size: 18),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessage msg, bool isMe) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
      bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
    );

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isMe 
              ? theme.colorScheme.primary 
              : theme.colorScheme.surface,
          borderRadius: borderRadius,
          border: isMe 
              ? null 
              : Border.all(color: Colors.grey.withOpacity(0.15)),
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
        child: Text(
          msg.content,
          style: TextStyle(
            color: isMe ? Colors.white : theme.textTheme.bodyLarge?.color,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
