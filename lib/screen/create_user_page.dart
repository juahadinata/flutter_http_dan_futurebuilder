import 'package:flutter/material.dart';
import 'package:http_app_sample/service/user_service.dart';
import 'package:http_app_sample/widgets/fields.dart';
import 'package:http_app_sample/widgets/info_box.dart';

import '../model/model_user.dart';
import '../widgets/error_view.dart';
import '../widgets/result_card.dart';

class CreateUserPage extends StatefulWidget {
  const CreateUserPage({super.key});

  @override
  State<CreateUserPage> createState() => _CreateUserPageState();
}

class _CreateUserPageState extends State<CreateUserPage> {
  final _svc = UserService();
  final _nameCtrl = TextEditingController(text: 'Nama Baru Lengkap');
  final _emailCtrl = TextEditingController(text: 'namabarue@mail.com');
  final _phoneCtrl = TextEditingController(text: '0811111111');
  final _webCtrl = TextEditingController(text: 'namabaru.io');
  Future<User>? _future;

  void _submit() {
    _future = _svc.createUser(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      website: _webCtrl.text,
    );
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
      appBar: AppBar(title: Text('POST - Buat User Baru')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            InfoBox(
              color: Colors.green,
              icon: Icons.add_circle_outline,
              text:
                  'POST mengirim data ke Server untuk membuat resource baru.'
                  'Server merespon dengan status 201 Created',
            ),
            const SizedBox(height: 20),
            Field(label: 'Nama', controller: _nameCtrl),
            Field(label: 'Email', controller: _emailCtrl),
            Field(label: 'Telepon', controller: _phoneCtrl),
            Field(label: 'Website', controller: _webCtrl),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _submit,
              icon: Icon(Icons.send),
              label: const Text('Kirim POST'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            if (_future != null)
              FutureBuilder<User>(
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
                    title: '✅ User berhasil dibuat!',
                    color: Colors.green,
                    rows: {
                      'ID (fake)': '${u.id}',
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
