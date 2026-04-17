import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/login_register/auth_api.dart';
import 'package:fonend_nhug/screen/login_register/LoginScreen.dart';
import 'package:fonend_nhug/screen/responsive.dart';

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> scaffoldKey; // Thêm key để điều khiển Scaffold

  const AppNavbar({super.key, required this.scaffoldKey});

  @override
  Size get preferredSize => const Size.fromHeight(70);
  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận đăng xuất"),
        content: const Text("Bạn có chắc chắn muốn thoát khỏi hệ thống không?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Đóng dialog
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              // Đóng dialog trước
              Navigator.pop(context);

              // Hiển thị vòng xoay chờ (Loading)
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              try {
                // 1. Gọi API xóa Token trên server
                await AuthApi().logoutApi();

                // 2. Chuyển về màn hình Login và XÓA SẠCH lịch sử các trang trước
                if (context.mounted) {
                  try {
                    // 1. Gọi API xóa Token trên server
                    await AuthApi().logoutApi();

                    // 2. Chuyển về màn hình Login theo cách thủ công (MaterialPageRoute)
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()), // Gọi thẳng class LoginScreen
                            (route) => false, // Xóa sạch lịch sử các trang trước (Home,...)
                      );
                    }
                  } catch (e) {
                    // ... xử lý lỗi
                  }
                }
              } catch (e) {
                Navigator.pop(context); // Tắt loading nếu lỗi
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Lỗi đăng xuất: $e")),
                );
              }
            },
            child: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    bool isMobile = Responsive.isMobile(context);

    return AppBar(
      backgroundColor: Colors.blue.shade900.withOpacity(0.9),
      elevation: 5,
      // Nút mở Drawer cho Mobile
      leading: isMobile
          ? IconButton(
        icon: const Icon(Icons.menu, color: Colors.cyanAccent),
        onPressed: () => scaffoldKey.currentState?.openDrawer(),
      )
          : null,
      title: Row(
        children: [
          const Icon(Icons.security, color: Colors.cyanAccent),
          const SizedBox(width: 10),
          const Text("SMART HOME", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
      actions: isMobile
          ? null
          : [
        _navItem("Trang chủ", Icons.home, () {}),
        _navItem("Thiết bị", Icons.devices, () {}),
        _navItem("Nhật ký", Icons.history, () {}),
        _navItem("Kho (Admin)", Icons.inventory, () {}),
        const SizedBox(width: 20),
        // Trong phần actions:
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          onPressed: () => _handleLogout(context), // Gọi hàm xử lý chuyên nghiệp
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _navItem(String title, IconData icon, VoidCallback onTap) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white70, size: 20),
      label: Text(title, style: const TextStyle(color: Colors.white)),
    );
  }
}