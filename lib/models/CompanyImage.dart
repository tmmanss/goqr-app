import 'dart:convert';

class CompanyImage {
  int id;
  String filename;
  String base64Str;
  int companyId;
  int userId;

  String toJson() {
    Map<String, dynamic> map = {
      'filename': filename,
      'base64Str': base64Str,
      'company_id': companyId,
    };
    if (userId > 0) map['user_id'] = userId;
    return json.encode(map);
  }
}