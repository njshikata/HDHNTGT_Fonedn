import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fonend_nhug/screen/cart_button/AppCard.dart';

Widget buildDeviceCard({
  required BuildContext context, // 🔥 THÊM DÒNG NÀY
  required String title,
  required String value,
  required IconData icon,
  required Color color,
  String? unit,
}) {
  return AppCard(
    title: title,
    value: value,
    unit: unit,
    icon: icon,
    iconColor: color,
    onTap: () {
      showDialog(
        context: context,
        builder: (_) => _buildInfoDialog(
          context: context, // 🔥 truyền tiếp
          title: title,
          value: value,
          icon: icon,
          color: color,
        ),
      );
    },
  );
}
Widget _buildInfoDialog({
  required BuildContext context, // 🔥 THÊM
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return Dialog(
    backgroundColor: Colors.transparent,
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),

          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng"),
          )
        ],
      ),
    ),
  );
}