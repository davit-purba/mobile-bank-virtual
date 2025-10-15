import 'dart:convert';
import 'dart:typed_data';
import 'package:bloc/bloc.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:pointycastle/export.dart' as pc;
import 'dart:math';
import 'package:bankvirtualapp/core/account_repository.dart';

part 'account_state.dart';

class TransferAccountCubit extends Cubit<TransferAccountState> {
  final accountRepository = AccountRepository();

  TransferAccountCubit() : super(TransferAccountInitial());

  /// 🔑 Raw secret key (string bebas)
  final String _rawSecret = "supersecretkey32byteslengthfixed!!";

  /// ✅ Normalize supaya pas 32 byte (AES-256)
  Uint8List get _secretKey => _normalizeKey(_rawSecret, length: 32);

  static Uint8List _normalizeKey(String key, {int length = 32}) {
    final bytes = utf8.encode(key);
    if (bytes.length == length) return Uint8List.fromList(bytes);
    if (bytes.length > length) {
      return Uint8List.fromList(bytes.sublist(0, length));
    }
    return Uint8List.fromList([
      ...bytes,
      ...List.filled(length - bytes.length, 0)
    ]);
  }

  Future<void> transfer({
    required String bank,
    required String toAccountNumber,
    required int amount,
    required String fromAccountNumber,
    required String pin,
  }) async {
    emit(TransferAccountLoading());
    try {
      final payload = {
        'accountNumber': toAccountNumber,
        'amount': amount,
        'bank': bank,
        'fromAccountNumber': fromAccountNumber,
        'pin': pin,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      final encrypted = _encryptPayload(jsonEncode(payload));
      final signature = _sign(encrypted);

      final secureParams = {
        "data": encrypted,
        "signature": signature,
      };

      final result =
          await accountRepository.update(toAccountNumber, secureParams);

      if (result.status == true || result.status == 200) {
        emit(TransferAccountSuccess(message: result.message));
      } else {
        emit(TransferAccountError(message: result.message ?? 'Gagal'));
      }
    } on DioError catch (e) {
      print("❌ DioError: ${e.message}");
      emit(TransferAccountError(message: "Masalah koneksi"));
    } catch (e) {
      print("❌ Error: $e");
      emit(TransferAccountError(message: e.toString()));
    }
  }

  /// 🔐 Enkripsi AES-GCM
  String _encryptPayload(String plainText) {
    final key = pc.KeyParameter(_secretKey);

    // ✅ Generate IV 12 byte random
    final random = Random.secure();
    final iv = Uint8List(12);
    for (int i = 0; i < iv.length; i++) {
      iv[i] = random.nextInt(256);
    }

    final cipher = pc.GCMBlockCipher(pc.AESEngine())
      ..init(
          true,
          pc.AEADParameters(
              key,
              128, // authentication tag length (bits)
              iv,
              Uint8List(0)));

    final input = Uint8List.fromList(utf8.encode(plainText));
    final encrypted = cipher.process(input);

    // ✅ Gabungkan IV + ciphertext supaya bisa didekripsi di server
    return base64Encode(iv + encrypted);
  }

  /// ✅ HMAC-SHA256 untuk tanda tangan
  String _sign(String encryptedData) {
    final hmacSha256 = Hmac(sha256, _secretKey);
    final digest = hmacSha256.convert(utf8.encode(encryptedData));
    return digest.toString();
  }
}
