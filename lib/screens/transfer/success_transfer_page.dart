import 'package:bankvirtualapp/widgets/bitcoin_pattern_painter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SuccessTransferPage extends StatelessWidget {
  final String bank;
  final String toAccountNumber;
  final String toAccountName;
  final int amount;

  const SuccessTransferPage({
    super.key,
    required this.bank,
    required this.toAccountNumber,
    required this.toAccountName,
    required this.amount,
  });

  NumberFormat get formatCurrency =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String tanggal =
        DateFormat("dd MMM yyyy, HH:mm").format(DateTime.now());
    final String noReferensi = "TRX${DateTime.now().millisecondsSinceEpoch}";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 1,
      ),
      body: Stack(
        children: [
          // Background Bitcoin Pattern seluruh halaman (opsional)
          Positioned.fill(
            child: CustomPaint(
              painter: BitcoinPatternPainter(),
            ),
          ),

          // Konten utama
          Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 80,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Transfer Berhasil",
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Container putih dengan elevation
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildRow("Tanggal", tanggal),
                        const Divider(),
                        _buildRow("No Referensi", noReferensi),
                        const Divider(),
                        _buildRow("Bank Tujuan", bank),
                        const Divider(),
                        _buildRow("Nomor Rekening Tujuan", toAccountNumber),
                        const Divider(),
                        _buildRow("Nama Tujuan", toAccountName),
                        const Divider(),
                        _buildRow(
                            "Jumlah Transfer", formatCurrency.format(amount)),
                        const Divider(),
                        _buildRow("Biaya Admin", "Rp 0"),
                        const Divider(thickness: 1.5),
                        _buildRow("Total", formatCurrency.format(amount),
                            isBold: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Tombol selesai
                  ElevatedButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 19, 25, 213),
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      "Selesai",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
