import 'package:flutter/material.dart';
import 'package:http_app_sample/service/user_service.dart';

import '../widgets/error_view.dart';
import '../widgets/info_box.dart';
import '../widgets/result_card.dart';

class HeadCheckPage extends StatefulWidget {
  const HeadCheckPage({super.key});

  @override
  State<HeadCheckPage> createState() => _HeadCheckPageState();
}

class _HeadCheckPageState extends State<HeadCheckPage> {
  final _svc = UserService();
  int _selectedId = 1;
  Future<Map<String, String>>? _future;

  void _check() {
    _future = _svc.checkResource(_selectedId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('HEAD - Check Resource')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoBox(
              color: Colors.teal,
              icon: Icons.wifi_tethering,
              text:
                  'HEAD identik dengan GET, tapi server TIDAK mengembalikan body. '
                  'Berguna untuk cek apakah resource ada, melihat header (content-type, '
                  'cache), atau memvalidasi cache — tanpa mendownload data.',
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text(
                  'Cek User ID: ',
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
                  onChanged: (v) => setState(() => _selectedId = v!),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _check,
              icon: const Icon(Icons.radar),
              label: const Text('Cek (HEAD)'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            if (_future != null)
              FutureBuilder<Map<String, String>>(
                future: _future,
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return ErrorView(snap.error.toString(), null);
                  }
                  final headers = snap.data!;
                  return ResultCard(
                    title: '✅ Resource ada! Header dari server:',
                    color: Colors.teal,
                    rows: {
                      'content-type': headers['content-type'] ?? '-',
                      'cache-control': headers['cache-control'] ?? '-',
                      'expires': headers['expires'] ?? '-',
                      'x-powered-by': headers['x-powered-by'] ?? '-',
                      'body response': '(kosong — itulah kegunaan HEAD)',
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
