import 'package:dio/dio.dart';

class Api {
  //final String _endpoint = "http://192.168.42.163:8181/";
  final String _endpoint = "https://bkh.smartdev.kz/";

  final Dio _dio = Dio();

  static Api _instance;

  static Api getInstance() {
    if (_instance == null) _instance = Api();
    return _instance;
  }

  Future<dynamic> get(String query, {params}) async {
    final response =
        await _dio.get(_endpoint + "" + query, queryParameters: params);

    if (response.statusCode == 200) {
      return response.data;
    }
  }

  Future<dynamic> post(String query, String jsonStr) async {
    _dio.options.headers['Accept'] = 'application/json';
    final response = await _dio.post(_endpoint + query, data: jsonStr);

    if (response.statusCode == 200) {
      return response.data;
    }
  }
}
