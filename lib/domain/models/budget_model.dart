class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.month,
    required this.year,
    required this.totalLimit,
    this.categoryLimits = const {},
  });

  final String id;
  final int month;
  final int year;
  final double totalLimit;
  final Map<String, double> categoryLimits;

  Map<String, dynamic> toMap() => {
        'id': id,
        'month': month,
        'year': year,
        'totalLimit': totalLimit,
        'categoryLimits': categoryLimits,
      };

  factory BudgetModel.fromMap(Map<dynamic, dynamic> map) {
    final limits = <String, double>{};
    final raw = map['categoryLimits'];
    if (raw is Map) {
      raw.forEach((key, value) {
        limits[key.toString()] = (value as num).toDouble();
      });
    }
    return BudgetModel(
      id: map['id'] as String,
      month: map['month'] as int,
      year: map['year'] as int,
      totalLimit: (map['totalLimit'] as num).toDouble(),
      categoryLimits: limits,
    );
  }

  BudgetModel copyWith({
    String? id,
    int? month,
    int? year,
    double? totalLimit,
    Map<String, double>? categoryLimits,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      month: month ?? this.month,
      year: year ?? this.year,
      totalLimit: totalLimit ?? this.totalLimit,
      categoryLimits: categoryLimits ?? this.categoryLimits,
    );
  }
}
