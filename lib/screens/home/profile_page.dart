import 'package:bankvirtualapp/screens/login/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bankvirtualapp/presentation/accounts/get/pemilik/cubit/account_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await context.read<PemilikAccountCubit>().logout();

    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () => _logout(context),
            tooltip: "Logout",
          ),
        ],
      ),
      body: BlocBuilder<PemilikAccountCubit, PemilikAccountState>(
        builder: (context, state) {
          if (state is PemilikAccountLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PemilikAccountSuccess) {
            final account = state.account;
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    account.fullName,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  Text(
                    "No. Rekening: ${account.accountNumber}",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          } else if (state is PemilikAccountError) {
            return Center(
              child: Text(
                "Gagal memuat data: ${state.message}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else {
            return const Center(child: Text("Tidak ada data pengguna."));
          }
        },
      ),
    );
  }
}
