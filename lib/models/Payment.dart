import 'dart:convert';

class Payment {
  int id;
  int userId;
  int typeId;
  int summ;
  bool isOutcome;
  String message;
  String developerMessage;

  String toJson() {
    Map<String, dynamic> map = {
      'user_id': userId,
      'type_id': typeId,
      'summ': summ,
      'is_outcome': isOutcome,
      'message': message,
      'developer_message': developerMessage
    };
    return json.encode(map);
  }
}
