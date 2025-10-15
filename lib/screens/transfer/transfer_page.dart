import 'package:bankvirtualapp/presentation/accounts/get/penerima/cubit/account_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'confirm_transfer_page.dart';
import 'package:flutter/services.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  String? _selectedBank;
  final TextEditingController _accountNumberController = TextEditingController();
  final FocusNode _accountNumberFocusNode = FocusNode();

  final List<String> _banks = [
    "PrimaBank",
    "BCA",
    "Mandiri",
    "BNI",
    "BRI",
    "CIMB Niaga",
    "Danamon",
  ];

  bool _isAccountError = false;
  String? _accountErrorText;

  bool get _isFormValid =>
      _selectedBank != null && _accountNumberController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _accountNumberController.addListener(() {
      setState(() {
        _isAccountError = false;
        _accountErrorText = null;
      });
    });
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountNumberFocusNode.dispose();
    super.dispose();
  }

  void _checkAccountAndProceed() {
    final toAccountNumber = _accountNumberController.text.trim();

    if (!RegExp(r'^\d+$').hasMatch(toAccountNumber)) {
      setState(() {
        _isAccountError = true;
        _accountErrorText = "Nomor rekening hanya boleh angka";
      });
      _accountNumberFocusNode.requestFocus();
      return;
    }

    final accountNumberString = toAccountNumber.toString();
    context.read<AccountCubit>().index(accountNumberString, _selectedBank!);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
      ),
      body: BlocListener<AccountCubit, AccountState>(
        listener: (context, state) {
          Navigator.of(context).pop(); // Tutup loading

          if (state is AccountSuccess) {
            if (state.account != null) {
              final account = state.account!;
              setState(() {
                _isAccountError = false;
                _accountErrorText = null;
              });

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConfirmTransferPage(
                    bank: _selectedBank!,
                    toAccountNumber: account.accountNumber,
                    toAccountName: account.fullName,
                  ),
                ),
              );
            } else {
              // Akun tidak ditemukan
              setState(() {
                _isAccountError = true;
                _accountErrorText = "Nomor rekening tidak ditemukan";
              });
              _accountNumberFocusNode.requestFocus();
            }
          } else if (state is AccountError) {
            // Error koneksi/server
            setState(() {
              _isAccountError = true;
              _accountErrorText = "Terjadi kesalahan. Silakan coba lagi.";
            });
            _accountNumberFocusNode.requestFocus();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Pilih Bank",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedBank,
                items: _banks.map((bank) {
                  return DropdownMenuItem(
                    value: bank,
                    child: Text(bank),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedBank = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: "Pilih bank tujuan",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Nomor Rekening",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _accountNumberController,
                focusNode: _accountNumberFocusNode,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: "Masukkan nomor rekening",
                  errorText: _isAccountError ? _accountErrorText : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                      color: _isAccountError ? Colors.red : Colors.blue,
                      width: 2,
                    ),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: _isFormValid
                        ? const Color.fromARGB(255, 19, 25, 213)
                        : Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: _isFormValid ? _checkAccountAndProceed : null,
                  child: const Text(
                    "Lanjutkan",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
