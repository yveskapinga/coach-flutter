class Day {
  final String id;
  final String userId;
  final DateTime date;
  final String status;
  final int completionRate;
  final int disciplineStreak;
  final DateTime createdAt;

  Day({
    required this.id,
    required this.userId,
    required this.date,
    required this.status,
    this.completionRate = 0,
    this.disciplineStreak = 0,
    required this.createdAt,
  });

  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      status: json['status'] ?? 'CREATED',
      completionRate: json['completion_rate'] ?? 0,
      disciplineStreak: json['discipline_streak'] ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'date': date.toIso8601String().split('T').first,
    'status': status,
    'completion_rate': completionRate,
    'discipline_streak': disciplineStreak,
    'created_at': createdAt.toIso8601String(),
  };
}
