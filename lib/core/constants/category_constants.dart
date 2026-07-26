import 'package:flutter/material.dart';

class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isIncome = false,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isIncome;
}

class CategoryConstants {
  static const List<ExpenseCategory> expenseCategories = [
    ExpenseCategory(id: 'food', name: 'Food', icon: Icons.restaurant, color: Color(0xFFFF6B6B)),
    ExpenseCategory(id: 'transport', name: 'Transport', icon: Icons.directions_car, color: Color(0xFF4ECDC4)),
    ExpenseCategory(id: 'bills', name: 'Bills', icon: Icons.receipt_long, color: Color(0xFFFFBE0B)),
    ExpenseCategory(id: 'shopping', name: 'Shopping', icon: Icons.shopping_bag, color: Color(0xFF9B5DE5)),
    ExpenseCategory(id: 'health', name: 'Health', icon: Icons.favorite, color: Color(0xFFF15BB5)),
    ExpenseCategory(id: 'entertainment', name: 'Entertainment', icon: Icons.movie, color: Color(0xFF00BBF9)),
    ExpenseCategory(id: 'education', name: 'Education', icon: Icons.school, color: Color(0xFF00F5D4)),
    ExpenseCategory(id: 'other', name: 'Other', icon: Icons.more_horiz, color: Color(0xFF8D99AE)),
  ];

  static const List<ExpenseCategory> incomeCategories = [
    ExpenseCategory(id: 'salary', name: 'Salary', icon: Icons.work, color: Color(0xFF06D6A0), isIncome: true),
    ExpenseCategory(id: 'investment', name: 'Investment', icon: Icons.trending_up, color: Color(0xFF118AB2), isIncome: true),
    ExpenseCategory(id: 'freelance', name: 'Freelance', icon: Icons.laptop, color: Color(0xFF073B4C), isIncome: true),
    ExpenseCategory(id: 'gift', name: 'Gift', icon: Icons.card_giftcard, color: Color(0xFFEF476F), isIncome: true),
    ExpenseCategory(id: 'other_income', name: 'Other', icon: Icons.attach_money, color: Color(0xFF8338EC), isIncome: true),
  ];

  static List<ExpenseCategory> get all => [...expenseCategories, ...incomeCategories];

  static ExpenseCategory findById(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => expenseCategories.last,
    );
  }
}
