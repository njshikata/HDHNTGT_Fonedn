import 'package:flutter/material.dart';
import 'package:fonend_nhug/screen/cart_button/AppCheckbox.dart';

class SecurityCarousel extends StatelessWidget {
  final bool isIntruder;
  final bool isAsset;
  final bool isSound;
  // 🔥 Thêm 2 biến trạng thái Mail
  final bool isIntruderMail;
  final bool isAssetMail;

  final ValueChanged<bool?> onIntruderChanged;
  final ValueChanged<bool?> onAssetChanged;
  final ValueChanged<bool?> onSoundChanged;
  // 🔥 Thêm 2 hàm callback cho Mail
  final ValueChanged<bool?> onIntruderMailChanged;
  final ValueChanged<bool?> onAssetMailChanged;

  const SecurityCarousel({
    super.key,
    required this.isIntruder,
    required this.isAsset,
    required this.isSound,
    required this.isIntruderMail,
    required this.isAssetMail,
    required this.onIntruderChanged,
    required this.onAssetChanged,
    required this.onSoundChanged,
    required this.onIntruderMailChanged,
    required this.onAssetMailChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "BẢNG ĐIỀU KHIỂN AN NINH",
          style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2.0),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _item("Báo động Trộm", isIntruder, onIntruderChanged),
                const SizedBox(width: 12),
                _item("Báo động Đồ", isAsset, onAssetChanged),
                const SizedBox(width: 12),
                // 🔥 ĐÂY RỒI: 2 Checkbox gửi mail bác tìm đây
                _item("Mail Xâm nhập", isIntruderMail, onIntruderMailChanged),
                const SizedBox(width: 12),
                _item("Mail Mất trộm", isAssetMail, onAssetMailChanged),
                const SizedBox(width: 12),
                _item("Âm thanh", isSound, onSoundChanged),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _item(String title, bool value, ValueChanged<bool?> onChanged) {
    return Transform.scale(
      scale: 0.9,
      child: IntrinsicWidth(
        child: AppCheckbox(
          title: title,
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}