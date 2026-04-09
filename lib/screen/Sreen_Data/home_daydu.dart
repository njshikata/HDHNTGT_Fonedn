import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_extra.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_snapshot.dart';
import 'package:fonend_nhug/api/device/thongtinchung/device_api.dart';
import 'package:fonend_nhug/api/device/thongtinchung/DTO/device_log_response.dart';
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
    loadData();

    // 🔥 Auto refresh 5s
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
      final data = await DeviceApi.getAllDevices();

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

  // 🔥 Lấy component an toàn
  DeviceLogResponse? getComp(DeviceSnapshot d, String name) {
    try {
      return d.components.firstWhere((e) => e.componentName == name);
    } catch (_) {
      return null;
    }
  }

  // 🔥 Parse nhiệt độ đẹp
  String parseTemp(String? value) {
    if (value == null || value.contains("nan")) return "--";
    final parts = value.split(",");
    return parts.isNotEmpty
        ? parts[0].replaceAll("C", "").trim()
        : "--";
  }


  @override
  Widget build(BuildContext context) {
    final gridCount = Responsive.getGridCount(context);
    final isDesktop = Responsive.isDesktop(context);

    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
      onRefresh: loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 1400 : double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 24 : 12,
                vertical: 12,
              ),
              child: Column(
                children: devices.map((d) {
                  // 🔥 FIX QUAN TRỌNG: lấy extra
                  // 🔥 COMPONENT
                  final temp = getComp(d, "DHT_SENSOR");
                  final doorLog = getComp(d, "TRANG_THAI_CUA");
                  bool isOpen = d.doorStatus.contains("OPEN") || (doorLog?.latestValue ?? "").contains("OPEN");
                  // 🔥 CẬP NHẬT LẠI DANH SÁCH COMPONENT ĐÚNG TÊN TỪ JSON
                  final fire = getComp(d, "CAM_BIEN_LUA");
                  final gas = getComp(d, "CAM_BIEN_GAS");
                  final motion = getComp(d, "CHUYEN_DONG_PIR");
                  final asset = getComp(d, "BAO_VE_TAI_SAN");
                  final irBlocked = getComp(d, "HANG_RAO_IR");
                  final vibration = getComp(d, "RUNG_LAC");

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🔹 HEADER
                        Row(
                          children: [
                            Icon(Icons.devices,
                                color: d.isOnline
                                    ? Colors.green
                                    : Colors.red),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                d.deviceName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: d.isOnline
                                    ? Colors.green.withOpacity(0.2)
                                    : Colors.red.withOpacity(0.2),
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                d.isOnline ? "ONLINE" : "OFFLINE",
                                style: TextStyle(
                                  color: d.isOnline
                                      ? Colors.green
                                      : Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 15),

                        // 🔹 GRID
                        // 🔹 GRID
                        GridView.count(
                          crossAxisCount: gridCount,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: isDesktop ? 1.4 : 1.2,
                          children: [
                            // 🏠 TRƯỜNG HỢP 1: NẾU LÀ ESP2 (TRONG NHÀ - MAC của bác)
                            if (d.macAddress == "28:05:A5:30:B5:E4") ...[
                              buildDeviceCard(
                                context: context,
                                title: "Nhiệt độ",
                                value: ValueMapper.temp(temp?.latestValue),
                                unit: "°C",
                                icon: Icons.thermostat,
                                color: Colors.orange,
                              ),
                              // Thêm Card Độ ẩm (Vì ESP2 có DHT)
                              buildDeviceCard(
                                context: context,
                                title: "Độ ẩm",
                                value: getComp(d, "DO_AM")?.latestValue ?? "--",
                                unit: "%",
                                icon: Icons.water_drop,
                                color: Colors.blueAccent,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Đèn Trắng",
                                value: isOpen ? "ĐANG BẬT" : "ĐANG TẮT", // isOpen lấy từ doorStatus
                                icon: isOpen ? Icons.lightbulb : Icons.lightbulb_outline,
                                color: isOpen ? Colors.white : Colors.grey,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Màn hình OLED",
                                value: d.lcdText.isEmpty ? "--" : d.lcdText,
                                icon: Icons.screenshot_monitor,
                                color: Colors.cyan,
                              ),
                            ]

                            // 🛡️ TRƯỜNG HỢP 2: NẾU LÀ ESP1 (AN NINH - CÒN LẠI)
                            else ...[
                              buildDeviceCard(
                                context: context,
                                title: "Cửa Cổng",
                                value: isOpen ? "ĐANG MỞ" : "ĐANG ĐÓNG",
                                icon: isOpen ? Icons.door_front_door_outlined : Icons.door_front_door,
                                color: isOpen ? Colors.green : Colors.orange,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Còi Báo Động",
                                value: d.alarmStatus,
                                icon: d.alarmStatus == "ON" ? Icons.campaign : Icons.volume_off,
                                color: d.alarmStatus == "ON" ? Colors.red : Colors.grey,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "An ninh tài sản",
                                value: asset?.latestValue ?? "--",
                                icon: (asset?.latestValue == "STOLEN!!!") ? Icons.gpp_bad : Icons.verified_user,
                                color: (asset?.latestValue == "STOLEN!!!") ? Colors.redAccent : Colors.blueAccent,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Chuyển động",
                                value: motion?.latestValue == "YES" ? "Có người" : "Không",
                                icon: motion?.latestValue == "YES" ? Icons.directions_run : Icons.sensors,
                                color: motion?.latestValue == "YES" ? Colors.red : Colors.green,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Cảm biến Lửa",
                                value: fire?.latestValue ?? "--",
                                icon: Icons.local_fire_department,
                                color: (fire?.isAlarm ?? false) ? Colors.red : Colors.orange,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Cảm biến Gas",
                                value: gas?.latestValue ?? "--",
                                icon: Icons.cloud,
                                color: (gas?.isAlarm ?? false) ? Colors.red : Colors.blue,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Hàng rào IR",
                                value: irBlocked?.latestValue == "YES" ? "Bị chặn!" : "Bình thường",
                                icon: Icons.settings_ethernet,
                                color: irBlocked?.latestValue == "YES" ? Colors.red : Colors.green,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "Độ rung",
                                value: vibration?.latestValue == "YES" ? "Có rung động!" : "Ổn định",
                                icon: Icons.vibration,
                                color: vibration?.latestValue == "YES" ? Colors.red : Colors.teal,
                              ),
                              buildDeviceCard(
                                context: context,
                                title: "LCD Cổng",
                                value: d.lcdText.isEmpty ? "--" : d.lcdText,
                                icon: Icons.text_fields,
                                color: Colors.cyan,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}