## Flutter HTTP & FutureBuilder: Panduan Lengkap Konsumsi REST API
#### Struktur Aplikasi
Ada 1 halaman home sebagai menu navigasi, dan 7 halaman demo masing-masing untuk satu HTTP method:

|Halaman | Method | Fungsi 
|--------| ------ | ----- 
|1  | `GET` | Ambil & tampilkan daftar user
|2  | `POST` | Form buat user baru → status 201
|3  | `PUT` | Form ganti seluruh data user
|4  | `PATCH` | Form ubah hanya email saja
|5  | `DELETE`    | Pilih ID lalu hapus user
|6  | `HEAD`      | Cek resource, tampilkan header respons 
|7  | `http.read` | Ambil raw JSON, tampilkan di code block

#### Poin Penting di Kode
- **DELETE** pakai `Future<void>` — FutureBuilder tetap bisa menanganinya, `snap.data` akan `null` tapi `snap.connectionState` dan `snap.hasError` tetap bekerja normal.
- **HEAD** tidak punya body — method ini hanya mengembalikan `res.headers`, bukan data user, sehingga return type-nya `Map<String, String>`.
- **PATCH** hanya kirim sebagian — di contoh ini hanya field `email` yang dikirim dalam body, berbeda dengan PUT yang mengirim semua field sekaligus.
- **`http.read`** return `String` — tidak ada `.statusCode` atau `.headers`, langsung dapat isi body. Di contoh ini body-nya di-parse ulang ke JSON lalu ditampilkan dengan indent di dark code block.

##### Home Page

<img src="assets/images/home_page_image.JPG" alt="Logo" width="400" height="500">


#### Kode Lengkap

