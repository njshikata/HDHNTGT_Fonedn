import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/device/ESP_2/DTO/LightCommandRequest.dart';
import 'package:fonend_nhug/api/device/ESP_2/home_api.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/AlarmCommandRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/ChangePinRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/DisplayConfigRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DieuKhien/DoorCommandRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/device_api.dart';
import 'package:fonend_nhug/screen/cart_button/AppButton.dart';
import 'package:fonend_nhug/screen/cart_button/AppDialog.dart';
import 'package:fonend_nhug/screen/cart_button/AppTextField.dart';
import 'package:fonend_nhug/screen/responsive.dart';

import '../../api/device/ESP_2/DTO/OledTextRequest.dart';

class DieuKhien extends StatefulWidget {
  // Khai báo các địa chỉ MAC riêng biệt
  final String securityMac; // Dùng cho: Cửa, Đổi PIN (ESP1)
  final String homeMac;     // Dùng cho: Đèn, LCD (ESP2)

  const DieuKhien({
    super.key,
    this.securityMac = "F4:65:0B:BF:95:78", // MAC ESP1
    this.homeMac = "28:05:A5:30:B5:E4",   // MAC ESP2
  });

  @override
  State<DieuKhien> createState() => _DieuKhienState();
}

class _DieuKhienState extends State<DieuKhien> {
  final TextEditingController _lcdController = TextEditingController();
  final TextEditingController _oldPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();

  // 🔥 THÊM VÀO ĐẦU _DieuKhienState
  final TextEditingController _oledController = TextEditingController(); // Controller cho OLED
  bool _isOledTextLoading = false; // Trạng thái loading của OLED

  bool _isCustomMode = false;
  bool _isDoorLoading = false;
  bool _isAlarmLoading = false;
  bool _isLCDLoading = false;
  bool _isPinLoading = false;

  bool _isHomeLightLoading = false;

