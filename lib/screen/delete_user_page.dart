import 'package:flutter/material.dart';
import 'package:http_app_sample/service/user_service.dart';
import 'package:http_app_sample/widgets/info_box.dart';

import '../widgets/error_view.dart';
import '../widgets/result_card.dart';

class DeleteUserPage extends StatefulWidget {
  const DeleteUserPage({super.key});

  @override
  State<DeleteUserPage> createState() => _DeleteUserPageState();
}

class _DeleteUserPageState extends State<DeleteUserPage> {
  final _svc = UserService();
  int _selectedId = 1;
  Future<void>? _future;

  void _submit() {
    _future = _svc.deleteUser(_selectedId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('DELETE - Hapus User')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoBox(
              color: Colors.red,
              icon: Icons.delete_outline,
              text:
                  'DELETE - Menghapus resource dari server. '
                  'jsonplaceholder mengembalikan body kosong {} dengan status 200',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Pilih User ID: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedId,
                  items: List.generate(10, (i) => i + 1)
                      .map(
                        (id) => DropdownMenuItem(
                          value: id,
                          child: Text('User #$id'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() {
                    _selectedId = v!;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.delete),
              label: Text('Hapus User #$_selectedId (DELETE)'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            if (_future != null)
              FutureBuilder<void>(
                future: _future,
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return ErrorView(snap.error.toString(), null);
                  }
                  // snap.data == null karena Future<void>
                  return ResultCard(
                    title: '✅ User #$_selectedId berhasil dihapus!',
                    color: Colors.red,
                    rows: const {
                      'Status': '200 OK',
                      'Body server': '{}  (kosong)',
                      'Catatan': 'Ini simulasi — data asli tidak terhapus',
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
