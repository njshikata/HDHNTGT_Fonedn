import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/admin/admin_api.dart';
import 'package:fonend_nhug/api/admin/UserAdminModel.dart';
import 'package:fonend_nhug/api/login_register/auth_api.dart';
import 'package:fonend_nhug/screen/login_register/LoginScreen.dart';
import 'package:fonend_nhug/screen/responsive.dart';

class AdminUserScreen extends StatefulWidget {
  const AdminUserScreen({super.key});

  @override
  State<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends State<AdminUserScreen> {
  final AdminApi _adminApi = AdminApi();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final _oldPinController = TextEditingController();
  final _newPinController = TextEditingController();
  String _selectedMac = "F4:65:0B:BF:95:78";

  List<UserAdminModel> _allUsers = [];
  List<UserAdminModel> _filteredUsers = [];
  bool _isLoading = true;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // --- LOGIC ĐĂNG XUẤT (VIP) ---
  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF161B22),
        title: const Text("Xác nhận đăng xuất", style: TextStyle(color: Colors.white)),
        content: const Text("Bạn có chắc chắn muốn thoát không?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context);
              showDialog(context: context, barrierDismissible: false, builder: (c) => const Center(child: CircularProgressIndicator()));
              try {
                await AuthApi().logoutApi();
                if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const LoginScreen()), (r) => false);
              } catch (e) {
                Navigator.pop(context);
                _showMsg("Lỗi: $e", Colors.red);
              }
            },
            child: const Text("Đăng xuất"),
          ),
        ],
      ),
    );
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final data = await _adminApi.getAllUsers();
    setState(() { _allUsers = data; _applySearch(); _isLoading = false; });
  }

  void _applySearch() {
    setState(() {
      _filteredUsers = _allUsers.where((u) {
        final q = _searchQuery.toLowerCase();
        return u.fullName.toLowerCase().contains(q) || u.gmail.toLowerCase().contains(q);
      }).toList();
    });
  }

  // 🔥 HÀM CẬP NHẬT QUYỀN (Dùng chung cho cả PC và Mobile)
  Future<void> _updatePermLocal(int userId, bool intruder, bool asset, bool door) async {
    setState(() {
      int idx = _allUsers.indexWhere((e) => e.id == userId);
      if (idx != -1) {
        _allUsers[idx] = UserAdminModel(
          id: _allUsers[idx].id, username: _allUsers[idx].username, fullName: _allUsers[idx].fullName,
          gmail: _allUsers[idx].gmail, enabled: _allUsers[idx].enabled, roles: _allUsers[idx].roles,
          isIntruderMailEnabled: intruder, isAssetMailEnabled: asset, isDoorMailEnabled: door,
        );
        _applySearch();
      }
    });
    // Gọi API ngầm
    await _adminApi.updateMailPermissions(userId, intruder, asset, door);
  }

  void _showMsg(String m, Color c) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: c, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    bool isDesktop = Responsive.isDesktop(context);
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF0A0C10),
      drawer: !isDesktop ? Drawer(child: _buildSidebarContent(context, isDrawer: true)) : null,
      body: Row(
        children: [
          if (isDesktop) Container(width: 270, child: _buildSidebarContent(context, isDrawer: false)),
          Expanded(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      children: [
                        _buildPinCard(isDesktop),
                        const SizedBox(height: 30),
                        _buildSearchBox(isDesktop),
                        const SizedBox(height: 20),
                        if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
                        else isDesktop ? _buildTablePC() : _buildListMobile(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- UI: SIDEBAR (FIX NÚT ĐÓNG) ---
  Widget _buildSidebarContent(BuildContext context, {required bool isDrawer}) {
    return Container(
      color: const Color(0xFF161B22),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
            color: Colors.cyanAccent.withOpacity(0.05),
            child: Column(
              children: [
                if (isDrawer) Align(alignment: Alignment.topRight, child: IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(context))),
                const Icon(Icons.admin_panel_settings, size: 80, color: Colors.cyanAccent),
                const SizedBox(height: 10),
                const Text("SECURITY ADMIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ],
            ),
          ),
          ListTile(leading: const Icon(Icons.people, color: Colors.cyanAccent), title: const Text("Người dùng", style: TextStyle(color: Colors.white)), onTap: () {}),
          const Spacer(),
          const Divider(color: Colors.white10),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text("Đăng xuất", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            onTap: () => _handleLogout(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --- UI: MOBILE (BẤM VÀO HIỆN MODAL - FIX DỮ LIỆU) ---
  Widget _buildListMobile() {
    return Column(
      children: _filteredUsers.map((u) => Card(
        color: const Color(0xFF161B22),
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.white10)),
        child: ListTile(
          onTap: () => _showUserActions(u),
          leading: CircleAvatar(backgroundColor: u.enabled ? Colors.green : Colors.red, child: Text(u.fullName[0].toUpperCase(), style: const TextStyle(color: Colors.white))),
          title: Text(u.fullName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text(u.gmail, style: const TextStyle(color: Colors.white38, fontSize: 11)),
          trailing: const Icon(Icons.settings_outlined, color: Colors.cyanAccent),
        ),
      )).toList(),
    );
  }

  void _showUserActions(UserAdminModel u) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161B22),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            // 🔥 QUAN TRỌNG: Tìm lại User từ list gốc để lấy state mới nhất
            final currentU = _allUsers.firstWhere((e) => e.id == u.id);

            return Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(currentU.fullName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 25),
                  _mSwitch(setModalState, "Báo có người", currentU.isIntruderMailEnabled, (v) => _updatePermLocal(currentU.id, v, currentU.isAssetMailEnabled, currentU.isDoorMailEnabled)),
                  _mSwitch(setModalState, "Báo mất đồ", currentU.isAssetMailEnabled, (v) => _updatePermLocal(currentU.id, currentU.isIntruderMailEnabled, v, currentU.isDoorMailEnabled)),
                  _mSwitch(setModalState, "Báo sai Pass", currentU.isDoorMailEnabled, (v) => _updatePermLocal(currentU.id, currentU.isIntruderMailEnabled, currentU.isAssetMailEnabled, v)),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(child: _actionBtn("KHÓA", Colors.orangeAccent, () {})),
                      const SizedBox(width: 15),
                      Expanded(child: _actionBtn("XÓA", Colors.redAccent, () {})),
                    ],
                  ),
                ],
              ),
            );
          }
      ),
    );
  }

  Widget _mSwitch(void Function(void Function()) s, String t, bool v, Function(bool) f) {
    return SwitchListTile(
      title: Text(t, style: const TextStyle(color: Colors.white70)),
      value: v, activeColor: Colors.cyanAccent,
      onChanged: (val) {
        f(val); // Gọi hàm cập nhật list gốc & API
        s(() {}); // 🔥 Lệnh này ép Modal vẽ lại cái Switch ngay lập tức
      },
    );
  }

  // --- UI: PC TABLE ---
  Widget _buildTablePC() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.cyanAccent.withOpacity(0.05)),
          dataRowHeight: 80,
          columns: const [
            DataColumn(label: Text("NGƯỜI DÙNG", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold))),
            DataColumn(label: Text("BÁO NGƯỜI", style: TextStyle(color: Colors.cyanAccent))),
            DataColumn(label: Text("BÁO TRỘM", style: TextStyle(color: Colors.cyanAccent))),
            DataColumn(label: Text("BÁO CỬA", style: TextStyle(color: Colors.cyanAccent))),
            DataColumn(label: Text("HÀNH ĐỘNG", style: TextStyle(color: Colors.cyanAccent))),
          ],
          rows: _filteredUsers.map((u) => DataRow(cells: [
            DataCell(Text(u.fullName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            DataCell(Switch(value: u.isIntruderMailEnabled, activeColor: Colors.cyanAccent, onChanged: (v) => _updatePermLocal(u.id, v, u.isAssetMailEnabled, u.isDoorMailEnabled))),
            DataCell(Switch(value: u.isAssetMailEnabled, activeColor: Colors.orangeAccent, onChanged: (v) => _updatePermLocal(u.id, u.isIntruderMailEnabled, v, u.isDoorMailEnabled))),
            DataCell(Switch(value: u.isDoorMailEnabled, activeColor: Colors.redAccent, onChanged: (v) => _updatePermLocal(u.id, u.isIntruderMailEnabled, u.isAssetMailEnabled, v))),
            DataCell(IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () {})),
          ])).toList(),
        ),
      ),
    );
  }

  // --- UI: CÁC PHẦN CÒN LẠI ---
  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 80, padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(color: Color(0xFF161B22), border: Border(bottom: BorderSide(color: Colors.white10))),
      child: Row(children: [
        if (!Responsive.isDesktop(context)) IconButton(icon: const Icon(Icons.menu, color: Colors.white), onPressed: () => _scaffoldKey.currentState?.openDrawer()),
        const Text("ADMIN DASHBOARD", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const Spacer(),
        IconButton(icon: const Icon(Icons.refresh, color: Colors.cyanAccent), onPressed: _loadUsers),
        IconButton(icon: const Icon(Icons.power_settings_new, color: Colors.redAccent), onPressed: () => _handleLogout(context)),
      ]),
    );
  }

  Widget _buildPinCard(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: const Color(0xFF161B22), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.orangeAccent.withOpacity(0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.vpn_key, color: Colors.orangeAccent), SizedBox(width: 10), Text("CẤU HÌNH PIN ESP32", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
          const SizedBox(height: 20),
          isDesktop ? Row(children: [Expanded(child: _pinField(_oldPinController, "PIN CŨ")), const SizedBox(width: 15), Expanded(child: _pinField(_newPinController, "PIN MỚI")), const SizedBox(width: 15), _pBtn()])
              : Column(children: [_pinField(_oldPinController, "PIN CŨ"), const SizedBox(height: 10), _pinField(_newPinController, "PIN MỚI"), const SizedBox(height: 10), SizedBox(width: double.infinity, child: _pBtn())])
        ],
      ),
    );
  }

  Widget _pBtn() => ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent, foregroundColor: Colors.black, padding: const EdgeInsets.all(22)), child: const Text("CẬP NHẬT PIN"));

  Widget _pinField(TextEditingController c, String h) => TextField(controller: c, obscureText: true, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: h, labelStyle: const TextStyle(color: Colors.white38), filled: true, fillColor: Colors.black26, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)));

  Widget _buildSearchBox(bool isDesktop) => Container(width: isDesktop ? 400 : double.infinity, child: TextField(onChanged: (v) { _searchQuery = v; _applySearch(); }, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: "Tìm kiếm...", prefixIcon: const Icon(Icons.search, color: Colors.white24), filled: true, fillColor: const Color(0xFF161B22), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))));

  Widget _actionBtn(String t, Color c, VoidCallback p) => ElevatedButton(onPressed: p, style: ElevatedButton.styleFrom(backgroundColor: c.withOpacity(0.1), side: BorderSide(color: c), padding: const EdgeInsets.symmetric(vertical: 15)), child: Text(t, style: TextStyle(color: c, fontWeight: FontWeight.bold)));
}