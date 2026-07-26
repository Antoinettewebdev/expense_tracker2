import '../enums/account_type.dart';

class AccountModel {
  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.colorValue = 0xFF6366F1,
    this.iconCode,
  });

  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final int colorValue;
  final int? iconCode;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type.name,
        'balance': balance,
        'colorValue': colorValue,
        'iconCode': iconCode,
      };

  factory AccountModel.fromMap(Map<dynamic, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AccountType.custom,
      ),
      balance: (map['balance'] as num).toDouble(),
      colorValue: map['colorValue'] as int? ?? 0xFF6366F1,
      iconCode: map['iconCode'] as int?,
    );
  }

  AccountModel copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    int? colorValue,
    int? iconCode,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      colorValue: colorValue ?? this.colorValue,
      iconCode: iconCode ?? this.iconCode,
    );
  }
}
