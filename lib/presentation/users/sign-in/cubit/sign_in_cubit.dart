import 'package:bankvirtualapp/core/user_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  final signInRepository = SignInRepository();

  SignInCubit() : super(SignInInitial());

  void submit(String username, String? password) async {
    emit(SignInLoading());
    try {
      final params = {
        'username': username,
        'password': password,
      };

      final result = await signInRepository.create(params);

      final token = result.token;
      final message = result.message;

      // 🔑 Simpan token & status login
      final prefs = await SharedPreferences.getInstance();
      if (token != null && token.isNotEmpty) {
        await prefs.setString("token", token);
        await prefs.setBool("isLoggedIn", true);
      }

      emit(SignInSuccess(message: message, token: token ?? ''));
    } on DioError catch (_) {
      emit(SignInError(message: "Masalah koneksi"));
    } catch (e) {
      emit(SignInError(message: e.toString()));
    }
  }

  // 🔒 Logout: hapus token & status login
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.setBool("isLoggedIn", false);
    emit(SignInInitial());
  }
}
