import 'package:bankvirtualapp/data/users/model/user.dart';

class IndexResponse {
  final List<User> user;

  IndexResponse({ required this.user});

  factory IndexResponse.fromJson(List<dynamic> json) {
    List<User> user = [];
    for (int i = 0; i < json.length; i++) {
      User type = User.fromJson(json[i]);
      user.add(type);
    }
    return IndexResponse(user: user);
  }
}