// lib/presentation/accounts/update/cubit/account_state.dart
part of 'account_cubit.dart';

@immutable
abstract class TransferAccountState {}

class TransferAccountInitial extends TransferAccountState {}

class TransferAccountLoading extends TransferAccountState {}

class TransferAccountSuccess extends TransferAccountState {
  final String message;
  TransferAccountSuccess({required this.message});
}

class TransferAccountError extends TransferAccountState {
  final String message;
  TransferAccountError({required this.message});
}
