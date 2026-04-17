import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/device/Api_thietbi.dart';
import 'package:fonend_nhug/api/device/device_model.dart';
import 'package:fonend_nhug/screen/Sreen_Data/Mapper/_HomeDayDuState.dart';
import 'package:fonend_nhug/screen/cart_button/AppCard.dart';
import 'package:fonend_nhug/screen/responsive.dart';
import 'Mapper/value_mapper.dart';

class HomeDayDu extends StatefulWidget {
  final List<DeviceSnapshot> devices;
  final bool isLoading;

  const HomeDayDu({
    super.key,
    required this.devices,
    required this.isLoading,
  });

  @override
  State<HomeDayDu> createState() => _HomeDayDuState();
}

class _HomeDayDuState extends State<HomeDayDu> {
  List<DeviceSnapshot> devices = [];
  bool isLoading = true;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    devices = widget.devices;
    isLoading = widget.isLoading;
    loadData();
    timer = Timer.periodic(const Duration(seconds: 5), (t) {
      if (mounted) loadData();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> loadData() async {
    try {
      final data = await API_ThietBI.getAllDevices();
      if (!mounted) return;
      setState(() {
        devices = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  // 🔥 Tìm thiết bị trong mảng theo MAC Address
  DeviceSnapshot? findDevice(String mac) {
    try {
      return devices.firstWhere((d) => d.macAddress == mac);
    } catch (_) {
      return null;
    }
  }

  DeviceComponent? getComp(DeviceSnapshot d, String name) {
    try {
      return d.components.firstWhere((e) => e.componentName == name);
    } catch (_) {
      return null;
    }
  }

  // 🔥 LOGIC PHÂN MỨC GAS (Chỉ lấy chữ & màu)
  Map<String, dynamic> getGasLevel(String? val) {
    int v = int.tryParse(val ?? '0') ?? 0;
    if (v < 800) return {"txt": "Không khí sạch", "clr": Colors.greenAccent};
    if (v < 1500) return {"txt": "Có mùi lạ", "clr": Colors.yellowAccent};
    if (v < 3000) return {"txt": "Nồng độ cao", "clr": Colors.orangeAccent};
    return {"txt": "RÒ RỈ NGUY HIỂM", "clr": Colors.redAccent};
  }

  // 🔥 LOGIC PHÂN MỨC LỬA (Chỉ lấy chữ & màu)
  Map<String, dynamic> getFireLevel(String? val) {
    int v = int.tryParse(val ?? '4095') ?? 4095;
    if (v > 3500) return {"txt": "An toàn", "clr": Colors.greenAccent};
    if (v > 1500) return {"txt": "Nhiệt độ cao", "clr": Colors.orangeAccent};
    return {"txt": "CÓ HỎA HOẠN!", "clr": Colors.redAccent};
  }

  @override
  Widget build(BuildContext context) {
    final gridCount = Responsive.getGridCount(context);
    final isDesktop = Responsive.isDesktop(context);
    final aspectRatio = isDesktop ? 1.4 : 1.2;

    // 🔥 Cố định 2 con ESP
    final espSecurity = findDevice("F4:65:0B:BF:95:78");
    final espHome = findDevice("70:4B:CA:6F:4C:6C");

    return isLoading
        ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
        : RefreshIndicator(
      onRefresh: loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 1400 : double.infinity),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: [
                  // 🛡️ KHỐI 1: HỆ THỐNG AN NINH (CỐ ĐỊNH Ở TRÊN)
                  if (espSecurity != null)
                    _buildDeviceWrapper(
                      device: espSecurity,
                      gridCount: gridCount,
                      aspectRatio: aspectRatio,
                      child: _buildSecurityGrid(espSecurity),
                    ),

                  const SizedBox(height: 10),

                  // 🏠 KHỐI 2: THIẾT BỊ TRONG NHÀ (CỐ ĐỊNH Ở DƯỚI)
                  if (espHome != null)
                    _buildDeviceWrapper(
                      device: espHome,
                      gridCount: gridCount,
                      aspectRatio: aspectRatio,
                      child: _buildHomeGrid(espHome),
                    ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET XÂY DỰNG KHUNG BAO NGOÀI ---
  Widget _buildDeviceWrapper({
    required DeviceSnapshot device,
    required int gridCount,
    required double aspectRatio,
    required List<Widget> child,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hub_rounded, color: device.isOnline ? Colors.cyanAccent : Colors.redAccent, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  device.deviceName,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildStatusBadge(device.isOnline),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: gridCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: aspectRatio,
            children: child,
          ),
        ],
      ),
    );
  }

  // --- GRID CHO ESP AN NINH ---
  List<Widget> _buildSecurityGrid(DeviceSnapshot d) {
    bool isOpen = d.doorStatus.toUpperCase().contains("OPEN");
    final motion = getComp(d, "CHUYEN_DONG_PIR");
    final ir = getComp(d, "HANG_RAO_IR");
    final asset = getComp(d, "BAO_VE_TAI_SAN");
    final vibra = getComp(d, "RUNG_LAC");

    return [
      buildDeviceCard(
        context: context,
        title: "Trạng thái Cửa",
        value: isOpen ? "ĐANG MỞ" : "ĐANG ĐÓNG",
        icon: isOpen ? Icons.door_front_door_outlined : Icons.door_front_door,
        color: isOpen ? Colors.orangeAccent : Colors.greenAccent,
      ),
      buildDeviceCard(
        context: context,
        title: "Còi Báo Động",
        value: d.alarmStatus == "ON" ? "ĐANG HÚ" : "Đã tắt",
        icon: d.alarmStatus == "ON" ? Icons.campaign : Icons.volume_off,
        color: d.alarmStatus == "ON" ? Colors.redAccent : Colors.blueGrey,
      ),
      buildDeviceCard(
        context: context,
        title: "Xâm nhập (PIR)",
        value: motion?.latestValue == "YES" ? "CÓ NGƯỜI" : "An toàn",
        icon: Icons.person_search,
        color: motion?.latestValue == "YES" ? Colors.redAccent : Colors.greenAccent,
      ),
      buildDeviceCard(
        context: context,
        title: "Hàng rào IR",
        value: ir?.latestValue == "YES" ? "BỊ CHẶN" : "Bình thường",
        icon: Icons.settings_ethernet,
        color: ir?.latestValue == "YES" ? Colors.redAccent : Colors.tealAccent,
      ),
      buildDeviceCard(
        context: context,
        title: "An ninh tài sản",
        value: asset?.latestValue == "STOLEN!!!" ? "MẤT TRỘM" : "An toàn",
        icon: (asset?.latestValue == "STOLEN!!!") ? Icons.gpp_bad : Icons.verified_user,
        color: (asset?.latestValue == "STOLEN!!!") ? Colors.redAccent : Colors.lightBlueAccent,
      ),
      buildDeviceCard(
        context: context,
        title: "Cảm biến Rung",
        value: vibra?.latestValue == "YES" ? "RUNG ĐỘNG" : "Ổn định",
        icon: Icons.vibration,
        color: vibra?.latestValue == "YES" ? Colors.redAccent : Colors.cyanAccent,
      ),
    ];
  }

  // --- GRID CHO ESP TRONG NHÀ ---
  List<Widget> _buildHomeGrid(DeviceSnapshot d) {
    final temp = getComp(d, "NHIET_DO");
    final humi = getComp(d, "DO_AM");
    final fire = getComp(d, "CAM_BIEN_LUA");
    final gas = getComp(d, "CAM_BIEN_GAS");
    final light = getComp(d, "BONG_DEN_TRANG");

    final gasStyle = getGasLevel(gas?.latestValue);
    final fireStyle = getFireLevel(fire?.latestValue);

    return [
      buildDeviceCard(
        context: context,
        title: "Nhiệt độ",
        value: ValueMapper.temp(temp?.latestValue),
        unit: "°C",
        icon: Icons.thermostat,
        color: Colors.orange,
      ),
      buildDeviceCard(
        context: context,
        title: "Độ ẩm",
        value: humi?.latestValue ?? "--",
        unit: "%",
        icon: Icons.water_drop,
        color: Colors.blueAccent,
      ),
      buildDeviceCard(
        context: context,
        title: "Cảnh báo Cháy",
        value: fireStyle['txt'],
        icon: Icons.local_fire_department,
        color: fireStyle['clr'],
      ),
      buildDeviceCard(
        context: context,
        title: "Cảnh báo Gas",
        value: gasStyle['txt'],
        icon: Icons.cloud,
        color: gasStyle['clr'],
      ),
      buildDeviceCard(
        context: context,
        title: "Đèn Chiếu Sáng",
        value: (light?.latestValue == "ON") ? "ĐANG BẬT" : "ĐANG TẮT",
        icon: (light?.latestValue == "ON") ? Icons.lightbulb : Icons.lightbulb_outline,
        color: (light?.latestValue == "ON") ? Colors.yellowAccent : Colors.grey,
      ),
    ];
  }

  Widget _buildStatusBadge(bool isOnline) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOnline ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isOnline ? Colors.greenAccent : Colors.redAccent, width: 0.5),
      ),
      child: Text(
        isOnline ? "ONLINE" : "OFFLINE",
        style: TextStyle(color: isOnline ? Colors.greenAccent : Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}