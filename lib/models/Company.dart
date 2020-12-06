import 'dart:convert';


class Company{
  int id;
  String name;
  String description;
  String address;
  int cashback;
  int discount;
  int avgCheck;
  String phone;
  int userId;
  List<dynamic> images;

  String toJson() {
    Map<String, dynamic> map = {
      'name': name,
      'description': description,
      'address': address,
      'cashback':cashback,
      'discount':discount,
      'avg_check':avgCheck,
      'phone':phone
    };
    if(userId>0)map['user_id']=userId;
    return json.encode(map);
  }

  static Company GetCompany(map){
    var c = new Company();

    c.name = map['data']['name'];
    c.address = map['data']['address']!=null?map['data']['address']:"";
    c.phone = map['data']['phone']!=null?map['data']['phone']:"";
    c.description = map['data']['description']!=null?map['data']['description']:"";
    c.discount =  map['data']['discount']!=null?int.parse(map['data']['discount']):0;
    c.cashback = map['data']['cashback']!=null?int.parse(map['data']['cashback']):0;
    c.avgCheck = map['data']['avg_check']!=null?int.parse(map['data']['avg_check']):0;
    c.id = map['data']['id']!=null?int.parse(map['data']['id']):0;
    c.userId = map['data']['user_id']!=null?int.parse(map['data']['user_id']):0;

    if(map['data']['images']!=null){
      c.images = map['data']['images'];
    }

    return c;
  }

  static Company createEmpty() {
    var c = new Company();
    c.name = "";
    c.avgCheck = 0;
    c.cashback = 0;
    c.discount = 0;
    c.description = "";
    c.address = "";
    c.description = "";
    return c;
  }
}