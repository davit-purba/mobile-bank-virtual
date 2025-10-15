class Account {
  final String id;
  final String userId;
  final String provider;
  final String accountNumber;
  final double saldo;
  final String type;
  final String status;
  final String currency;
  final String createdAt;
  final String? closedAt;
  final String fullName;

  Account({
    required this.id,
    required this.userId,
    required this.provider,
    required this.accountNumber,
    required this.saldo,
    required this.type,
    required this.status,
    required this.currency,
    required this.createdAt,
    this.closedAt,
    required this.fullName,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'],
      userId: json['user_id'],
      provider: json['provider'],
      accountNumber: json['account_number'].toString(),
      saldo: (json['saldo'] as num).toDouble(),
      type: json['type'],
      status: json['status'],
      currency: json['currency'],
      createdAt: json['created_at'],
      closedAt: json['closed_at'],
      fullName: json['full_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'provider': provider,
      'account_number': accountNumber,
      'saldo': saldo,
      'type': type,
      'status': status,
      'currency': currency,
      'created_at': createdAt,
      'closed_at': closedAt,
      'full_name': fullName,
    };
  }
}
