import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_exception.dart';

/// Maps exception types to user-friendly French messages.
String getUserFriendlyMessage(AppException e) {
  switch (e) {
    case AuthException():
      return _mapAuthMessage(e);
    case NetworkException():
      return 'Pas de connexion Internet. Vérifiez votre réseau et réessayez.';
    case ValidationException():
      return e.message;
    case NotFoundException():
      return 'Élément introuvable.';
    default:
      return 'Une erreur est survenue. Veuillez réessayer.';
  }
}

String _mapAuthMessage(AuthException e) {
  final msg = e.message.toLowerCase();
  if (msg.contains('cancel')) return 'Connexion annulée.';
  if (msg.contains('network') || msg.contains('timeout')) {
    return 'Erreur de connexion. Vérifiez votre réseau.';
  }
  if (msg.contains('invalid') || msg.contains('token')) {
    return 'Erreur d\'authentification. Veuillez vous reconnecter.';
  }
  return e.message;
}

/// Displays a SnackBar with the error message using AppColors.danger.
void showErrorSnackbar(BuildContext context, AppException e) {
  final message = getUserFriendlyMessage(e);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: AppColors.ink)),
      backgroundColor: AppColors.danger,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Logs errors to console in debug mode.
void logException(AppException e) {
  debugPrint('[ArtisanConnect] ${e.toString()}');
}

/// Handles an exception: logs and returns user-friendly message.
String handleException(AppException e) {
  logException(e);
  return getUserFriendlyMessage(e);
}
