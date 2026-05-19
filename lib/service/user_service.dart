import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/model_user.dart';

class UserService {
  static const _base = 'https://jsonplaceholder.typicode.com';
  static const _headers = {'Content-Type': 'application/json'};

  // --- DET : ambil semua user ------------------

  Future<List<User>> fetchUser() async {
    final res = await http.get(Uri.parse('$_base/users'));
    _checkStatus(res, 200);
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => User.fromJson(e)).toList();
  }

  // --- POST : kirim / buat user baru ------------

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

  // --- PATCH : perbarui SEBAGIAN data user ---------------
  Future<User> updateUser(int id, Map<String, dynamic> fields) async {
    final res = await http.patch(
      Uri.parse('$_base/users/$id'),
      headers: _headers,
      body: jsonEncode(fields),
    );
    _checkStatus(res, 200);

    return User.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  // --- DELETE : hapus user ----------------------------
  Future<void> deleteUser(int id) async {
    final res = await http.delete(Uri.parse('$_base/users/$id'));
    _checkStatus(res, 200);
  }

  // --- HEAD : cek ketersedian resource (tanpa body) --------
  Future<Map<String, String>> checkResource(int id) async {
    final res = await http.head(Uri.parse('$_base/users/$id'));
    _checkStatus(res, 200);
    return res.headers;
  }

  // --- http.read : ambil body langsung sebagai String -----
  Future<String> readRawJson() async {
    return await http.read(Uri.parse('$_base/users/1'));
  }

  void _checkStatus(http.Response res, int expected) {
    if (res.statusCode != expected) {
      throw Exception('HTTP ${res.statusCode}: ${res.reasonPhrase}');
    }
  }
}
