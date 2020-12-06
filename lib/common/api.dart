import 'dart:convert';
import 'package:city_life/common/common_utils.dart';
import 'package:city_life/common/response.dart';
import 'package:city_life/models/Company.dart';
import 'package:city_life/models/CompanyImage.dart';
import 'package:city_life/models/Payment.dart';
import 'package:city_life/models/User.dart';
import 'package:city_life/models/UserFile.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Api {
  final String _endpoint = "http://192.168.1.5/city_life_api/";
  //final String _endpoint = "http://192.168.137.1/city_life_api/";
  //final String _endpoint = "http://192.168.42.128/city_life_api/";

  final Dio _dio = Dio();

  static Api _instance = null;

  static Api get Instanse {
    if (_instance == null) _instance = new Api();
    return _instance;
  }

  Future<dynamic> get(String path, Map<String, dynamic> params) async {
    _dio.options.headers['Accept'] = 'application/json';

    FlutterSecureStorage storage = new FlutterSecureStorage();
    String token = await storage.read(key: "FIREBASE_TOKEN");
    if (token != null&&token != "")
      _dio.options.headers['Authorization'] = 'Bearer ' + token;

    print(_endpoint + "" + path);
    final response = await _dio.get(_endpoint + "" + path);

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('request failed!');
    }
  }

  Future<dynamic> post(String path, String jsonStr) async {
    print("json: " + jsonStr);
    _dio.options.headers['Accept'] = 'application/json';
    final response = await _dio.post(_endpoint + path, data: jsonStr);

    if (response.statusCode == 200) {
      print(response);
      return response.data;
    } else {
      throw Exception('request failed!');
    }
  }

  Future<dynamic> put(String path, String jsonStr) async {
    print("json: " + jsonStr);
    _dio.options.headers['Accept'] = 'application/json';
    final response = await _dio.put(_endpoint + path, data: jsonStr);

    if (response.statusCode == 200) {
      print(response);
      return response.data;
    } else {
      throw Exception('request failed!');
    }
  }

  Future<dynamic> delete(String url, Map<String, dynamic> params) async {
    _dio.options.headers['Accept'] = 'application/json';

    FlutterSecureStorage storage = new FlutterSecureStorage();
    String token = await storage.read(key: "FIREBASE_TOKEN");
    print(token);
    if (token != "") _dio.options.headers['Authorization'] = 'Bearer ' + token;

    final response = await _dio.delete(url);

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('request failed!');
    }
  }

  Future<dynamic> createUser(User user) {
    return post("user", user.toJson());
  }

  Future<dynamic> createUserFile(UserFile userFile) {
    return post("user/file/", userFile.toJson());
  }

  Future<dynamic> checkUser(String phone) {
    phone = phone.replaceAll("+", "%2B");
    return get("user/check?phone=" + phone, null);
  }

  Future<dynamic> getCurrentUser() {
    print('getCurrentUser');
    return get("user/current", null);
  }

  String getUserImageUrl(String guid) {
    return guid != null ? _endpoint + 'user/img/?guid=' + guid : null;
  }

  Future<dynamic> createCompany(Company company) {
    return post("company", company.toJson());
  }

  Future<dynamic> getCompany(int id) {
    return get("company/" + id.toString(), null);
  }

  Future<dynamic> updateCompany(Company company) {
    return put("company/" + company.id.toString(), company.toJson());
  }

  Future<dynamic> createCompanyImage(CompanyImage companyImage) {
    return post("company/file/", companyImage.toJson());
  }

  Future<dynamic> getRootCategories() {
    return get("category", null);
  }

  Future<dynamic> getCompanies(
      {int categoryId = null, String search, bool hasGeo}) {
    var query = "";
    if (categoryId != null)
      query +=
          (query != "" ? "&" : "") + "category_id=" + categoryId.toString();
    if (search != null) query += (query != "" ? "&" : "") + "search=" + search;
    if (hasGeo != null)
      query += (query != "" ? "&" : "") + "hasGeo=" + hasGeo.toString();
    return get("company/?" + query, null);
  }

  String getCompanyImageUrl(String guid) {
    return _endpoint + 'company/img/?guid=' + guid;
  }

  Future<dynamic> createPayment(Payment payment) {
    return post("payment", payment.toJson());
  }

  Future<dynamic> getUserPayments(int userId) {
    return get("payment/?user_id=" + userId.toString(), null);
  }

  Future<dynamic> getPayment(int id) {
    return get("payment/" + id.toString(), null);
  }

  Future<dynamic> deleteImage(String url) {
    return delete(url, null);
  }

  Future<dynamic> getMessages() {
    return get("message", null);
  }

  Future<dynamic> getMessage(int id) {
    return get("message/" + id.toString(), null);
  }
}
