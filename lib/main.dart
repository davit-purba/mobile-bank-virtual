import 'package:bankvirtualapp/auth/auth_wrapper.dart';
import 'package:bankvirtualapp/presentation/accounts/transfer/cubit/account_cubit.dart';
import 'package:bankvirtualapp/presentation/users/sign-in/cubit/sign_in_cubit.dart';
import 'package:bankvirtualapp/presentation/accounts/get/penerima/cubit/account_cubit.dart';
import 'package:bankvirtualapp/presentation/accounts/get/pemilik/cubit/account_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SignInCubit>(
          create: (_) => SignInCubit(),
        ),
        BlocProvider<AccountCubit>(
          create: (_) => AccountCubit(),
        ),
        BlocProvider<PemilikAccountCubit>(
          create: (_) => PemilikAccountCubit(),
        ),
        BlocProvider<TransferAccountCubit>(
          create: (_) => TransferAccountCubit(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Prima Bank',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const AuthWrapper(),
      ),
    );
  }
}