  void _showStatus(String message, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      ),
    );
  }
  Future<void> _showPasswordDialog(BuildContext context, Function(String) onConfirm) async {
    final TextEditingController _pinController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A), // Nền tối
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Xác nhận mã PIN",
            style: TextStyle(color: Colors.cyanAccent, fontSize: 18, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Vui lòng nhập mật khẩu để mở cửa",
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 15),
            AppTextField(
              controller: _pinController,
              hintText: "Nhập 6 số PIN",
              isPassword: true,
              icon: Icons.lock_outline,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy", style: TextStyle(color: Colors.white38)),
          ),
          // SỬA Ở ĐÂY: Tăng width từ 100 lên 130 hoặc bỏ hẳn SizedBox
          SizedBox(
            width: 130, // Tăng lên một chút để không bị tràn
            child: AppButton(
              text: "Xác nhận",
              onPressed: () {
                onConfirm(_pinController.text);
                Navigator.pop(context);
              },
            ),
          ),
        ],
        // THÊM DÒNG NÀY để các nút cách viền đẹp hơn
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = Responsive.isDesktop(context);
    final double horizontalPadding = isDesktop ? 40.0 : 16.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 30),

            // --- TRONG HÀM build ---
            isDesktop
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildActionSection()), // ESP1 (Cửa/Còi)
                const SizedBox(width: 20),
                Expanded(child: _buildHomeActionSection()), // 🔥 THÊM MỚI: ESP2 (Đèn nhà)
                const SizedBox(width: 20),
                Expanded(child: _buildSecuritySection()), // ESP1 (Mã PIN)
              ],
            )
                : Column(
              children: [
                _buildActionSection(),
                const SizedBox(height: 20),
                _buildHomeActionSection(), // 🔥 THÊM MỚI: ESP2 (Đèn nhà)
                const SizedBox(height: 20),
                _buildSecuritySection(),
              ],
            ),

            const SizedBox(height: 20),
            _buildLCDSection(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
  Widget _buildHomeActionSection() {
    return _buildGroupWrapper(
      title: "Thiết bị trong nhà (ESP2)",
      icon: Icons.home_repair_service_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- PHẦN ĐÈN ---
          const Text("ĐÈN TRẮNG CHIẾU SÁNG (PIN 32)",
              style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: "Bật Đèn",
                  icon: Icons.wb_sunny_rounded,
                  gradientColors: [Colors.white70, Colors.white],
                  isLoading: _isHomeLightLoading,
                  onPressed: () => _handleHomeLight("ON"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: "Tắt Đèn",
                  icon: Icons.power_settings_new_rounded,
                  gradientColors: [Colors.grey.shade800, Colors.black],
                  isLoading: _isHomeLightLoading,
                  onPressed: () => _handleHomeLight("OFF"),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(color: Colors.white10, thickness: 1),
          ),

          // --- PHẦN OLED ---
          const Text("MÀN HÌNH OLED (21, 22)",
              style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          AppTextField(
            controller: _oledController,
            hintText: "Nhập chữ hiện lên OLED...",
            icon: Icons.edit_note_rounded,
          ),
          const SizedBox(height: 12),
          AppButton(
            text: "Gửi lên OLED",
            icon: Icons.vibration_rounded, // Hoặc Icons.send
            isLoading: _isOledTextLoading,
            onPressed: _handleUpdateOLED,
          ),

          const SizedBox(height: 10),
          Text("MAC: ${widget.homeMac}",
              style: const TextStyle(color: Colors.white24, fontSize: 10)),
        ],
      ),
    );
  }
  // 🔥 THÊM HÀM NÀY VÀO PHẦN LOGIC API
  Future<void> _handleUpdateOLED() async {
    if (_oledController.text.isEmpty) {
      _showStatus("Vui lòng nhập nội dung OLED!", true);
      return;
    }

    setState(() => _isOledTextLoading = true);
    try {
      // Gọi API của ESP2
      final result = await HomeApi.updateOledText(OledTextRequest(
        macAddress: widget.homeMac, // Dùng đúng MAC của con trong nhà
        text: _oledController.text,
      ));

      _showStatus(result, false);
      _oledController.clear(); // Xóa text sau khi gửi thành công
      FocusScope.of(context).unfocus(); // Ẩn bàn phím
    } catch (e) {
      _showStatus("Lỗi OLED: $e", true);
    } finally {
      setState(() => _isOledTextLoading = false);
    }
  }
  Future<void> _handleHomeLight(String cmd) async {
    setState(() => _isHomeLightLoading = true);
    try {
      // 🔥 Gọi đúng HomeApi cho con ESP thứ 2
      final result = await HomeApi.controlLight(LightCommandRequest(
        macAddress: widget.homeMac,
        command: cmd,
      ));

      _showStatus(result, false); // Hiện thông báo "Đèn đã chuyển thành ON/OFF"
    } catch (e) {
      _showStatus("Lỗi điều khiển đèn nhà: $e", true);
    } finally {
      setState(() => _isHomeLightLoading = false);
    }
  }
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "TRUNG TÂM ĐIỀU KHIỂN",
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.cyanAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            "ID: ${widget.securityMac}",
            style: const TextStyle(color: Colors.cyanAccent, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  // KHỐI 1: ĐIỀU KHIỂN THIẾT BỊ (CỬA & ĐÈN)
  Widget _buildActionSection() {
    return _buildGroupWrapper(
      title: "Thiết bị chấp hành",
      icon: Icons.settings_remote_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- CỬA ---
          const Text("HỆ THỐNG CỬA", style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: "Mở Cửa",
                  icon: Icons.door_back_door,
                  isLoading: _isDoorLoading,
                  onPressed: () => _handleDoor("CMD_DOOR_OPEN"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: "Đóng Cửa",
                  icon: Icons.door_back_door,
                  gradientColors: [Colors.orangeAccent, Colors.redAccent],
                  isLoading: _isDoorLoading,
                  onPressed: () => _handleDoor("CMD_DOOR_CLOSE"),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(color: Colors.white10, thickness: 1),
          ),

          // --- ĐÈN & BÁO ĐỘNG ---
          const Text("ĐÈN & CÒI BÁO ĐỘNG (PIN 17)", style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: "Bật Đèn",
                  icon: Icons.lightbulb,
                  gradientColors: [Colors.yellow, Colors.orange],
                  isLoading: _isAlarmLoading,
                  onPressed: () => _handleAlarm("ON"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: "Tắt Đèn",
                  icon: Icons.lightbulb_outline,
                  gradientColors: [Colors.blueGrey, Colors.black87],
                  isLoading: _isAlarmLoading,
                  onPressed: () => _handleAlarm("OFF"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KHỐI 2: TÙY CHỈNH LCD
  Widget _buildLCDSection() {
    return _buildGroupWrapper(
      title: "Cấu hình màn hình LCD",
      icon: Icons.monitor_rounded,
      child: Column(
        children: [
          Row(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Chế độ tùy chỉnh", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                  Text("Ghi đè nội dung hệ thống", style: TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
              const Spacer(),
              Switch(
                value: _isCustomMode,
                activeColor: Colors.cyanAccent,
                onChanged: (val) => setState(() => _isCustomMode = val),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppTextField(
            controller: _lcdController,
            hintText: "Nhập nội dung muốn hiển thị...",
            labelText: "Nội dung dòng chữ",
            icon: Icons.text_fields_rounded,
          ),
          const SizedBox(height: 15),
          AppButton(
            text: "Cập nhật LCD",
            icon: Icons.send_rounded,
            isLoading: _isLCDLoading,
            onPressed: _handleUpdateLCD,
          ),
        ],
      ),
    );
  }

  // KHỐI 3: BẢO MẬT
  Widget _buildSecuritySection() {
    return _buildGroupWrapper(
      title: "Bảo mật & Mã PIN",
      icon: Icons.admin_panel_settings_rounded,
      child: Column(
        children: [
          AppTextField(
            controller: _oldPinController,
            hintText: "Nhập mã PIN hiện tại",
            icon: Icons.password_rounded,
            isPassword: true,
            keyboardType: TextInputType.number,
          ),
          AppTextField(
            controller: _newPinController,
            hintText: "Nhập mã PIN mới (6 số)",
            icon: Icons.fiber_new_rounded,
            isPassword: true,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 15),
          AppButton(
            text: "Thay đổi mã PIN",
            icon: Icons.security_update_good_rounded,
            gradientColors: [Colors.blueGrey, Colors.indigo],
            isLoading: _isPinLoading,
            onPressed: _handleChangePin,
          ),
        ],
      ),
    );
  }

  Widget _buildGroupWrapper({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.cyanAccent, size: 22),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 25),
          child,
        ],
      ),
    );
  }

  // --- LOGIC API ---

  // 1. Hàm điều hướng: Kiểm tra xem có cần hỏi Pass không
  Future<void> _handleDoor(String cmd) async {
    if (cmd == "CMD_DOOR_OPEN") {
      // Nếu Mở cửa -> Hiện Dialog nhập PIN
      await _showPasswordDialog(context, (pin) {
        _executeDoorApi(cmd, pin);
      });
    } else {
      // Nếu Đóng cửa -> Chạy luôn không cần PIN
      _executeDoorApi(cmd, null);
    }
  }

  // Trong class _DieuKhienState của bạn:

  Future<void> _executeDoorApi(String cmd, String? pin) async {
    setState(() => _isDoorLoading = true);
    try {
      await DeviceApi.sendDoorCommand(DoorCommandRequest(
        macAddress: widget.securityMac,
        command: cmd,
        password: pin,
      ));

      _showStatus("Thành công!", false);
    } catch (e) {
      // Xử lý chuỗi để lấy nội dung sạch
      String rawMsg = e.toString();
      // Loại bỏ tiền tố "Exception: " nếu có
      String cleanMsg = rawMsg.startsWith("Exception: ")
          ? rawMsg.replaceFirst("Exception: ", "")
          : rawMsg;

      // LUÔN HIỆN DIALOG CHO ĐẸP (Thay vì cái bảng đỏ lòm)
      AppDialog.show(
        context: context,
        isError: true,
        title: "THÔNG BÁO BẢO MẬT",
        message: cleanMsg,
      );
    } finally {
      setState(() => _isDoorLoading = false);
    }
  }

  Future<void> _handleAlarm(String cmd) async {
    setState(() => _isAlarmLoading = true);
    try {
      await DeviceApi.sendAlarmCommand(AlarmCommandRequest(macAddress: widget.securityMac, command: cmd));
      _showStatus("Hệ thống báo động: ${cmd == 'ON' ? 'ĐÃ BẬT' : 'ĐÃ TẮT'}", false);
    } catch (e) {
      _showStatus("Lỗi: $e", true);
    } finally {
      setState(() => _isAlarmLoading = false);
    }
  }

  Future<void> _handleUpdateLCD() async {
    if (_lcdController.text.isEmpty) {
      _showStatus("Vui lòng nhập nội dung!", true);
      return;
    }
    setState(() => _isLCDLoading = true);
    try {
      await DeviceApi.updateDisplay(DisplayConfigRequest(
        macAddress: widget.securityMac,
        isCustomMode: _isCustomMode,
        text: _lcdController.text,
      ));
      _showStatus("Đã gửi nội dung lên màn hình LCD", false);
    } catch (e) {
      _showStatus("Lỗi: $e", true);
    } finally {
      setState(() => _isLCDLoading = false);
    }
  }

  Future<void> _handleChangePin() async {
    if (_oldPinController.text.length != 6 || _newPinController.text.length != 6) {
      _showStatus("Mã PIN phải đủ 6 chữ số!", true);
      return;
    }
    setState(() => _isPinLoading = true);
    try {
      await DeviceApi.changePassword(ChangePinRequest(
        macAddress: widget.securityMac,
        oldPin: _oldPinController.text,
        newPin: _newPinController.text,
      ));
      _showStatus("Thay đổi mã PIN thành công!", false);
      _oldPinController.clear();
      _newPinController.clear();
    } catch (e) {
      _showStatus("Lỗi: $e", true);
    } finally {
      setState(() => _isPinLoading = false);
    }
  }
}