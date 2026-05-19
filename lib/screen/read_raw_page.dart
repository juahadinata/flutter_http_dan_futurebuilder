import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http_app_sample/service/user_service.dart';

import '../widgets/error_view.dart';
import '../widgets/info_box.dart';
import '../widgets/result_card.dart';

class ReadRawPage extends StatefulWidget {
  const ReadRawPage({super.key});

  @override
  State<ReadRawPage> createState() => _ReadRawPageState();
}

class _ReadRawPageState extends State<ReadRawPage> {
  final _svc = UserService();
  Future<String>? _future;

  void _fetch() {
    _future = _svc.readRawJson();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('http.read — Body sebagai String')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoBox(
            color: Colors.brown,
            icon: Icons.code_rounded,
            text:
                'http.read() adalah shortcut dari http.get() yang langsung '
                'mengembalikan String body tanpa perlu mengakses .body. '
                'Cocok saat Anda hanya butuh teks respons tanpa peduli statusCode atau header.',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _fetch,
            icon: const Icon(Icons.download),
            label: const Text('Ambil Raw JSON (http.read)'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.brown,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 24),
          if (_future != null)
            FutureBuilder<String>(
              future: _future,
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return ErrorView(snap.error.toString(), null);
                }
                final raw = snap.data!;
                final parsed = jsonDecode(raw) as Map<String, dynamic>;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResultCard(
                      title: '✅ Hasil http.read():',
                      color: Colors.brown,
                      rows: {
                        'Tipe kembalian': 'String (bukan Response)',
                        'Panjang string': '${raw.length} karakter',
                      },
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: Colors.grey.shade900,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Raw JSON:',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              const JsonEncoder.withIndent(
                                '  ',
                              ).convert(parsed),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    ),
  );
}
