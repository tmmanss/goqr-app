import 'dart:convert';

class UserFile {
  int id;
  String filename;
  String base64Str;
  int userId;

  String toJson() {
    Map<String, dynamic> map = {
      'filename': filename,
      'base64Str': base64Str,
      'user_id': userId,
    };
    return json.encode(map);
  }
}