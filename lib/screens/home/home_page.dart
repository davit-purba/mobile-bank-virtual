import 'package:bankvirtualapp/presentation/accounts/get/pemilik/cubit/account_cubit.dart';
import 'package:bankvirtualapp/screens/transfer/transfer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isSaldoVisible = false;
  final formatCurrency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _reloadData();
  }

  Future<void> _reloadData() async {
    context.read<PemilikAccountCubit>().index();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _reloadData,
        child: BlocBuilder<PemilikAccountCubit, PemilikAccountState>(
          builder: (context, state) {
            if (state is PemilikAccountLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is PemilikAccountSuccess) {
              final account = state.account;
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Haloo, ${account.fullName}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    _buildAccountAndSaldoCard(
                        account.accountNumber, account.saldo.toInt()),
                    const SizedBox(height: 8),
                    _buildQuickActions(),
                    const SizedBox(height: 12),
                    const Text(
                      "Event Spesial",
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    _buildEventCard(),
                    const SizedBox(height: 12),
                    _buildStockChart(),
                  ],
                ),
              );
            } else if (state is PemilikAccountError) {
              return Center(child: Text("Gagal memuat data: ${state.message}"));
            } else {
              return const Center(child: Text("Tidak ada data."));
            }
          },
        ),
      ),
    );
  }

  // ====================== Widgets ======================
  Widget _buildQuickActions() {
    return Card(
      elevation: 3,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildActionCard(Icons.send, "Transfer", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TransferPage()),
              );
            }),
            _buildActionCard(Icons.receipt_long, "Tagihan", () {}),
            _buildActionCard(Icons.account_balance_wallet, "E-Wallet", () {}),
            _buildActionCard(Icons.savings, "Deposito", () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountAndSaldoCard(String accountNumber, int saldo) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration()
          .copyWith(color: const Color.fromARGB(255, 19, 25, 213)),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "No. Rekening: $accountNumber",
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18, color: Colors.white),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: accountNumber));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Nomor rekening disalin"),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.only(top: 10, left: 10, right: 10),
                          backgroundColor: Color.fromARGB(255, 25, 183, 75),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Saldo Anda",
                          style: TextStyle(fontSize: 14, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                        _isSaldoVisible
                            ? formatCurrency.format(saldo)
                            : "Rp •••••••",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(
                      _isSaldoVisible ? Icons.visibility : Icons.visibility_off,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _isSaldoVisible = !_isSaldoVisible;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          _bitcoinWatermark(),
        ],
      ),
    );
  }

  Widget _buildEventCard() {
    final List<String> eventImages = [
      "https://images.unsplash.com/photo-1616803140344-6682afb13cda?q=80&w=1170&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
      "https://images.unsplash.com/photo-1550565118-3a14e8d0386f?q=80",
      "https://images.unsplash.com/photo-1684679674829-fc7b436ec8e8?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NDh8fGJhbmt8ZW58MHx8MHx8fDA%3D"
          "https://images.unsplash.com/photo-1601597111158-2fceff292cdc?q=80",
      "https://images.unsplash.com/photo-1607863680198-23d4b2565df0?q=80",
    ];

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: eventImages.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              eventImages[index],
              width: 200,
              height: 140,
              fit: BoxFit.cover,
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionCard(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: SizedBox(
        height: 60,
        child: Card(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              splashColor:
                  const Color.fromARGB(255, 19, 25, 213).withOpacity(0.2),
              highlightColor:
                  const Color.fromARGB(255, 19, 25, 213).withOpacity(0.1),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon,
                        size: 18,
                        color: const Color.fromARGB(255, 19, 25, 213)),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color.fromARGB(255, 19, 25, 213),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bitcoinWatermark() {
    return Positioned(
      right: 10,
      bottom: 0,
      child: IgnorePointer(
        child: Icon(
          Icons.currency_bitcoin,
          size: 120,
          color: Colors.white.withOpacity(0.1),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  // ====================== Grafik Saham Inline ======================
  Widget _buildStockChart() {
    // Dummy data saham PT besar
    final List<BarChartGroupData> barGroups = [
      BarChartGroupData(
          x: 0, barRods: [BarChartRodData(toY: 7200, color: Colors.blue)]),
      BarChartGroupData(
          x: 1, barRods: [BarChartRodData(toY: 7300, color: Colors.blue)]),
      BarChartGroupData(
          x: 2, barRods: [BarChartRodData(toY: 7250, color: Colors.blue)]),
      BarChartGroupData(
          x: 3, barRods: [BarChartRodData(toY: 7400, color: Colors.blue)]),
      BarChartGroupData(
          x: 4, barRods: [BarChartRodData(toY: 3200, color: Colors.green)]),
      BarChartGroupData(
          x: 5, barRods: [BarChartRodData(toY: 3250, color: Colors.green)]),
      BarChartGroupData(
          x: 6, barRods: [BarChartRodData(toY: 3230, color: Colors.green)]),
      BarChartGroupData(
          x: 7, barRods: [BarChartRodData(toY: 3300, color: Colors.green)]),
      BarChartGroupData(
          x: 8, barRods: [BarChartRodData(toY: 9200, color: Colors.orange)]),
      BarChartGroupData(
          x: 9, barRods: [BarChartRodData(toY: 9100, color: Colors.orange)]),
      BarChartGroupData(
          x: 10, barRods: [BarChartRodData(toY: 9150, color: Colors.orange)]),
      BarChartGroupData(
          x: 11, barRods: [BarChartRodData(toY: 9180, color: Colors.orange)]),
    ];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Grafik Saham PT Besar di Indonesia",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  width: barGroups.length * 50, // lebar tiap bar 50
                  color: Colors.white, // background putih
                  child: BarChart(
                    BarChartData(
                      barGroups: barGroups,
                      backgroundColor:
                          Colors.white, // pastikan background chart putih
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: true),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() <= 3) return const Text("BBRI");
                              if (value.toInt() <= 7) return const Text("TLKM");
                              return const Text("UNVR");
                            },
                          ),
                        ),
                        rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: true),
                      gridData: FlGridData(show: true),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: const [
        _LegendItem(color: Colors.blue, label: "BBRI"),
        SizedBox(width: 12),
        _LegendItem(color: Colors.green, label: "TLKM"),
        SizedBox(width: 12),
        _LegendItem(color: Colors.orange, label: "UNVR"),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 16, height: 4, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
