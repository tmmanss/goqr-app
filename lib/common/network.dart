import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';

class NetworkCall {
  // next three lines makes this class a Singleton
  static NetworkCall _instance = NetworkCall.internal();

  NetworkCall.internal();

  factory NetworkCall() => _instance;

  final JsonDecoder _decoder = JsonDecoder();
  dynamic _decodedRes;

  Future<dynamic> doRequestAuth(
      {@required String path,
      @required String method,
      @required BuildContext context,
      Map<String, dynamic> requestParams,
      Map<String, dynamic> body,
      FormData formData}) async {
    BaseOptions options = BaseOptions(
        baseUrl: 'url',
        //base server url
        connectTimeout: 20000,
        // 10 sec.
        receiveTimeout: 20000,
        method: method,
        headers: {'Authorization': 'Basic =='},
        contentType: ContentType.parse("application/json").value);

    Dio dio = Dio(options);
    Response response;

    try {
      if (body == null)
        response = await dio.request(path,
            queryParameters: requestParams, data: formData);
      else
        response =
            await dio.request(path, queryParameters: requestParams, data: body);

      if (path != '/image') log(" - Response - ", name: " api route -- $path");
      // printWrapped(' ==== RESPONSE: $response');

      _decodedRes = _decoder.convert(response.toString());
      return _decodedRes;
    } on DioError catch (error) {
      handleError(error, context);
    }
  }

  Future<dynamic> doRequestMain(
      {@required String path,
      @required String method,
      @required BuildContext context,
      Map<String, dynamic> requestParams,
      Map<String, dynamic> body}) async {
    // SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    // String accessToken = sharedPreferences.getString("access_token");

    BaseOptions options = BaseOptions(
      baseUrl: '/api/',
      //base server url
      connectTimeout: 10000,
      // 10 sec.
      receiveTimeout: 10000,
      method: method,
      // headers: {'Authorization': 'Bearer ' + accessToken},
      contentType: 'application/json',
    );

    Dio dio = Dio(options);
    Response response;
    try {
      response =
          await dio.request(path, queryParameters: requestParams, data: body);
      // dynamic val = json.encode(response.data.toString());
      print(" +++++ ${response.data}");
      return response.data;
    } on DioError catch (error) {
      print(' --- req main errors +++++++++ $error');
      handleError(error, context);
    }
  }

  /// handling avaiable cases from server
  void handleError(DioError error, BuildContext context) {
    String errorDescription;

    if (error is DioError) {
      switch (error.type) {
        case DioErrorType.CANCEL:
          errorDescription = 'Запрос был отменен';
          print(errorDescription);

          break;
        case DioErrorType.CONNECT_TIMEOUT:
          errorDescription = 'Попробуйте позже или перезагрузите';
          print(errorDescription);

          break;
        case DioErrorType.DEFAULT:
          errorDescription = 'Сеть не обнаружена';
          print(errorDescription);

          break;
        case DioErrorType.RECEIVE_TIMEOUT:
          errorDescription = 'Время ответа сервера истекло';
          print(errorDescription);

          break;
        case DioErrorType.RESPONSE:
          // errorDescription = 'Ошибка сервера';
          print(errorDescription);

          break;
        case DioErrorType.SEND_TIMEOUT:
          errorDescription = 'Время соединения истекло';
          print(errorDescription);
          break;
      }
    }
    if (errorDescription == null) {
      errorDescription = "Ошибка: " + error.response.data['userMessage'];
      print(errorDescription);
    }

    Scaffold.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: Duration(seconds: 10),
          backgroundColor: Colors.red[600],
          action: SnackBarAction(
            label: 'повторить',
            textColor: Colors.white,
            onPressed: () {
              // Navigator.pushReplacement(
              //     context, MaterialPageRoute(builder: (context) => TimeApp()));
            },
          ),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              Expanded(
                  child: Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        errorDescription,
                        style: TextStyle(color: Colors.white),
                      ))),
            ],
          ),
        ),
      );
  }
}
