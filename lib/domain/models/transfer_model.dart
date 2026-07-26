class TransferModel {
  const TransferModel({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.date,
    this.description = '',
  });

  final String id;
  final String fromAccountId;
  final String toAccountId;
  final double amount;
  final DateTime date;
  final String description;

  Map<String, dynamic> toMap() => {
        'id': id,
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amount': amount,
        'date': date.toIso8601String(),
        'description': description,
      };

  factory TransferModel.fromMap(Map<dynamic, dynamic> map) {
    return TransferModel(
      id: map['id'] as String,
      fromAccountId: map['fromAccountId'] as String,
      toAccountId: map['toAccountId'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String? ?? '',
    );
  }
}