```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ════════════════════════════════════════════════════════
// MODEL
// ════════════════════════════════════════════════════════
class User {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String website;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.website,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        phone: (json['phone'] ?? '') as String,
        website: (json['website'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'website': website,
      };
}

// ════════════════════════════════════════════════════════
// SERVICE — semua akses jaringan ada di sini
// ════════════════════════════════════════════════════════
class UserService {
  static const _base = 'https://jsonplaceholder.typicode.com';
  static const _headers = {'Content-Type': 'application/json'};

  // ── GET: ambil semua user ──────────────────────────────
  Future<List<User>> fetchUsers() async {
    final res = await http.get(Uri.parse('$_base/users'));
    _checkStatus(res, 200);
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── POST: kirim / buat user baru ──────────────────────
  Future<User> createUser({
    required String name,
    required String email,
    required String phone,
    required String website,
  }) async {
    final res = await http.post(
      Uri.parse('$_base/users'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'website': website,
      }),
    );
    _checkStatus(res, 201);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // ── PUT: ganti SELURUH data user ──────────────────────
  Future<User> replaceUser(User user) async {
    final res = await http.put(
      Uri.parse('$_base/users/${user.id}'),
      headers: _headers,
      body: jsonEncode(user.toJson()),
    );
    _checkStatus(res, 200);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // ── PATCH: perbarui SEBAGIAN data user ────────────────
  Future<User> updateUser(int id, Map<String, dynamic> fields) async {
    final res = await http.patch(
      Uri.parse('$_base/users/$id'),
      headers: _headers,
      body: jsonEncode(fields),
    );
    _checkStatus(res, 200);
    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // ── DELETE: hapus user ────────────────────────────────
  Future<void> deleteUser(int id) async {
    final res = await http.delete(Uri.parse('$_base/users/$id'));
    _checkStatus(res, 200);
  }

  // ── HEAD: cek ketersediaan resource (tanpa body) ──────
  Future<Map<String, String>> checkResource(int id) async {
    final res = await http.head(Uri.parse('$_base/users/$id'));
    _checkStatus(res, 200);
    return res.headers;
  }

  // ── http.read: ambil body langsung sebagai String ─────
  Future<String> readRawJson() async {
    return await http.read(Uri.parse('$_base/users/1'));
  }

  void _checkStatus(http.Response res, int expected) {
    if (res.statusCode != expected) {
      throw Exception('HTTP ${res.statusCode}: ${res.reasonPhrase}');
    }
  }
}

// ════════════════════════════════════════════════════════
// ENTRY POINT
// ════════════════════════════════════════════════════════
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'HTTP Methods Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const HomePage(),
      );
}

// ════════════════════════════════════════════════════════
// HOME — navigasi ke tiap demo
// ════════════════════════════════════════════════════════
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(Icons.download_rounded, 'GET — Ambil daftar user',
          Colors.blue, const UserListPage()),
      _NavItem(Icons.add_circle_outline, 'POST — Buat user baru',
          Colors.green, const CreateUserPage()),
      _NavItem(Icons.swap_horiz_rounded, 'PUT — Ganti seluruh data',
          Colors.orange, const ReplaceUserPage()),
      _NavItem(Icons.edit_note_rounded, 'PATCH — Perbarui sebagian data',
          Colors.purple, const UpdateUserPage()),
      _NavItem(Icons.delete_outline_rounded, 'DELETE — Hapus user',
          Colors.red, const DeleteUserPage()),
      _NavItem(Icons.wifi_tethering_rounded, 'HEAD — Cek resource',
          Colors.teal, const HeadCheckPage()),
      _NavItem(Icons.code_rounded, 'http.read — Body sebagai String',
          Colors.brown, const ReadRawPage()),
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
              title: Text(item.label,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  ctx, MaterialPageRoute(builder: (_) => item.page)),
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

// ════════════════════════════════════════════════════════
// HALAMAN 1 — GET: Daftar User
// ════════════════════════════════════════════════════════
class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  final _svc = UserService();
  late Future<List<User>> _future;

  @override
  void initState() {
    super.initState();
    _future = _svc.fetchUsers(); // ✅ dipanggil sekali di initState
  }

  void _refresh() => setState(() => _future = _svc.fetchUsers());

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('GET — Daftar User'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh)
          ],
        ),
        body: FutureBuilder<List<User>>(
          future: _future, // ✅ pakai variabel, bukan memanggil langsung
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return _ErrorView(snap.error.toString(), _refresh);
            }
            if (!snap.hasData || snap.data!.isEmpty) {
              return const Center(child: Text('Tidak ada data.'));
            }
            final users = snap.data!;
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: CircleAvatar(child: Text(users[i].name[0])),
                title: Text(users[i].name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(users[i].email),
                trailing: Chip(label: Text('#${users[i].id}')),
              ),
            );
          },
        ),
      );
}

// ════════════════════════════════════════════════════════
// HALAMAN 2 — POST: Buat User Baru
// ════════════════════════════════════════════════════════
class CreateUserPage extends StatefulWidget {
  const CreateUserPage({super.key});

  @override
  State<CreateUserPage> createState() => _CreateUserPageState();
}

class _CreateUserPageState extends State<CreateUserPage> {
  final _svc = UserService();
  final _nameCtrl = TextEditingController(text: 'Budi Santoso');
  final _emailCtrl = TextEditingController(text: 'budi@email.com');
  final _phoneCtrl = TextEditingController(text: '08123456789');
  final _webCtrl = TextEditingController(text: 'budi.dev');
  Future<User>? _future;

  void _submit() => setState(() => _future = _svc.createUser(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        phone: _phoneCtrl.text,
        website: _webCtrl.text,
      ));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('POST — Buat User Baru')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoBox(
                color: Colors.green,
                icon: Icons.add_circle_outline,
                text: 'POST mengirim data ke server untuk membuat resource baru. '
                    'Server merespons dengan status 201 Created.',
              ),
              const SizedBox(height: 20),
              _Field('Nama', _nameCtrl),
              _Field('Email', _emailCtrl),
              _Field('Telepon', _phoneCtrl),
              _Field('Website', _webCtrl),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.send),
                label: const Text('Kirim (POST)'),
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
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
                      return _ErrorView(snap.error.toString(), null);
                    }
                    final u = snap.data!;
                    return _ResultCard(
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

// ════════════════════════════════════════════════════════
// HALAMAN 3 — PUT: Ganti Seluruh Data
// ════════════════════════════════════════════════════════
class ReplaceUserPage extends StatefulWidget {
  const ReplaceUserPage({super.key});

  @override
  State<ReplaceUserPage> createState() => _ReplaceUserPageState();
}

class _ReplaceUserPageState extends State<ReplaceUserPage> {
  final _svc = UserService();
  final _nameCtrl = TextEditingController(text: 'Nama Baru Lengkap');
  final _emailCtrl = TextEditingController(text: 'namabarue@mail.com');
  final _phoneCtrl = TextEditingController(text: '0811111111');
  final _webCtrl = TextEditingController(text: 'namabaru.io');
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
    setState(() => _future = _svc.replaceUser(user));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('PUT — Ganti Seluruh Data')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoBox(
                color: Colors.orange,
                icon: Icons.swap_horiz_rounded,
                text: 'PUT mengirim SELURUH data untuk mengganti resource yang ada. '
                    'Field yang tidak dikirim akan dihapus/dikosongkan di server.',
              ),
              const SizedBox(height: 16),
              Row(children: [
                const Text('Target User ID: ',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedId,
                  items: List.generate(5, (i) => i + 1)
                      .map((id) => DropdownMenuItem(
                          value: id, child: Text('User #$id')))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedId = v!),
                ),
              ]),
              const SizedBox(height: 8),
              _Field('Nama', _nameCtrl),
              _Field('Email', _emailCtrl),
              _Field('Telepon', _phoneCtrl),
              _Field('Website', _webCtrl),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Kirim (PUT)'),
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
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
                      return _ErrorView(snap.error.toString(), null);
                    }
                    final u = snap.data!;
                    return _ResultCard(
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

// ════════════════════════════════════════════════════════
// HALAMAN 4 — PATCH: Perbarui Sebagian Data
// ════════════════════════════════════════════════════════
class UpdateUserPage extends StatefulWidget {
  const UpdateUserPage({super.key});

  @override
  State<UpdateUserPage> createState() => _UpdateUserPageState();
}

class _UpdateUserPageState extends State<UpdateUserPage> {
  final _svc = UserService();
  final _emailCtrl = TextEditingController(text: 'emailbaru@mail.com');
  int _selectedId = 1;
  Future<User>? _future;

  // PATCH hanya mengirim field yang berubah (email saja)
  void _submit() => setState(
      () => _future = _svc.updateUser(_selectedId, {'email': _emailCtrl.text}));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('PATCH — Perbarui Sebagian')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoBox(
                color: Colors.purple,
                icon: Icons.edit_note_rounded,
                text: 'PATCH hanya mengirim field yang ingin diubah. '
                    'Field lain di server tetap tidak berubah. '
                    'Lebih efisien dari PUT untuk update parsial.',
              ),
              const SizedBox(height: 16),
              Row(children: [
                const Text('Target User ID: ',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedId,
                  items: List.generate(5, (i) => i + 1)
                      .map((id) => DropdownMenuItem(
                          value: id, child: Text('User #$id')))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedId = v!),
                ),
              ]),
              const SizedBox(height: 8),
              _Field('Email Baru (satu-satunya field yang diubah)', _emailCtrl),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  '⬆ Hanya email yang dikirim ke server. Field lain (name, phone, dll) tidak dikirim.',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.edit),
                label: const Text('Kirim (PATCH)'),
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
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
                      return _ErrorView(snap.error.toString(), null);
                    }
                    final u = snap.data!;
                    return _ResultCard(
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

// ════════════════════════════════════════════════════════
// HALAMAN 5 — DELETE: Hapus User
// ════════════════════════════════════════════════════════
class DeleteUserPage extends StatefulWidget {
  const DeleteUserPage({super.key});

  @override
  State<DeleteUserPage> createState() => _DeleteUserPageState();
}

class _DeleteUserPageState extends State<DeleteUserPage> {
  final _svc = UserService();
  int _selectedId = 1;
  Future<void>? _future;

  void _submit() => setState(() => _future = _svc.deleteUser(_selectedId));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('DELETE — Hapus User')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoBox(
                color: Colors.red,
                icon: Icons.delete_outline,
                text: 'DELETE menghapus resource dari server. '
                    'jsonplaceholder mengembalikan body kosong {} dengan status 200.',
              ),
              const SizedBox(height: 20),
              Row(children: [
                const Text('Pilih User ID: ',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedId,
                  items: List.generate(10, (i) => i + 1)
                      .map((id) => DropdownMenuItem(
                          value: id, child: Text('User #$id')))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedId = v!),
                ),
              ]),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.delete),
                label: Text('Hapus User #$_selectedId (DELETE)'),
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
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
                      return _ErrorView(snap.error.toString(), null);
                    }
                    // snap.data == null karena Future<void>
                    return _ResultCard(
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

// ════════════════════════════════════════════════════════
// HALAMAN 6 — HEAD: Cek Ketersediaan Resource
// ════════════════════════════════════════════════════════
class HeadCheckPage extends StatefulWidget {
  const HeadCheckPage({super.key});

  @override
  State<HeadCheckPage> createState() => _HeadCheckPageState();
}

class _HeadCheckPageState extends State<HeadCheckPage> {
  final _svc = UserService();
  int _selectedId = 1;
  Future<Map<String, String>>? _future;

  void _check() =>
      setState(() => _future = _svc.checkResource(_selectedId));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('HEAD — Cek Resource')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoBox(
                color: Colors.teal,
                icon: Icons.wifi_tethering,
                text: 'HEAD identik dengan GET, tapi server TIDAK mengembalikan body. '
                    'Berguna untuk cek apakah resource ada, melihat header (content-type, '
                    'cache), atau memvalidasi cache — tanpa mendownload data.',
              ),
              const SizedBox(height: 20),
              Row(children: [
                const Text('Cek User ID: ',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedId,
                  items: List.generate(10, (i) => i + 1)
                      .map((id) => DropdownMenuItem(
                          value: id, child: Text('User #$id')))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedId = v!),
                ),
              ]),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _check,
                icon: const Icon(Icons.radar),
                label: const Text('Cek (HEAD)'),
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 14)),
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
                      return _ErrorView(snap.error.toString(), null);
                    }
                    final headers = snap.data!;
                    return _ResultCard(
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

// ════════════════════════════════════════════════════════
// HALAMAN 7 — http.read: Body Langsung sebagai String
// ════════════════════════════════════════════════════════
class ReadRawPage extends StatefulWidget {
  const ReadRawPage({super.key});

  @override
  State<ReadRawPage> createState() => _ReadRawPageState();
}

class _ReadRawPageState extends State<ReadRawPage> {
  final _svc = UserService();
  Future<String>? _future;

  void _fetch() => setState(() => _future = _svc.readRawJson());

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('http.read — Body sebagai String')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InfoBox(
                color: Colors.brown,
                icon: Icons.code_rounded,
                text: 'http.read() adalah shortcut dari http.get() yang langsung '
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
                    padding: const EdgeInsets.symmetric(vertical: 14)),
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
                      return _ErrorView(snap.error.toString(), null);
                    }
                    final raw = snap.data!;
                    final parsed =
                        jsonDecode(raw) as Map<String, dynamic>;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ResultCard(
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
                                const Text('Raw JSON:',
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text(
                                  const JsonEncoder.withIndent('  ')
                                      .convert(parsed),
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

// ════════════════════════════════════════════════════════
// WIDGET REUSABLE
// ════════════════════════════════════════════════════════

class _InfoBox extends StatelessWidget {
  const _InfoBox(
      {required this.color, required this.icon, required this.text});

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
                child: Text(text,
                    style: TextStyle(color: color.withOpacity(0.9)))),
          ],
        ),
      );
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.controller);

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(
      {required this.title, required this.color, required this.rows});

  final String title;
  final Color color;
  final Map<String, String> rows;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 15)),
            const SizedBox(height: 10),
            ...rows.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text('${e.key}:',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13)),
                      ),
                      Expanded(
                          child: Text(e.value,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13))),
                    ],
                  ),
                )),
          ],
        ),
      );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView(this.message, this.onRetry);

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 56, color: Colors.red),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red)),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ],
          ),
        ),
      );
}
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
