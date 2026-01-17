import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/auth_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/guidance_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/guidance_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/submission_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/ModelAuth.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class _ChatData {
  final List<ChatMessage> messages;
  final Map<String, UserModel> users;

  _ChatData({required this.messages, required this.users});
}

class DosenChatScreen extends StatefulWidget {
  final Submission submission;
  final UserModel currentUser;

  const DosenChatScreen({
    Key? key,
    required this.submission,
    required this.currentUser,
  }) : super(key: key);

  @override
  _DosenChatScreenState createState() => _DosenChatScreenState();
}

class _DosenChatScreenState extends State<DosenChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final GuidanceService _guidanceService = GuidanceService();
  final AuthService _authService = AuthService();
  late Future<_ChatData> _chatDataFuture;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _chatDataFuture = _loadChatData();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<_ChatData> _loadChatData() async {
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception("Token not found");

    // Fetch chat history and all users in parallel
    final results = await Future.wait([
      _guidanceService.getChatHistory(token, widget.submission.id),
      _authService.getAllUsers(token),
    ]);

    final messages = results[0] as List<ChatMessage>;
    final allUsers = results[1] as List<UserModel>;

    final usersMap = {for (var user in allUsers) user.id.toString(): user};

    return _ChatData(messages: messages, users: usersMap);
  }

  Future<void> _refreshChat() async {
    setState(() {
      _chatDataFuture = _loadChatData();
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    setState(() => _isSending = true);

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("Token not found");

      await _guidanceService.addMessage(
        token: token,
        submissionId: widget.submission.id,
        senderId: widget.currentUser.id.toString(),
        receiverId: widget.submission.identityNumber,
        content: _messageController.text,
        attachments: [],
      );

      _messageController.clear();
      _refreshChat();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to send message: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _verifyMessage(String chatId) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("Token not found");

      await _guidanceService.verifyMessage(token: token, chatId: chatId);
      _refreshChat();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to verify message: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat with ${widget.submission.identityNumber}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshChat,
              child: FutureBuilder<_ChatData>(
                future: _chatDataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }

                  final chatData = snapshot.data!;
                  final messages = chatData.messages;
                  final users = chatData.users;

                  if (messages.isEmpty) {
                    return const Center(child: Text("No messages yet."));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: messages.length,
                    itemBuilder: (_, i) {
                      final msg = messages[i];
                      final isMe = msg.senderId == widget.currentUser.id.toString();
                      final senderName = users[msg.senderId]?.fullName ?? msg.senderId;

                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: isMe ? Colors.blue[100] : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                senderName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(msg.content),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    DateFormat('dd/MM HH:mm').format(msg.timestamp),
                                    style: const TextStyle(fontSize: 10, color: Colors.black54),
                                  ),
                                  if (msg.isVerifiedByLecturer) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.check_circle, color: Colors.green, size: 14),
                                  ] else if (!isMe) ...[
                                    TextButton(
                                      onPressed: () => _verifyMessage(msg.id),
                                      child: Text("Verify"),
                                    )
                                  ]
                                ],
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
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: "Type a message...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          _isSending
              ? const CircularProgressIndicator()
              : IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
        ],
      ),
    );
  }
}
