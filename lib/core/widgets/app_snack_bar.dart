import 'package:flutter/material.dart';

import 'package:coinsole/core/theme/app_color.dart';

extension AppSnackBarMessenger on ScaffoldMessengerState {
  void showAppSnackBar(String message, {bool isError = false}) {
    hideCurrentSnackBar();
    showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.expense : null,
      ),
    );
  }
}
