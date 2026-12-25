import 'package:flutter/material.dart';
import 'package:praktikum_http/firestore_service.dart';
import 'package:praktikum_http/http_controller.dart';
import 'package:praktikum_http/user_model.dart';

class HomePage extends StatefulWidget {
  const new({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<UserModel> _listUser = [];
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // void _refreshData() async {
  //   final data = await HttpController.getUsers();
  //   setState(() {
  //     _listUser = data;
  //   });
  // }

  void _deleteUser(String id) async {
    await _firestoreService.deleteUser(id);
    // _refreshData();
  }

  @override
  void initState() {
    super.initState();
    // _refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: _firestoreService.getUsers(),
        builder: (context, asyncSnapshot) {
          //opsional
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (asyncSnapshot.hasError) {
            return Center(child: Text("Terjadi kesalahan"));
          }
          //opsional

          final docs =
              asyncSnapshot.data?.docs ?? []; //data mentah dari firestore
          //docs (data mentah) => List<QueryDocumentSnapshot> => List<Map<String>>
          List<Map<String, dynamic>> _listData = docs.map((e) {
            Map<String, dynamic> data = e.data() as Map<String, dynamic>;
            data['id'] = e.id;
            return data;
          }).toList();
          //convert data mentah -> List<UserModel>
          List<UserModel> _listUser = _listData
              .map((e) => UserModel.fromJson(e))
              .toList();

          //Cara 2
          // List<UserModel> _listUser = docs.map((e) {
          //   UserModel model = UserModel.fromJson(
          //     e.data() as Map<String, dynamic>,
          //   );
          //   model.id = e.id;
          //   return model;
          // }).toList();

          return ListView.builder(
            itemCount: _listUser.length,
            itemBuilder: (context, index) {
              if (_listUser.isEmpty) {
                return Center(child: Text(" Belum ada data"));
              }
              UserModel userModel = _listUser[index];
              return ListTile(
                title: Text(userModel.title ?? ""),
                subtitle: Text(userModel.description ?? ""),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        _openFormModal(data: userModel);
                      },
                      icon: Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () {
                        _openDeleteDialog(userId: userModel.id);
                      },
                      icon: Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (_openFormModal),
        child: Icon(Icons.add),
      ),
    );
  }

  void _openFormModal({UserModel? data}) {
    if (data != null) {
      _titleController.text = data.title ?? "";
      _descriptionController.text = data.description ?? "";
    } else {
      _titleController.clear();
      _descriptionController.clear();
    }

    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            SizedBox(height: 12),

            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                if (data != null) {
                  //Kita Update
                  data.title = _titleController.text;
                  data.description = _descriptionController.text;
                  await _firestoreService.updateUser(data);
                } else {
                  //Kita Create
                  await _firestoreService.createUser(
                    title: _titleController.text,
                    description: _descriptionController.text,
                  );
                }

                if (!mounted) return;
                Navigator.of(context).pop();
                // _refreshData();
              },
              child: Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }

  void _openDeleteDialog({String? userId}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Hapus Data"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (userId != null) {
                  _deleteUser(userId);
                }
                Navigator.of(context).pop();
              },
              child: Text("Hapus"),
            ),
          ],
        );
      },
    );
  }
}
