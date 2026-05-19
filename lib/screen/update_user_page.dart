import 'package:flutter/material.dart';
import 'package:http_app_sample/service/user_service.dart';
import 'package:http_app_sample/widgets/error_view.dart';
import 'package:http_app_sample/widgets/fields.dart';
import 'package:http_app_sample/widgets/info_box.dart';
import 'package:http_app_sample/widgets/result_card.dart';

import '../model/model_user.dart';

class UpdateUserPage extends StatefulWidget {
  const UpdateUserPage({super.key});

  @override
  State<UpdateUserPage> createState() => _UpdateUserPageState();
}

class _UpdateUserPageState extends State<UpdateUserPage> {
  final _svc = UserService();
  final _emailCtrl = TextEditingController(text: 'emailupdate@gmail.com');
  int _selectedId = 1;
  Future<User>? _future;

  // PATCH hanya mengirim field yang berubah (email saja)
  void _submit() {
    _future = _svc.updateUser(_selectedId, {'email': _emailCtrl.text});
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PATCH - Perbarui Sebagian')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoBox(
              color: Colors.purple,
              icon: Icons.edit_note_rounded,
              text:
                  'PATCH - Hanya mengirim field yang ingin diubah '
                  'Field lain di server tetap tidak berubah '
                  'Lebih efisien dari PUT untuk update parsial',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Target Userd ID: ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedId,
                  items: List.generate(5, (i) => i + 1)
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
            const SizedBox(height: 8),
            Field(
              label: 'Email Baru (satu-satunya field yang diubah)',
              controller: _emailCtrl,
            ),
            const Padding(
              padding: EdgeInsetsGeometry.only(bottom: 8),
              child: Text(
                '⬆ Hanya email yang dikirim ke server. Field lain (name, phone, dll) tidak dikirim.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            FilledButton.icon(
              icon: Icon(Icons.edit),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _submit,
              label: Text('Kirim (PATCH)'),
            ),
            const SizedBox(height: 24),
            if (_future != null)
              FutureBuilder<User>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return ErrorView(snapshot.error.toString(), null);
                  }
                  final u = snapshot.data!;
                  return ResultCard(
                    title: '✅ Sebagian data berhasil diperbarui (PATCH)!',
                    color: Colors.purple,
                    rows: {
                      'ID': '${u.id}',
                      'Nama': u.name,
                      'Email (diubah)': u.email,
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
