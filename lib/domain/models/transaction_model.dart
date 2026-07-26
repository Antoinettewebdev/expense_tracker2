import '../enums/transaction_type.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.accountId,
    required this.date,
    this.description = '',
    this.notes = '',
    this.toAccountId,
  });

  final String id;
  final TransactionType type;
  final double amount;
  final String categoryId;
  final String accountId;
  final DateTime date;
  final String description;
  final String notes;
  final String? toAccountId;

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.storageKey,
        'amount': amount,
        'categoryId': categoryId,
        'accountId': accountId,
        'date': date.toIso8601String(),
        'description': description,
        'notes': notes,
        'toAccountId': toAccountId,
      };

  factory TransactionModel.fromMap(Map<dynamic, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.storageKey == map['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (map['amount'] as num).toDouble(),
      categoryId: map['categoryId'] as String,
      accountId: map['accountId'] as String,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      toAccountId: map['toAccountId'] as String?,
    );
  }

  TransactionModel copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    String? categoryId,
    String? accountId,
    DateTime? date,
    String? description,
    String? notes,
    String? toAccountId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      date: date ?? this.date,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      toAccountId: toAccountId ?? this.toAccountId,
    );
  }
}
