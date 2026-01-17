import 'milestone_model.dart';

class Submission {
  final int id;
  final String ticketNumber;
  final String identityNumber; // Renamed from studentId
  final String title;
  final String? abstractContent; // New field, renamed from abstract
  final String status;
  final int totalProgress; // New field
  final int totalMilestones; // New field
  final int completedMilestones; // New field
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Milestone> milestones; // Still present for full detail

  Submission({
    required this.id,
    required this.ticketNumber,
    required this.identityNumber, // Renamed
    required this.title,
    this.abstractContent, // New
    required this.status,
    required this.totalProgress, // New
    required this.totalMilestones, // New
    required this.completedMilestones, // New
    required this.createdAt,
    required this.updatedAt,
    this.milestones = const [], // Initialize empty if not provided by endpoint
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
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

    return Submission(
      id: _parseInt(json['id']),
      ticketNumber: json['ticket_number']?.toString() ?? '',
      identityNumber: json['identity_number']?.toString() ?? '', // Renamed
      title: json['title']?.toString() ?? '',
      abstractContent: json['abstract']?.toString(), // New
      status: json['status']?.toString() ?? '',
      totalProgress: _parseInt(json['total_progress']), // New
      totalMilestones: _parseInt(json['total_milestones']), // New
      completedMilestones: _parseInt(json['completed_milestones']), // New
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      // Milestones might not always be included, so handle as optional
      milestones: (json['milestones'] as List<dynamic>?)
              ?.map((e) => Milestone.fromJson(e))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ticket_number': ticketNumber,
        'identity_number': identityNumber,
        'title': title,
        'abstract': abstractContent,
        'status': status,
        'total_progress': totalProgress,
        'total_milestones': totalMilestones,
        'completed_milestones': completedMilestones,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'milestones': milestones.map((e) => e.toJson()).toList(),
      };
}
