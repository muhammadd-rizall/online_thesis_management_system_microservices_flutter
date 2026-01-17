class Milestone {
  final int id;
  final int submissionId;
  final String milestoneName; // Renamed from title
  final String status;
  final String? notes; // New field
  final String? content; // New field from backend
  final DateTime createdAt;
  final DateTime updatedAt;

  Milestone({
    required this.id,
    required this.submissionId,
    required this.milestoneName,
    required this.status,
    this.notes,
    this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse integers from various types
    int _parseInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0; // Default case for null or other types
    }

    return Milestone(
      id: _parseInt(json['id']),
      submissionId: _parseInt(json['submission_id']),
      milestoneName: json['milestone_name']?.toString() ?? '', // Renamed
      status: json['status']?.toString() ?? '',
      notes: json['notes']?.toString(), // New field
      content: json['content']?.toString(), // New field
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'submission_id': submissionId,
        'milestone_name': milestoneName,
        'status': status,
        'notes': notes,
        'content': content,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
