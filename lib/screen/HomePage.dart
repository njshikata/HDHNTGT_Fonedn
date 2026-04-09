import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Phải có cái này để Rung
import 'package:fonend_nhug/api/device/thongtinchung/DTO/MailSettingsRequest.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_extra.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_snapshot.dart';
import 'package:fonend_nhug/api/device/thongtinchung/device_api.dart';
import 'package:fonend_nhug/screen/Sreen_Data/ChatBot.dart';
import 'package:fonend_nhug/screen/Sreen_Data/DieuKhien.dart';
import 'package:fonend_nhug/screen/cart_button/SecurityCarousel.dart';
import 'package:fonend_nhug/screen/narbar_flooter/app_footer.dart';
import 'package:fonend_nhug/screen/narbar_flooter/app_navbar.dart';
import 'package:fonend_nhug/screen/Sreen_Data/home_daydu.dart';
import 'package:fonend_nhug/screen/cart_button/AppDialog.dart';

import '../api/device/coi/BuzzerSystemRequest.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int currentIndex = 0;
  bool _isUpdatingMail = false; // 🔥 Khóa để chặn Timer ghi đè khi đang nhấn Checkbox Mail
  // --- DATA STATE ---
  List<DeviceSnapshot> devices = [];
  Map<String, DeviceExtra> extraMap = {};
  bool isLoading = true;
  Timer? dataTimer;

  // --- SECURITY STATE ---
  bool isIntruderEnabled = false;
  bool isAssetEnabled = false;
  bool isSoundEnabled = true;

  bool isAlarming = false;
  bool showRedFlash = false;
  bool isDialogSilenced = false;
  Timer? flashTimer;
  Timer? dialogRepeatTimer;

  bool isIntruderMailEnabled = false; // Cờ mail xâm nhập
  bool isAssetMailEnabled = false;    // Cờ mail mất trộm

  // --- SECURITY STATE ---
  @override
  void initState() {
    super.initState();
    _startSystem();
  }

  @override
  void dispose() {
    dataTimer?.cancel();
    flashTimer?.cancel();
    dialogRepeatTimer?.cancel();
    super.dispose();
  }

  void _startSystem() {
    _fetchData();
    dataTimer = Timer.periodic(const Duration(seconds: 5), (t) => _fetchData());
  }

  // 1. Thêm biến khóa ở phần khai báo State
  bool _isUpdatingSound = false;

// 2. Sửa lại hàm _fetchData để nó né lúc đang cập nhật ra
  // --- TRONG _HomePageState ---

// 1. Hàm đồng bộ dữ liệu chuẩn (Sửa lại _fetchData)
  // 🔄 1. ĐỒNG BỘ DỮ LIỆU (Né lúc đang bấm nút)
  Future<void> _fetchData() async {
    if (_isUpdatingSound || _isUpdatingMail) return;

    try {
      final data = await DeviceApi.getAllDevices();
      if (data.isNotEmpty) {
        final secDevice = data.firstWhere(
                (d) => d.macAddress == "F4:65:0B:BF:95:78",
            orElse: () => data.first
        );

        if (!mounted) return;
        setState(() {
          devices = data;
          isSoundEnabled = secDevice.buzzerEnabled;
          isIntruderMailEnabled = secDevice.isIntruderMailEnabled;
          isAssetMailEnabled = secDevice.isAssetMailEnabled;
          isLoading = false;
        });
        _checkSecurity();
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }
// 🔑 2. XỬ LÝ GỬI MAIL (CÓ KHÓA CHỐNG NHẢY)
  Future<void> _handleMailUpdate() async {
    setState(() => _isUpdatingMail = true); // 🔐 Khóa Timer
    try {
      await DeviceApi.updateMailSettings(MailSettingsRequest(
        macAddress: "F4:65:0B:BF:95:78",
        intruderEnabled: isIntruderMailEnabled,
        assetEnabled: isAssetMailEnabled,
      ));
      _showStatus("Đã cập nhật cấu hình Mail", false);
    } catch (e) {
      _showStatus("Lỗi: $e", true);
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isUpdatingMail = false); // 🔓 Mở khóa
      });
    }
  }
// 2. Hàm xử lý API Mail (Dùng chung cho cả 2 loại)
  Future<void> _updateMailSettings() async {
    setState(() => _isUpdatingMail = true); // 🔥 BẬT KHÓA

    try {
      await DeviceApi.updateMailSettings(MailSettingsRequest(
        macAddress: "F4:65:0B:BF:95:78",
        intruderEnabled: isIntruderMailEnabled,
        assetEnabled: isAssetMailEnabled,
      ));
      _showStatus("Đã cập nhật cấu hình Mail", false);
    } catch (e) {
      _showStatus("Lỗi cấu hình Mail: $e", true);
    } finally {
      // Đợi 2 giây để Server cập nhật DB xong rồi mới cho phép Timer chạy lại
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isUpdatingMail = false); // 🔓 MỞ KHÓA
      });
    }
  }

