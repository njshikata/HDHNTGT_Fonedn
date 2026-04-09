import 'package:flutter/material.dart';

class AppCheckbox extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const AppCheckbox({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05), // Cùng độ trong suốt với TextField
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: value
              ? Colors.cyanAccent.withOpacity(0.5) // Sáng lên khi được chọn
              : Colors.white.withOpacity(0.1),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Theme(
                data: ThemeData(
                  unselectedWidgetColor: Colors.white.withOpacity(0.5),
                ),
                child: Checkbox(
                  value: value,
                  onChanged: onChanged,
                  activeColor: Colors.cyanAccent,
                  checkColor: Colors.black, // Màu dấu tích đen cho nổi trên nền Cyan
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                  side: BorderSide(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: value ? Colors.cyanAccent : Colors.white.withOpacity(0.7),
                    fontSize: 16,
                    fontWeight: value ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}