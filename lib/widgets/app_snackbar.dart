import 'package:flutter/material.dart';

/// A utility class for showing consistent, user-friendly snackbars throughout the app
class AppSnackbar {
  /// Shows a success snackbar with green background
  static void showSuccess(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.check_circle_outline,
      backgroundColor: const Color(0xFF5E8A75),
    );
  }

  /// Shows an error snackbar with red background
  static void showError(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.error_outline,
      backgroundColor: const Color(0xFFE57373),
    );
  }

  /// Shows a warning snackbar with orange background
  static void showWarning(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.warning_amber_outlined,
      backgroundColor: const Color(0xFFFFB74D),
      textColor: const Color(0xFF5D4037),
    );
  }

  /// Shows an info snackbar with blue background
  static void showInfo(BuildContext context, String message) {
    _show(
      context,
      message: message,
      icon: Icons.info_outline,
      backgroundColor: const Color(0xFF64B5F6),
    );
  }

  /// Shows a loading snackbar
  static void showLoading(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF5E8A75),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 30),
      ),
    );
  }

  /// Hides any currently showing snackbar
  static void hide(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    required Color backgroundColor,
    Color textColor = Colors.white,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Converts technical error messages to user-friendly messages
  static String getUserFriendlyMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    // Network errors
    if (errorString.contains('socketexception') ||
        errorString.contains('network') ||
        errorString.contains('connection')) {
      return 'Error de conexion. Verifica tu internet e intenta de nuevo.';
    }

    // Firebase Auth errors
    if (errorString.contains('user-not-found')) {
      return 'No existe una cuenta con este correo.';
    }
    if (errorString.contains('wrong-password')) {
      return 'Contrasena incorrecta.';
    }
    if (errorString.contains('email-already-in-use')) {
      return 'Este correo ya esta registrado.';
    }
    if (errorString.contains('invalid-email')) {
      return 'El correo electronico no es valido.';
    }
    if (errorString.contains('weak-password')) {
      return 'La contrasena es muy debil. Usa al menos 6 caracteres.';
    }
    if (errorString.contains('too-many-requests')) {
      return 'Demasiados intentos. Intenta mas tarde.';
    }
    if (errorString.contains('permission-denied')) {
      return 'No tienes permiso para realizar esta accion.';
    }

    // Firestore errors
    if (errorString.contains('unavailable')) {
      return 'Servicio no disponible. Intenta mas tarde.';
    }
    if (errorString.contains('not-found')) {
      return 'No se encontro la informacion solicitada.';
    }

    // Payment errors
    if (errorString.contains('payment') || errorString.contains('pago')) {
      return 'Error en el proceso de pago. Intenta de nuevo.';
    }

    // Timeout
    if (errorString.contains('timeout')) {
      return 'La solicitud tardo demasiado. Intenta de nuevo.';
    }

    // Default
    return 'Ocurrio un error. Por favor, intenta de nuevo.';
  }
}
