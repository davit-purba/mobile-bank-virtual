import 'package:bankvirtualapp/presentation/users/sign-in/cubit/sign_in_cubit.dart';
import 'package:bankvirtualapp/screens/home/main.dart';
import 'package:bankvirtualapp/screens/login/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignInCubit, SignInState>(
      builder: (context, state) {
        if (state is SignInSuccess) {
          return const NavigationBottom();
        }
        return const SignInScreen();
      },
    );
  }
}

