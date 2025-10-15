import 'package:bankvirtualapp/data/accounts/model/account.dart';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:bankvirtualapp/core/account_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'account_state.dart';

class AccountCubit extends Cubit<AccountState> {
  final accountRepository = AccountRepository();

  AccountCubit() : super(AccountInitial());

  /// 🔎 Ambil data akun berdasarkan nomor rekening
  void index(String toAccountNumber, String selectedBank) async {
    emit(AccountLoading());
    try {
      final Account? account =
          await accountRepository.findByAccountNumber(toAccountNumber, selectedBank);

      if (account == null) {
        // Akun tidak ditemukan
        emit(AccountSuccess(account: null));
        return;
      }

      // 💾 Simpan ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("account_id", account.id);
      await prefs.setString("account_full_name", account.fullName);
      await prefs.setString("account_provider", account.provider);
      await prefs.setString("account_number", account.accountNumber);
      await prefs.setDouble("account_saldo", account.saldo);

      emit(AccountSuccess(account: account));
    } on DioError catch (_) {
      emit(AccountError(message: "Masalah koneksi"));
    } catch (e) {
      emit(AccountError(message: e.toString()));
    }
  }

  /// 🔒 Logout: hapus semua data akun dari local storage
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("account_id");
    await prefs.remove("account_provider");
    await prefs.remove("account_number");
    await prefs.remove("account_saldo");
    emit(AccountInitial());
  }
}
