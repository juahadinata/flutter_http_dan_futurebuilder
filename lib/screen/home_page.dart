import 'package:flutter/material.dart';
import 'package:http_app_sample/screen/create_user_page.dart';
import 'package:http_app_sample/screen/delete_user_page.dart';
import 'package:http_app_sample/screen/head_check_page.dart';
import 'package:http_app_sample/screen/read_raw_page.dart';
import 'package:http_app_sample/screen/replace_user_page.dart';
import 'package:http_app_sample/screen/update_user_page.dart';
import 'package:http_app_sample/screen/user_list_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(
        Icons.download_rounded,
        'GET — Ambil daftar user',
        Colors.blue,
        const UserListPage(),
      ),
      _NavItem(
        Icons.add_circle_outline,
        'POST — Buat user baru',
        Colors.green,
        const CreateUserPage(),
      ),
      _NavItem(
        Icons.swap_horiz_rounded,
        'PUT — Ganti seluruh data',
        Colors.orange,
        const ReplaceUserPage(),
      ),
      _NavItem(
        Icons.edit_note_rounded,
        'PATCH — Perbarui sebagian data',
        Colors.purple,
        const UpdateUserPage(),
      ),
      _NavItem(
        Icons.delete_outline_rounded,
        'DELETE — Hapus user',
        Colors.red,
        const DeleteUserPage(),
      ),
      _NavItem(
        Icons.wifi_tethering_rounded,
        'HEAD — Cek resource',
        Colors.teal,
        const HeadCheckPage(),
      ),
      _NavItem(
        Icons.code_rounded,
        'http.read — Body sebagai String',
        Colors.brown,
        const ReadRawPage(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('HTTP Methods + FutureBuilder'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final item = items[i];
          return Card(
            elevation: 0,
            color: item.color.withOpacity(0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: item.color.withOpacity(0.3)),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: item.color,
                foregroundColor: Colors.white,
                child: Icon(item.icon),
              ),
              title: Text(
                item.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                ctx,
                MaterialPageRoute(builder: (_) => item.page),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final Color color;
  final Widget page;
  const _NavItem(this.icon, this.label, this.color, this.page);
}
