import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:online_thesis_management_system_microservices_flutter/api/guidance_service.dart';
import 'package:online_thesis_management_system_microservices_flutter/models/guidance_model.dart';
import 'package:online_thesis_management_system_microservices_flutter/utils/token_storage.dart';

class GuidanceChatScreen extends StatefulWidget {
  final int submissionId;
  final String currentUserId;

  const GuidanceChatScreen({
    super.key,
    required this.submissionId,
    required this.currentUserId,
  });

  @override
  State<GuidanceChatScreen> createState() => _GuidanceChatScreenState();
}

class _GuidanceChatScreenState extends State<GuidanceChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _receiverController = TextEditingController();

  final GuidanceService _guidanceService = GuidanceService();

  late Future<List<ChatMessage>> _chatFuture;
  bool _isSending = false;

  String? _otherUserId;

  @override
  void initState() {
    super.initState();
    _chatFuture = _loadChatHistory();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _receiverController.dispose();
    super.dispose();
  }

  // ================= LOAD CHAT =================
  Future<List<ChatMessage>> _loadChatHistory() async {
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception("Token not found");

    final messages =
        await _guidanceService.getChatHistory(token, widget.submissionId);

    // 🔧 FIX: ambil lawan bicara dari PESAN TERAKHIR
    if (messages.isNotEmpty) {
      final last = messages.last;
      _otherUserId = last.senderId == widget.currentUserId
          ? last.receiverId
          : last.senderId;
    }

    return messages;
  }

  // ================= SEND MESSAGE =================
  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    // Jika belum ada receiver → minta input
    if (_otherUserId == null || _otherUserId!.isEmpty) {
      await _askReceiverId();
      if (_otherUserId == null || _otherUserId!.isEmpty) return;
    }

    setState(() => _isSending = true);

    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception("Token not found");

      await _guidanceService.addMessage(
        token: token,
        submissionId: widget.submissionId,
        senderId: widget.currentUserId,
        receiverId: _otherUserId!,
        content: _messageController.text,
        attachments: [],
      );

      _messageController.clear();
      setState(() {
        _chatFuture = _loadChatHistory();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal mengirim pesan: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  // ================= INPUT RECEIVER =================
  Future<void> _askReceiverId() async {
    _receiverController.clear();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Masukkan ID Dosen"),
        content: TextField(
          controller: _receiverController,
          decoration: const InputDecoration(
            labelText: "Receiver ID",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _otherUserId = _receiverController.text.trim();
              });
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bimbingan #${widget.submissionId}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<ChatMessage>>(
              future: _chatFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return const Center(child: Text("Belum ada pesan"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final msg = messages[i];
                    final isMe = msg.senderId == widget.currentUserId;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints:
                            const BoxConstraints(maxWidth: 280),
                        decoration: BoxDecoration(
                          color:
                              isMe ? Colors.blue[100] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.senderId,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(msg.content),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  DateFormat('dd/MM HH:mm')
                                      .format(msg.timestamp),
                                  style: const TextStyle(
                                      fontSize: 10, color: Colors.black54),
                                ),
                                if (msg.isVerifiedByLecturer) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.check_circle,
                                      color: Colors.green, size: 14),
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
                hintText: "Ketik pesan...",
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
