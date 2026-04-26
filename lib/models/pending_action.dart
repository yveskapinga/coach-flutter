class PendingAction {
  final int? id;
  final String method;
  final String endpoint;
  final String body;
  final DateTime createdAt;

  PendingAction({
    this.id,
    required this.method,
    required this.endpoint,
    required this.body,
    required this.createdAt,
  });

  factory PendingAction.fromMap(Map<String, dynamic> map) {
    return PendingAction(
      id: map['id'],
      method: map['method'] ?? '',
      endpoint: map['endpoint'] ?? '',
      body: map['body'] ?? '',
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'method': method,
    'endpoint': endpoint,
    'body': body,
    'created_at': createdAt.toIso8601String(),
  };
}
