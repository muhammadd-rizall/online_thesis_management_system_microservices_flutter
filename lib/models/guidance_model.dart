class FileAttachment {
  final String fileName;
  final String fileUrl;

  FileAttachment({required this.fileName, required this.fileUrl});

  factory FileAttachment.fromJson(Map<String, dynamic> json) =>
      FileAttachment(fileName: json['file_name'], fileUrl: json['file_url']);

  Map<String, dynamic> toJson() => {'file_name': fileName, 'file_url': fileUrl};
}

class ChatMessage {
  final String id; // Added _id from backend
  final int submissionId;
  final String senderId;
  final String receiverId;
  final String content; // Renamed from message
  final DateTime timestamp;
  final bool isVerifiedByLecturer;
  final List<FileAttachment> attachments;

  ChatMessage({
    required this.id,
    required this.submissionId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.isVerifiedByLecturer,
    required this.attachments,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    id: json['_id'].toString(),
    submissionId: json['submission_id'],
    senderId: json['sender_id'].toString(),
    receiverId: json['receiver_id'].toString(),
    content: json['message'] ?? '',
    timestamp: json['timestamp'] != null
        ? DateTime.parse(json['timestamp'])
        : DateTime.now(), // 🔧 FIX
    isVerifiedByLecturer: json['is_verified_by_lecturer'] ?? false,
    attachments: (json['attachments'] as List<dynamic>? ?? [])
        .map((e) => FileAttachment.fromJson(e))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    '_id': id,
    'submission_id': submissionId,
    'sender_id': senderId,
    'receiver_id': receiverId,
    'message': content, // Backend expects 'message'
    'timestamp': timestamp.toIso8601String(),
    'is_verified_by_lecturer': isVerifiedByLecturer,
    'attachments': attachments.map((e) => e.toJson()).toList(),
  };
}
