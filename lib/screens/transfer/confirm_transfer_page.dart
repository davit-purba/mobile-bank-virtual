import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bankvirtualapp/presentation/accounts/get/pemilik/cubit/account_cubit.dart';
import 'package:bankvirtualapp/presentation/accounts/transfer/cubit/account_cubit.dart';
import 'package:bankvirtualapp/widgets/pin_entry.dart';
import 'package:intl/intl.dart';

class ConfirmTransferPage extends StatefulWidget {
  final String bank;
  final String toAccountNumber;
  final String toAccountName;

  const ConfirmTransferPage({
    super.key,
    required this.bank,
    required this.toAccountNumber,
    required this.toAccountName,
  });

  @override
  State<ConfirmTransferPage> createState() => _ConfirmTransferPageState();
}

class _ConfirmTransferPageState extends State<ConfirmTransferPage> {
  final TextEditingController _amountController = TextEditingController();
  final formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  String? _amountError;
  String fromAccountNumber = '';

  @override
  void initState() {
    super.initState();
    context.read<PemilikAccountCubit>().index();

    _amountController.addListener(() {
      final input = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (input.isEmpty) return;
      final parsed = int.tryParse(input);
      if (parsed != null) {
        final newText = formatCurrency.format(parsed).replaceAll(",00", "");
        if (_amountController.text != newText) {
          _amountController.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newText.length),
          );
        }
      }
    });
  }

  Future<void> _handleConfirm(double saldoPengirim) async {
    final amountText = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final enteredAmount = int.tryParse(amountText) ?? 0;

    setState(() {
      _amountError = null;
    });

    if (amountText.isEmpty || enteredAmount == 0) {
      setState(() => _amountError = "Masukkan jumlah transfer terlebih dahulu");
      return;
    }

    if (enteredAmount > saldoPengirim) {
      setState(() => _amountError = "Saldo tidak mencukupi untuk transfer");
      return;
    }

    if (fromAccountNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data rekening pengirim belum tersedia."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Pindah ke halaman PIN Entry
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinEntryScreen(
          bank: widget.bank,
          toAccountNumber: widget.toAccountNumber,
          toAccountName: widget.toAccountName,
          amount: enteredAmount,
          fromAccountNumber: fromAccountNumber,
        ),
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
        title: const Text("Konfirmasi Transfer",
            style: TextStyle(color: Colors.black)),
      ),
      body: BlocBuilder<PemilikAccountCubit, PemilikAccountState>(
        builder: (context, state) {
          double saldoPengirim = 0;

          if (state is PemilikAccountSuccess) {
            saldoPengirim = state.account.saldo;
            fromAccountNumber = state.account.accountNumber;
          } else if (state is PemilikAccountLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PemilikAccountError) {
            return Center(child: Text("Error: ${state.message}"));
          }

          final amountText =
              _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
          final enteredAmount = double.tryParse(amountText) ?? 0;
          final isSaldoCukup = enteredAmount <= saldoPengirim;

          return BlocListener<TransferAccountCubit, TransferAccountState>(
            listener: (context, state) {
              if (state is TransferAccountSuccess) {
                Navigator.pop(context); // kembali tanpa success page
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Transfer berhasil ke ${widget.toAccountName}"),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (state is TransferAccountError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Transfer gagal: ${state.message}"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Detail Transfer",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Bank Tujuan: ${widget.bank}"),
                        const SizedBox(height: 8),
                        Text("Nomor Rekening: ${widget.toAccountNumber}"),
                        const SizedBox(height: 8),
                        Text(
                          "Nama Tujuan: ${widget.toAccountName}",
                          style: const TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {
                      _amountError = null;
                    }),
                    style: TextStyle(
                      color: isSaldoCukup ? Colors.black : Colors.red,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: "Masukkan jumlah transfer",
                      border: const UnderlineInputBorder(),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide:
                            BorderSide(color: Color.fromARGB(255, 19, 25, 213)),
                      ),
                      errorText: _amountError,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: const Color.fromARGB(255, 19, 25, 213),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      onPressed: () => _handleConfirm(saldoPengirim),
                      child: const Text(
                        "Konfirmasi",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
