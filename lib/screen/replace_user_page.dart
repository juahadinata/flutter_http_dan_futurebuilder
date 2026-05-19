import 'package:flutter/material.dart';
import 'package:http_app_sample/service/user_service.dart';
import 'package:http_app_sample/widgets/error_view.dart';
import 'package:http_app_sample/widgets/fields.dart';
import 'package:http_app_sample/widgets/info_box.dart';
import 'package:http_app_sample/widgets/result_card.dart';

import '../model/model_user.dart';

class ReplaceUserPage extends StatefulWidget {
  const ReplaceUserPage({super.key});

  @override
  State<ReplaceUserPage> createState() => _ReplaceUserPageState();
}

class _ReplaceUserPageState extends State<ReplaceUserPage> {
  final _svc = UserService();
  final _nameCtrl = TextEditingController(text: 'Nama Baru Lengkap');
  final _emailCtrl = TextEditingController(text: 'Masukkan Email');
  final _phoneCtrl = TextEditingController(text: '081264642323');
  final _webCtrl = TextEditingController(text: 'mywebsite.com');
  int _selectedId = 1;
  Future<User>? _future;

  void _submit() {
    final user = User(
      id: _selectedId,
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      website: _webCtrl.text,
    );
    _future = _svc.replaceUser(user);
    setState(() {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _webCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PUT - Ganti Seluruh Data')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoBox(
              color: Colors.orange,
              icon: Icons.swap_horiz_rounded,
              text:
                  'PUT mengirim SELURUH data untuk mengganti resource yang sudah ada '
                  'Field yang tidak dikirim akan dihapus/dikosongkan di server.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Target User ID: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                DropdownButton(
                  items: List.generate(5, (i) => i + 1).map((id) {
                    return DropdownMenuItem(
                      value: id,
                      child: Text('User #$id'),
                    );
                  }).toList(),
                  onChanged: (v) {
                    setState(() {
                      _selectedId = v!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Field(label: 'Nama', controller: _nameCtrl),
            Field(label: 'Email', controller: _emailCtrl),
            Field(label: 'Telepon', controller: _phoneCtrl),
            Field(label: 'Website', controller: _webCtrl),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _submit,
              label: const Text('Kirim PUT'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            if (_future != null)
              FutureBuilder(
                future: _future,
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return ErrorView(snap.error.toString(), null);
                  }
                  final u = snap.data!;
                  return ResultCard(
                    title: '✅ Resource berhasil diganti (PUT)!',
                    color: Colors.orange,
                    rows: {
                      'ID': '${u.id}',
                      'Nama': u.name,
                      'Email': u.email,
                      'Telepon': u.phone,
                      'Website': u.website,
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