// 🔥 XỬ LÝ BẬT/TẮT MAIL MẤT TRỘM
  Future<void> _handleAssetToggle(bool val) async {
    setState(() => isAssetMailEnabled = val);
    try {
      await DeviceApi.updateMailSettings(MailSettingsRequest(
        macAddress: "F4:65:0B:BF:95:78",
        intruderEnabled: isIntruderMailEnabled,
        assetEnabled: val,
      ));
      _checkSecurity();
    } catch (e) {
      setState(() => isAssetMailEnabled = !val);
      _showStatus("Lỗi cấu hình mail: $e", true);
    }
  }

// Hàm hiện thông báo nhanh
  void _showStatus(String msg, bool isError) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: isError ? Colors.red : Colors.green)
    );
  }
// 3. Sửa hàm _handleSoundToggle để bật khóa
  // 🔔 3. XỬ LÝ CÒI (CÓ KHÓA CHỐNG NHẢY)
  Future<void> _handleSoundToggle(bool val) async {
    setState(() {
      isSoundEnabled = val;
      _isUpdatingSound = true;
    });
    try {
      await DeviceApi.updateBuzzerSystem(BuzzerSystemRequest(
        macAddress: "F4:65:0B:BF:95:78",
        enabled: val,
      ));
    } catch (e) {
      setState(() => isSoundEnabled = !val);
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isUpdatingSound = false);
      });
    }
  }
  // --- LOGIC KIỂM TRA BÁO ĐỘNG ---
  void _checkSecurity() {
    bool hasMotion = false;
    bool hasTheft = false;

    // 1. Quét qua danh sách thiết bị để tìm cảm biến
    for (var d in devices) {
      // Tìm component Chuyển động và Tài sản (Khớp với tên trong Database của bác)
      final motion = d.components.where((e) => e.componentName == "CHUYEN_DONG_PIR").firstOrNull;
      final asset = d.components.where((e) => e.componentName == "BAO_VE_TAI_SAN").firstOrNull;

      if (motion?.latestValue == "YES") hasMotion = true;
      if (asset?.latestValue == "STOLEN!!!") hasTheft = true;
    }

    // 2. TRIGGER: Nếu (Bật nút Xâm nhập + Cảm biến báo YES) HOẶC (Bật nút Mất trộm + Cảm biến báo STOLEN)
    bool shouldTrigger = (isIntruderEnabled && hasMotion) || (isAssetEnabled && hasTheft);

    if (shouldTrigger) {
      _startAlarm(); // Kích hoạt hiệu ứng
    } else {
      _stopAlarm();  // Tắt hiệu ứng
    }
  }
  void _startAlarmEffects() {
    if (isAlarming) return; // Nếu đang báo rồi thì thôi
    setState(() => isAlarming = true);

    // A. Hiệu ứng Nháy đỏ + Rung nhẹ mỗi 500ms
    flashTimer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      setState(() => showRedFlash = !showRedFlash);
      if (showRedFlash) {
        HapticFeedback.lightImpact(); // Rung nhẹ máy
      }
    });

    // B. Hiệu ứng Dialog nhắc lại
    _triggerAlarmDialog();
  }

  void _triggerAlarmDialog() {
    if (!isAlarming || isDialogSilenced) return;

    AppDialog.show(
      context: context,
      isError: true,
      title: "🚨 CẢNH BÁO NGUY HIỂM",
      message: isIntruderEnabled ? "Phát hiện có người xâm nhập!" : "Cảnh báo mất trộm tài sản!",
      onConfirm: () {
        // Khi bấm OK: Chờ 30s mới báo lại Dialog
        setState(() => isDialogSilenced = true);
        Timer(const Duration(seconds: 30), () {
          if (mounted) setState(() => isDialogSilenced = false);
          _triggerAlarmDialog(); // Hết 30s, nếu vẫn còn trộm thì hiện lại
        });
      },
    );
  }

  void _stopAlarmEffects() {
    flashTimer?.cancel();
    setState(() {
      isAlarming = false;
      showRedFlash = false;
      isDialogSilenced = false;
    });
  }

  void _startAlarm() {
    if (isAlarming) return; // Nếu đang báo rồi thì thôi
    setState(() => isAlarming = true);

    // A. HIỆU ỨNG NHÁY ĐỎ + RUNG MÁY (500ms một lần)
    flashTimer = Timer.periodic(const Duration(milliseconds: 500), (t) {
      setState(() => showRedFlash = !showRedFlash);
      if (showRedFlash) {
        HapticFeedback.heavyImpact(); // Rung máy (Cần import services.dart)
      }
    });

    // B. HIỂN THỊ DIALOG CẢNH BÁO
    _triggerAlarmPopUp();
  }
  void _triggerAlarmPopUp() {
    // Chỉ hiện nếu đang báo động và không bị "khóa miệng" 30s
    if (!isAlarming || isDialogSilenced) return;

    AppDialog.show(
      context: context,
      isError: true,
      title: "🚨 CẢNH BÁO AN NINH",
      message: isIntruderEnabled ? "PHÁT HIỆN XÂM NHẬP TRÁI PHÉP!" : "CẢNH BÁO: TÀI SẢN BỊ DI CHUYỂN!",
      onConfirm: () {
        // Khi người dùng bấm OK: Chờ 30s sau mới cho phép hiện lại Dialog
        setState(() => isDialogSilenced = true);

        Timer(const Duration(seconds: 30), () {
          if (mounted) {
            setState(() => isDialogSilenced = false);
            // Sau 30s, nếu trộm vẫn còn thì nó lại tự hiện Dialog tiếp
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
    });
  }

  void _showAlarmPopUp() {
    AppDialog.show(
      context: context,
      isError: true,
      title: "🚨 CẢNH BÁO AN NINH",
      message: "Phát hiện xâm nhập hoặc mất trộm! Kiểm tra ngay!",
      onConfirm: () {
        // Tạm dừng hiện Dialog trong 30s nhưng màn hình VẪN nháy đỏ
        setState(() => isDialogSilenced = true);
        Timer(const Duration(seconds: 30), () {
          if (mounted) setState(() => isDialogSilenced = false);
        });
      },
    );
  }
// 🔥 HÀM XỬ LÝ BẬT/TẮT MAIL XÂM NHẬP (Intruder)
  Future<void> _handleIntruderMailToggle(bool val) async {
    // 1. Cập nhật UI ngay cho mượt
    setState(() => isIntruderEnabled = val);

    try {
      // 2. Gửi lệnh xuống Backend để "chốt" cờ gửi Mail Snapshot
      await DeviceApi.updateMailSettings(MailSettingsRequest(
        macAddress: "F4:65:0B:BF:95:78",
        intruderEnabled: val,
        assetEnabled: isAssetEnabled,
      ));

      // 3. Chạy kiểm tra cảm biến ngay để nếu có người là nháy đỏ luôn
      _checkSecurity();

    } catch (e) {
      // Nếu lỗi (mất mạng...) thì trả lại trạng thái cũ cho nút bấm
      setState(() => isIntruderEnabled = !val);
      _showStatus("Lỗi cấu hình Mail: $e", true);
    }
  }

// 🔥 HÀM XỬ LÝ BẬT/TẮT MAIL MẤT TRỘM (Asset)
  Future<void> _handleAssetMailToggle(bool val) async {
    setState(() => isAssetEnabled = val);
    try {
      await DeviceApi.updateMailSettings(MailSettingsRequest(
        macAddress: "F4:65:0B:BF:95:78",
        intruderEnabled: isIntruderEnabled,
        assetEnabled: val,
      ));
      _checkSecurity();
    } catch (e) {
      setState(() => isAssetEnabled = !val);
      _showStatus("Lỗi cấu hình Mail: $e", true);
    }
  }
  @override
  Widget build(BuildContext context) {
    // 🔥 TRUYỀN DATA XUỐNG HOME ĐỂ ĐỒNG BỘ
    final List<Widget> screens = [
      HomeDayDu(devices: devices, isLoading: isLoading),
      const DieuKhien(),
      const BaoDong(),
    ];

    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      appBar: AppNavbar(scaffoldKey: _scaffoldKey),
      drawer: _buildDrawer(),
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
                // Trong SecurityCarousel (Phần UI của bác)
                // Trong hàm build của _HomePageState
                SecurityCarousel(
                  isIntruder: isIntruderEnabled,      // Nút nháy đỏ 1
                  isAsset: isAssetEnabled,            // Nút nháy đỏ 2
                  isSound: isSoundEnabled,            // Nút còi
                  isIntruderMail: isIntruderMailEnabled, // Nút mail 1
                  isAssetMail: isAssetMailEnabled,       // Nút mail 2

                  onIntruderChanged: (v) {
                    setState(() => isIntruderEnabled = v!);
                    _checkSecurity();
                  },
                  onAssetChanged: (v) {
                    setState(() => isAssetEnabled = v!);
                    _checkSecurity();
                  },
                  onIntruderMailChanged: (v) {
                    setState(() => isIntruderMailEnabled = v!);
                    _handleMailUpdate(); // 🚀 Gọi API có khóa
                  },
                  onAssetMailChanged: (v) {
                    setState(() => isAssetMailEnabled = v!);
                    _handleMailUpdate(); // 🚀 Gọi API có khóa
                  },
                  onSoundChanged: (v) => _handleSoundToggle(v!),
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

          // LỚP PHỦ NHẤP NHÁY ĐỎ
          if (isAlarming)
            IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  color: showRedFlash ? Colors.red.withOpacity(0.25) : Colors.transparent,
                  border: showRedFlash ? Border.all(color: Colors.red, width: 8) : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.blue.shade900,
      child: Column(
        children: [
          const DrawerHeader(child: Center(child: Icon(Icons.security, size: 70, color: Colors.cyanAccent))),
          _drawerItem(Icons.dashboard, "Dashboard", () => _scaffoldKey.currentState?.closeDrawer()),
          const Spacer(),
          _drawerItem(Icons.logout, "Đăng xuất", () {}),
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