import 'package:bibicard_app/services/api.dart';
import 'dart:convert';

class UserService {
  static Api _api = Api.getInstance();

  static Future<dynamic> create(user) {
    return _api.post("user", json.encode(user));
  }
}
