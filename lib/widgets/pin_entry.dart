import 'package:bankvirtualapp/screens/transfer/success_transfer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bankvirtualapp/presentation/accounts/transfer/cubit/account_cubit.dart';
// Hapus import penerima kalau tidak dipakai di file ini
// import 'package:bankvirtualapp/presentation/accounts/get/penerima/cubit/account_cubit.dart';

class PinEntryScreen extends StatefulWidget {
  final String bank;
  final String toAccountNumber;
  final String toAccountName;
  final int amount;
  final String fromAccountNumber;

  const PinEntryScreen({
    super.key,
    required this.bank,
    required this.toAccountNumber,
    required this.toAccountName,
    required this.amount,
    required this.fromAccountNumber,
  });

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  String _enteredPin = '';
  String? _errorText;
  bool _isLoading = false;

  void _onKeyPressed(String value) {
    if (_isLoading) return;

    setState(() {
      if (value == 'back') {
        if (_enteredPin.isNotEmpty) {
          _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        }
      } else {
        if (_enteredPin.length < 6) {
          _enteredPin += value;
        }
      }
    });

    if (_enteredPin.length == 6) {
      _validatePin();
    }
  }

  void _validatePin() {
    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    context.read<TransferAccountCubit>().transfer(
          bank: widget.bank,
          toAccountNumber: widget.toAccountNumber,
          amount: widget.amount,
          fromAccountNumber: widget.fromAccountNumber,
          pin: _enteredPin,
        );
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (index) {
        final filled = index < _enteredPin.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? Colors.black : Colors.grey.shade300,
          ),
        );
      }),
    );
  }

  Widget _buildNumberButton(String value) {
    return GestureDetector(
      onTap: () => _onKeyPressed(value),
      child: Container(
        alignment: Alignment.center,
        child: value == 'back'
            ? const Icon(Icons.backspace_outlined)
            : Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
      ),
    );
  }

  Widget _buildKeypad() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'back'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((key) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: key.isEmpty ? const SizedBox() : _buildNumberButton(key),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransferAccountCubit, TransferAccountState>(
      listener: (context, state) {
        setState(() {
          _isLoading = false;
        });

        if (state is TransferAccountError) {
          setState(() {
            _errorText = state.message;
            _enteredPin = ''; // reset PIN untuk mencoba lagi
          });
        } else if (state is TransferAccountSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SuccessTransferPage(
                bank: widget.bank,
                toAccountNumber: widget.toAccountNumber,
                toAccountName: widget.toAccountName,
                amount: widget.amount,
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                "Masukkan PIN Anda",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              if (_errorText != null)
                Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              const SizedBox(height: 20),
              _buildPinDots(),
              const SizedBox(height: 40),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                _buildKeypad(),
            ],
          ),
        ),
      ),
    );
  }
}
