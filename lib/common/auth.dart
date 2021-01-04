import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/utils.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:bibicard_app/models/User.dart' as models;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  //Handles Auth
  /*
  handleAuth() {
    return StreamBuilder(
        // ignore: deprecated_member_use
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
  */

  loadCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    CurrentUser =
        getUserFromMap(json.decode(prefs.get("CURRENT_USER"))) as models.User;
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

  Future<models.User> getUserFromMap(map) async {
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

  SignInTemp() async {
    /*
    FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+71111111111',
        verificationCompleted: (PhoneAuthCredential credential) {
          print('verificationCompleted');
        },
        verificationFailed: (FirebaseAuthException e) {
          print('verificationFailed');
        },
        codeSent: (String verificationId, int resendToken) {
          print('codeSent');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('codeAutoRetrievalTimeout');
        });
        */
    /*
    var prefs = await SharedPreferences.getInstance();

    prefs.remove("CURRENT_USER");
    prefs.setString("CURRENT_USER", json.encode(value));
    CurrentUser = getUserFromMap(value) as models.User;
    */
  }
  //Sign out
  /*
  signOut() async {
    FirebaseAuth.instance.signOut();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("CURRENT_USER");
  }
*/
  //SignIn
  /*
  signIn(AuthCredential authCreds) {
    FirebaseAuth.instance.signInWithCredential(authCreds);
  }

  signInWithOTP(smsCode, verId, onSuccess, onError) {
    // ignore: deprecated_member_use
    AuthCredential authCreds = PhoneAuthProvider.getCredential(
        verificationId: verId, smsCode: smsCode);

    FirebaseAuth.instance.signInWithCredential(authCreds).then((value) {
      UserCredential res = value as UserCredential;
      res.user.getIdToken().then((value) async {
        IdTokenResult t = value as IdTokenResult;

        final storage = new FlutterSecureStorage();
        storage.write(key: "FIREBASE_TOKEN", value: t.token);
        SharedPreferences prefs = await SharedPreferences.getInstance();

        Api.Instanse.getCurrentUser().then((value) {
          print(value);
          prefs.remove("CURRENT_USER");
          prefs.setString("CURRENT_USER", json.encode(value));
          CurrentUser = getUserFromMap(value) as models.User;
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
  */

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
