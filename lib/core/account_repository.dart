import 'package:bankvirtualapp/data/accounts/methods/edit_response.dart';
import 'package:bankvirtualapp/data/accounts/model/account.dart';
import 'package:bankvirtualapp/core/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

class AccountRepository extends DioClient {
  Future<Account> findByAccountNumber(
      String toAccountNumber, String selectedBank) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final response = await dio.get(
      "/account/$toAccountNumber/$selectedBank",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      ),
    );

    return Account.fromJson(response.data);
  }

  Future<Account> findUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

    final response = await dio.get(
      "/account/user",
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      ),
    );

    return Account.fromJson(response.data);
  }

Future<EditAccountResponse> update(String toAccountNumber, Map<String, dynamic> data) async {
  final response = await dio.put(
    "/account/transfer/$toAccountNumber",
    data: data, // Signature tetap di dalam body
  );

  final responseData = response.data;

  return EditAccountResponse(
    message: responseData['message'] ?? 'Tidak ada pesan',
    status: responseData['success'] ?? false, // backend pakai 'success'
  );
}

}
