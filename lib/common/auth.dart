import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/utils.dart';
import 'package:bibicard_app/screens/home_screen.dart';
import 'package:bibicard_app/screens/login.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:bibicard_app/models/User.dart' as models;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  //Handles Auth

  handleAuth2() async {
    return Builder(builder: (BuildContext context) {
      final storage = new FlutterSecureStorage();
      Future<String> token = storage.read(key: "FIREBASE_TOKEN");
      if (token != null && token != "") {
        return HomeScreen();
      } else {
        return LoginScreen();
      }
    });
  }

  handleAuth() {
    return StreamBuilder(
        // ignore: deprecated_member_use
        stream: FirebaseAuth.instance.onAuthStateChanged,
        builder: (BuildContext context, snapshot) {
          if (snapshot.hasData) {
            if (CurrentUser == null) loadCurrentUser();
            return HomeScreen();
          } else {
            return LoginScreen();
          }
        });
  }

  loadCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    CurrentUser = getUserFromMap(json.decode(prefs.get("CURRENT_USER")));
    print(CurrentUser.username);
  }

  reloadCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Api.Instanse.getCurrentUser().then((value) {
      prefs.setString("CURRENT_USER", json.encode(value));
      CurrentUser = getUserFromMap(value) as models.User;
    }).catchError((Object e) {
      DioError ex = e as DioError;
      print(ex);
    });
  }

  models.User getUserFromMap(map) {
    var user = models.User();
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

  signOut() async {
    FirebaseAuth.instance.signOut();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("CURRENT_USER");
  }

  signIn(AuthCredential authCreds) {
    FirebaseAuth.instance.signInWithCredential(authCreds);
  }

  signInWithOTP(smsCode, verId, onSuccess, onError) {
    print('signInWithOTP');
    var authCreds =
        PhoneAuthProvider.credential(verificationId: verId, smsCode: smsCode);

    FirebaseAuth.instance.signInWithCredential(authCreds).then((res) {
      print(res);
      res.user.getIdToken().then((token) async {
        print(token);
        final storage = new FlutterSecureStorage();
        storage.write(key: "FIREBASE_TOKEN", value: token);
        SharedPreferences prefs = await SharedPreferences.getInstance();

        Api.Instanse.getCurrentUser().then((value) {
          prefs.remove("CURRENT_USER");
          prefs.setString("CURRENT_USER", json.encode(value));
          CurrentUser = getUserFromMap(value);
          print(CurrentUser);
          onSuccess();
        }).catchError((Object e) {
          print(e);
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
