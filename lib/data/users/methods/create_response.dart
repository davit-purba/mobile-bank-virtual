class CreateResponse {
  final String message;
  final String? token;

  CreateResponse({required this.message, required this.token});

  factory CreateResponse.fromJson(Map<String, dynamic> json) {
    return CreateResponse(
      message: json['message'],
      token: json['token'],
    );
  }
}
