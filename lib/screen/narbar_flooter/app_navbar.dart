import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/login_register/auth_api.dart';
import 'package:fonend_nhug/screen/responsive.dart';

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> scaffoldKey; // Thêm key để điều khiển Scaffold

  const AppNavbar({super.key, required this.scaffoldKey});

  @override
  Size get preferredSize => const Size.fromHeight(70);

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
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          onPressed: () async {
            await AuthApi().logoutApi();
            Navigator.pushReplacementNamed(context, '/login');
          },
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