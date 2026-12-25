import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:praktikum_http/user_model.dart';

class HttpController {
  static final String _baseUrl =
      "https://6b0e70989c7de9cee40635bd.mockapi.io/api/";

  //CRUD
  static Future<void> createUsers({String? title, String? description}) async {
    final response = await http.post(
      Uri.parse("${_baseUrl}user"),
      headers: {"Content-Type": " application/json"},
      body: jsonEncode({"title": title, "description": description}),
    );

    if (response.statusCode != 201) {
      throw Exception("Gagal membuat data");
    }
  }

  static Future<List<UserModel>> getUsers() async {
    final response = await http.get(Uri.parse("${_baseUrl}user"));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      List<UserModel> listUser = data
          .map((user) => UserModel.fromJson(user))
          .toList();
      return listUser;
    } else {
      print(response.body);
      throw Exception("Gagal mendapatkan data user");
    }
  }

  static Future<void> updateUser(UserModel user) async {
    final response = await http.put(
      Uri.parse("${_baseUrl}user/${user.id}"),
      headers: {"Content-Type": " application/json"},
      body: jsonEncode(user.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception("Update data gagal");
    }
  }

  static Future<void> deleteUser(String id) async {
    final response = await http.delete(Uri.parse("${_baseUrl}user/${id}"));
    if (response.statusCode != 200) {
      throw Exception("Update data gagal");
    }
  }
}
