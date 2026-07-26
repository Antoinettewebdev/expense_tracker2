enum AccountType { cash, mobileMoney, bank, savings, custom }

extension AccountTypeX on AccountType {
  String get label {
    switch (this) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.mobileMoney:
        return 'Mobile Money';
      case AccountType.bank:
        return 'Bank Account';
      case AccountType.savings:
        return 'Savings Wallet';
      case AccountType.custom:
        return 'Custom';
    }
  }

  int get iconCode {
    switch (this) {
      case AccountType.cash:
        return 0xe227; // payments
      case AccountType.mobileMoney:
        return 0xe63e; // smartphone
      case AccountType.bank:
        return 0xe84f; // account_balance
      case AccountType.savings:
        return 0xe2c5; // savings
      case AccountType.custom:
        return 0xe8f0; // wallet
    }
  }
}
