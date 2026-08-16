import 'package:flutter/material.dart';

void showSuccessSnackbar(BuildContext context, String message) {
  _showSnackbar(context, message, Icons.check_circle_rounded, Colors.green);
}

void showErrorSnackbar(BuildContext context, String message) {
  _showSnackbar(context, message, Icons.error_rounded, Colors.red);
}

void showInfoSnackbar(BuildContext context, String message) {
  _showSnackbar(context, message, Icons.info_rounded, Colors.blue);
}

void _showSnackbar(
  BuildContext context,
  String message,
  IconData icon,
  Color color,
) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      backgroundColor: color,
      duration: const Duration(seconds: 3),
    ),
  );
}
