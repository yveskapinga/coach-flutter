class DayEntry {
  final String id;
  final String dayId;
  final String userId;
  final String type;
  final String? conceptId;
  final String rawText;
  final String? status;
  final DateTime createdAt;

  DayEntry({
    required this.id,
    required this.dayId,
    required this.userId,
    required this.type,
    this.conceptId,
    required this.rawText,
    this.status,
    required this.createdAt,
  });

  factory DayEntry.fromJson(Map<String, dynamic> json) {
    return DayEntry(
      id: json['id'] ?? '',
      dayId: json['day_id'] ?? '',
      userId: json['user_id'] ?? '',
      type: json['type'] ?? '',
      conceptId: json['concept_id'],
      rawText: json['raw_text'] ?? '',
      status: json['status'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'day_id': dayId,
    'user_id': userId,
    'type': type,
    'concept_id': conceptId,
    'raw_text': rawText,
    'status': status,
    'created_at': createdAt.toIso8601String(),
  };
}
