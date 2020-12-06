import 'dart:convert';

class User {
  int id;
  String username;
  String phone;
  String referal;
  bool isPartner;
  int companyId;
  int profile_img_id;
  String profile_img_guid;

  String toJson() {
    Map<String, dynamic> map = {
      'username': username,
      'phone': phone,
      'referal': referal,
      'is_partner': isPartner
    };
    return json.encode(map);
  }
}
