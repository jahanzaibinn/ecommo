// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Shows a short status message at the bottom of the screen.
void showStatusMessage(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  showMessengerMessage(ScaffoldMessenger.of(context), message, isError: isError);
}

/// Shows a status message with a messenger captured before an async call.
///
/// Use this after a delete or an add, because the card or dialog that started
/// the action may already be closed when the backend answers.
void showMessengerMessage(
  ScaffoldMessengerState messenger,
  String message, {
  bool isError = false,
}) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
      ),
      backgroundColor: isError ? AppColors.danger : AppColors.sageDark,
      duration: const Duration(milliseconds: 2000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
