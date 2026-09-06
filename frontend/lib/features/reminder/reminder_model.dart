class Reminder {
  final String id;
  final String name;
  final double amount;
  final String type; // 'Credit' or 'Debit'
  final DateTime dueDate;
  final DateTime? createdAt;

  Reminder({
    required this.id,
    required this.name,
    required this.amount,
    required this.type,
    required this.dueDate,
    this.createdAt,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] ?? 'Credit',
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'])
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'type': type,
      'dueDate': dueDate.toIso8601String(),
    };
  }
}
