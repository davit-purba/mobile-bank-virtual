class EditAccountResponse {
  final String message;
  final bool status;

  EditAccountResponse({
    required this.message,
    required this.status,
  });

  factory EditAccountResponse.fromJson(Map<String, dynamic> json) {
    return EditAccountResponse(
      message: json['message'] ?? '',
      status: json['status'] ?? false,
    );
  }
}
