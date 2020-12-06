import 'package:city_life/common/api.dart';
import 'package:city_life/common/common_utils.dart';
import 'package:city_life/models/User.dart';
import 'package:city_life/screens/home_screen.dart';
import 'package:city_life/screens/login.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthService {
  //Handles Auth
  handleAuth() {
    return StreamBuilder(
        stream: FirebaseAuth.instance.onAuthStateChanged,
        builder: (BuildContext context, snapshot) {
          if (snapshot.hasData) {
            if (CurrentUser == null) loadCurrentUser();
            return HomeScreen();
          } else {
            return AuthorizationScreen();
          }
        });
  }

  loadCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    CurrentUser = getUserFromMap(json.decode(prefs.get("CURRENT_USER")));
  }

  reloadCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Api.Instanse.getCurrentUser().then((value) {
      prefs.setString("CURRENT_USER", json.encode(value));
      CurrentUser = getUserFromMap(value);
    }).catchError((Object e) {
      DioError ex = e as DioError;
      print(ex);
    });
  }

  User getUserFromMap(map) {
    var user = User();
    user.username = map['data']['username'];
    user.id = int.parse(map['data']['id']);
    user.isPartner = map['data']['is_partner'] == "1";
    user.phone = map['data']['phone'];
    if (map['data']['company_id'] != null)
      user.companyId = int.parse(map['data']['company_id']);
    if (map['data']['profile_img_id'] != null)
      user.profile_img_id = int.parse(map['data']['profile_img_id']);
    if (map['data']['profile_img_guid'] != null)
      user.profile_img_guid = map['data']['profile_img_guid'].toString();
    return user;
  }

  //Sign out
  signOut() async {
    FirebaseAuth.instance.signOut();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("CURRENT_USER");
  }

  //SignIn
  signIn(AuthCredential authCreds) {
    FirebaseAuth.instance.signInWithCredential(authCreds);
  }

  signInWithOTP(smsCode, verId, onSuccess, onError) {
    AuthCredential authCreds = PhoneAuthProvider.getCredential(
        verificationId: verId, smsCode: smsCode);

    FirebaseAuth.instance.signInWithCredential(authCreds).then((value) {
      AuthResult res = value as AuthResult;
      res.user.getIdToken().then((value) async {
        IdTokenResult t = value as IdTokenResult;

        final storage = new FlutterSecureStorage();
        storage.write(key: "FIREBASE_TOKEN", value: t.token);
        SharedPreferences prefs = await SharedPreferences.getInstance();

        Api.Instanse.getCurrentUser().then((value) {
          print(value);
          prefs.remove("CURRENT_USER");
          prefs.setString("CURRENT_USER", json.encode(value));
          CurrentUser = getUserFromMap(value);
          onSuccess();
        }).catchError((Object e) {
          DioError ex = e as DioError;
          print(ex.response.data);
          signOut();
        });
      });
    }).catchError((Object e) {
      PlatformException ex = e as PlatformException;
      String msg = getErrorMessage(ex.code);
      onError(msg);
    });
  }

  getErrorMessage(code) {
    switch (code) {
      case "ERROR_INVALID_VERIFICATION_CODE":
        return "Неправильный SMS-код!";
        break;
      default:
        return "Ошибка! Попробуйте позднее";
        break;
    }
  }
}
