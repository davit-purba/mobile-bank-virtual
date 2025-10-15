import 'package:bankvirtualapp/data/accounts/model/account.dart';

class IndexResponse {
  final Account account;

  IndexResponse({required this.account});

  factory IndexResponse.fromJson(Map<String, dynamic> json) {
    final account = Account.fromJson(json);
    return IndexResponse(account: account);
  }
}
