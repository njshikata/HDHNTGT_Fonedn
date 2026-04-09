import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:fonend_nhug/screen/cart_button/AppButton.dart'; // Import AppButton của bạn

class AppDialog {
  static void show({
    required BuildContext context,
    required String title,
    required String message,
    bool isError = false,
    VoidCallback? onConfirm,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), // Làm mờ nền sau dialog
          child: AlertDialog(
            backgroundColor: Colors.white.withOpacity(0.05), // Nền dialog trong suốt nhẹ
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
              side: BorderSide(
                color: isError
                    ? Colors.redAccent.withOpacity(0.3)
                    : Colors.cyanAccent.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            title: Row(
              children: [
                Icon(
                  isError ? Icons.report_problem_rounded : Icons.info_outline_rounded,
                  color: isError ? Colors.redAccent : Colors.cyanAccent,
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: isError ? Colors.redAccent : Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Text(
              message,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            actionsPadding: const EdgeInsets.all(15),
            actions: [
              SizedBox(
                width: 120,
                child: AppButton(
                  text: "Đã hiểu",
                  gradientColors: isError
                      ? [Colors.redAccent, Colors.orangeAccent]
                      : [Colors.cyanAccent, Colors.blueAccent],
                  onPressed: () {
                    Navigator.pop(context);
                    if (onConfirm != null) onConfirm();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}