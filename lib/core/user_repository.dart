// import 'package:flutter/cupertino.dart';
import 'package:bankvirtualapp/core/dio_client.dart';
import 'package:bankvirtualapp/data/users/methods/create_response.dart';
import 'package:bankvirtualapp/data/users/methods/index_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInRepository extends DioClient {
  Future<CreateResponse> create(Map<String, dynamic> params) async {
    var response = await dio.post("sign-in", data: params);
    final createResponse = CreateResponse.fromJson(response.data);

    // ✅ simpan token ke SharedPreferences kalau ada
    if (createResponse.token != null && createResponse.token!.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', createResponse.token!);
    }

    return createResponse;
  }

  Future<IndexResponse> index() async {
    var response = await dio.get("sign-in");
    return IndexResponse.fromJson(response.data);
  }
}