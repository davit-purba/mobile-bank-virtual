import 'package:bankvirtualapp/core/account_repository.dart';
import 'package:bankvirtualapp/data/accounts/model/account.dart';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'account_state.dart';

class PemilikAccountCubit extends Cubit<PemilikAccountState> {
  final accountRepository = AccountRepository();

  PemilikAccountCubit() : super(PemilikAccountInitial());

  /// 🔎 Ambil data akun pemilik rekening
  void index() async {
    emit(PemilikAccountLoading());
    try {
      final Account account =
          await accountRepository.findUserId();

      emit(PemilikAccountSuccess(account: account));
    } on DioError catch (_) {
      emit(PemilikAccountError(message: "Masalah koneksi"));
    } catch (e) {
      emit(PemilikAccountError(message: e.toString()));
    }
  }

  /// 🔒 Logout: hapus semua data akun dari local storage
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("account_id");
    await prefs.remove("account_provider");
    await prefs.remove("account_number");
    await prefs.remove("account_saldo");
    emit(PemilikAccountInitial());
  }
}
