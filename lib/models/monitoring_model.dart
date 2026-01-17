class GlobalStatsResult {
  final int totalSubmissions;
  final int graduatedSubmissions; // New field
  final String averageCompletionTime; // New field (string "N/A" from backend)
  final double averageProgressPercentage; // New field

  GlobalStatsResult({
    required this.totalSubmissions,
    required this.graduatedSubmissions,
    required this.averageCompletionTime,
    required this.averageProgressPercentage,
  });

  factory GlobalStatsResult.fromJson(Map<String, dynamic> json) {
    return GlobalStatsResult(
      totalSubmissions: json['total_submissions'] ?? 0,
      graduatedSubmissions: json['graduated_submissions'] ?? 0,
      averageCompletionTime: json['average_completion_time'] ?? 'N/A',
      averageProgressPercentage: (json['average_progress_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
