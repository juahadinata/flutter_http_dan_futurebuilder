import 'package:flutter/material.dart';
import 'package:http_app_sample/widgets/error_view.dart';
import 'package:http_app_sample/service/user_service.dart';

import '../model/model_user.dart';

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
    // TODO: implement initState
    super.initState();
    _future = _svc.fetchUser();
  }

  void _refresh() => setState(() {
    _future = _svc.fetchUser();
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('GET - Daftar User'),
        actions: [
          IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(snapshot.error.toString(), _refresh);
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada data'));
          }

          final user = snapshot.data!;
          return ListView.separated(
            itemBuilder: (_, index) {
              return ListTile(
                leading: CircleAvatar(child: Text(user[index].name[0])),
                title: Text(
                  user[index].name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(user[index].email),
                trailing: Chip(label: Text('${user[index].id}')),
              );
            },
            separatorBuilder: (_, __) {
              return const Divider(height: 1);
            },
            itemCount: user.length,
          );
        },
      ),
    );
  }
}
