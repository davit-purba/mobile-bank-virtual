part of 'account_cubit.dart';

@immutable
abstract class AccountState {}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

class AccountSuccess extends AccountState {
  final Account? account;

  AccountSuccess({required this.account});
}

class AccountError extends AccountState {
  final String message;

  AccountError({required this.message});
}
