import 'package:coinsole/features/accounts/domain/models/account_model.dart';

class AccountBalance {
  final AccountModel account;
  final double balance;

  const AccountBalance({required this.account, required this.balance});
}
