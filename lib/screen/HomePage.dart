import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// 🔥 ĐÃ ĐỒNG BỘ THEO CẤU TRÚC MỚI
import 'package:fonend_nhug/api/device/Api_thietbi.dart';
import 'package:fonend_nhug/api/device/device_model.dart';

import 'package:fonend_nhug/api/login_register/auth_api.dart';
import 'package:fonend_nhug/screen/Sreen_Data/ChatBot.dart';
import 'package:fonend_nhug/screen/Sreen_Data/DieuKhien.dart';
import 'package:fonend_nhug/screen/cart_button/SecurityCarousel.dart';
import 'package:fonend_nhug/screen/login_register/LoginScreen.dart';
import 'package:fonend_nhug/screen/narbar_flooter/app_footer.dart';
import 'package:fonend_nhug/screen/narbar_flooter/app_navbar.dart';
import 'package:fonend_nhug/screen/Sreen_Data/home_daydu.dart';
import 'package:fonend_nhug/screen/cart_button/AppDialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int currentIndex = 0;

  // --- DATA STATE ---
  List<DeviceSnapshot> devices = [];
  bool isLoading = true;
  Timer? dataTimer;

  // --- SECURITY UI STATE (Cần tích checkbox) ---
  bool isIntruderEnabled = false;
  bool isAssetEnabled = false;

  // --- ALARM EFFECTS ---
  bool isAlarming = false;
  bool showRedFlash = false;
  bool isDialogSilenced = false;
  Timer? flashTimer;
  String alarmMessage = ""; // Lưu thông điệp cảnh báo động

  @override
  void initState() {
    super.initState();
    _startSystem();
  }

  @override
  void dispose() {
    dataTimer?.cancel();
    flashTimer?.cancel();
    super.dispose();
  }

  void _startSystem() {
    _fetchData();
    dataTimer = Timer.periodic(const Duration(seconds: 5), (t) => _fetchData());
  }

  Future<void> _fetchData() async {
    try {
      final data = await API_ThietBI.getAllDevices();
      if (!mounted) return;

      setState(() {
        devices = data;
        isLoading = false;
      });

      _checkSecurity();
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // 🛡️ 2. LOGIC KIỂM TRA BÁO ĐỘNG (Tích hợp Gas/Lửa tự động)
  void _checkSecurity() {
    bool hasMotion = false;
    bool hasTheft = false;
    bool hasFire = false;
    bool hasGas = false;

    for (var d in devices) {
      // 1. Lấy giá trị sensor
      final motion = d.getComponentValue("CHUYEN_DONG_PIR");
      final asset = d.getComponentValue("BAO_VE_TAI_SAN");
      final fireRaw = d.getComponentValue("CAM_BIEN_LUA");
      final gasRaw = d.getComponentValue("CAM_BIEN_GAS");

      // 2. Kiểm tra điều kiện
      if (motion == "YES") hasMotion = true;
      if (asset == "STOLEN!!!") hasTheft = true;

      // 🔥 Logic Gas/Lửa: Luôn chạy, không cần Checkbox
      int fireVal = int.tryParse(fireRaw) ?? 4095;
      int gasVal = int.tryParse(gasRaw) ?? 0;

      if (fireVal < 500) hasFire = true;   // Ngưỡng lửa nguy hiểm
      if (gasVal > 3000) hasGas = true;   // Ngưỡng Gas rò rỉ
    }

    // 3. Quyết định có Trigger báo động hay không
    // Cảnh báo CHÁY/GAS được ưu tiên cao nhất
    if (hasFire) {
      alarmMessage = "🚨 CẢNH BÁO: PHÁT HIỆN CÓ HỎA HOẠN!";
      _startAlarm();
    } else if (hasGas) {
      alarmMessage = "🚨 CẢNH BÁO: RÒ RỈ KHÍ GAS NGUY HIỂM!";
      _startAlarm();
    }
    // Cảnh báo Trộm/Tài sản chỉ trigger khi chủ nhà BẬT CHẾ ĐỘ GÁC
    else if (isIntruderEnabled && hasMotion) {
      alarmMessage = "🚨 CẢNH BÁO: PHÁT HIỆN XÂM NHẬP TRÁI PHÉP!";
      _startAlarm();
    } else if (isAssetEnabled && hasTheft) {
      alarmMessage = "🚨 CẢNH BÁO: TÀI SẢN ĐANG BỊ DI CHUYỂN!";
      _startAlarm();
    } else {
      _stopAlarm();
    }
  }

  void _startAlarm() {
    if (isAlarming) return;
    setState(() => isAlarming = true);

    flashTimer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      setState(() => showRedFlash = !showRedFlash);
      if (showRedFlash) HapticFeedback.heavyImpact();
    });

    _triggerAlarmPopUp();
  }

  void _triggerAlarmPopUp() {
    if (!isAlarming || isDialogSilenced) return;

    AppDialog.show(
      context: context,
      isError: true,
      title: "⚠️ CẢNH BÁO KHẨN CẤP",
      message: alarmMessage,
      onConfirm: () {
        setState(() => isDialogSilenced = true);
        Timer(const Duration(seconds: 30), () {
          if (mounted) {
            setState(() => isDialogSilenced = false);
            _triggerAlarmPopUp();
          }
        });
      },
    );
  }

  void _stopAlarm() {
    flashTimer?.cancel();
    setState(() {
      isAlarming = false;
      showRedFlash = false;
      isDialogSilenced = false;
      alarmMessage = "";
    });
  }

  void _handleLogout(BuildContext context) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F3D),
        title: const Text("Xác nhận", style: TextStyle(color: Colors.cyanAccent)),
        content: const Text("Bạn muốn đăng xuất khỏi hệ thống?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await AuthApi().logoutApi();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi đăng xuất")));
              }
            },
            child: const Text("Đăng xuất"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeDayDu(devices: devices, isLoading: isLoading),
      const DieuKhien(),
      const BaoDong(),
    ];

    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      appBar: AppNavbar(scaffoldKey: _scaffoldKey),
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade900, Colors.indigo.shade800, Colors.black],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 100),

                SecurityCarousel(
                  isIntruder: isIntruderEnabled,
                  isAsset: isAssetEnabled,
                  isSound: true,
                  isIntruderMail: false,
                  isAssetMail: false,
                  onIntruderChanged: (v) {
                    setState(() => isIntruderEnabled = v!);
                    _checkSecurity();
                  },
                  onAssetChanged: (v) {
                    setState(() => isAssetEnabled = v!);
                    _checkSecurity();
                  },
                  onIntruderMailChanged: (v) {},
                  onAssetMailChanged: (v) {},
                  onSoundChanged: (v) {},
                ),

                const SizedBox(height: 10),
                Expanded(child: screens[currentIndex]),

                AppFooter(
                  currentIndex: currentIndex,
                  onChange: (i) => setState(() => currentIndex = i),
                ),
              ],
            ),
          ),

          // LỚP PHỦ NHÁY ĐỎ TOÀN MÀN HÌNH
          if (isAlarming)
            IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  color: showRedFlash ? Colors.red.withOpacity(0.3) : Colors.transparent,
                  border: showRedFlash ? Border.all(color: Colors.red, width: 10) : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.blue.shade900,
      child: Column(
        children: [
          const DrawerHeader(child: Center(child: Icon(Icons.security, size: 70, color: Colors.cyanAccent))),
          _drawerItem(Icons.dashboard, "Dashboard", () => Navigator.pop(context)),
          const Spacer(),
          _drawerItem(Icons.logout, "Đăng xuất", () => _handleLogout(context)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }
}