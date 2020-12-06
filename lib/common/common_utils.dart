import 'dart:core';
import 'dart:io';
import 'package:city_life/models/User.dart';
import 'package:city_life/resources/icons/my_icons_icons.dart';
import 'package:city_life/resources/styles/app_colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

User  CurrentUser;

bool isEmpty(String str) {
  return str?.isEmpty ?? true;
}

void printWrapped(String text) {
  final pattern = new RegExp('.{1,800}'); // 800 is the size of each chunk
  pattern.allMatches(text).forEach((match) => print(match.group(0)));
}

launchURL([String url, String email, String title]) async {
  String urlData;

  if (url.isEmpty)
    urlData = 'mailto:$email?subject=$title';
  else
    urlData = url;

  if (await canLaunch(urlData)) {
    await launch(urlData);
  } else {
    throw 'Не могу открыть эту ссылку в интернете $url';
  }
}

goRedirectSpecialistApp() {
  if (Platform.isIOS)
    launchURL("https://google.com");
  else
    launchURL("https://google.com");
}

mainBottomSheet(
    BuildContext context, Function actionCamera, Function actionGallery) {
  showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            _createTile(context, 'Камера', MyIcons.camera, actionCamera),
            _createTile(context, 'Галерея', MyIcons.photo, actionGallery),
          ],
        );
      });
}

ListTile _createTile(
    BuildContext context, String name, IconData icon, Function action) {
  return ListTile(
    leading: Icon(icon, color: AppColors.primaryColor),
    title: Text(name),
    onTap: () {
      Navigator.pop(context);
      action();
    },
  );
}

showCustomSnackBar(
    BuildContext context, String text, Color color, Widget widget,
    [int duration]) {
  Scaffold.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: Duration(seconds: duration ?? 30),
        backgroundColor: color,
        action: SnackBarAction(
          label: 'Ok',
          textColor: Colors.white,
          onPressed: () {},
        ),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 30, child: widget),
            Expanded(
                child: Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      "$text",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ))),
          ],
        ),
      ),
    );
}

showError(BuildContext context, String text){
  showCustomSnackBar(context, text,
      Colors.red, Icon(MyIcons.warning), 3);
}

showDioError(ctx, obj){
  if (obj is DioError) {
    DioError error = obj as DioError;
    showError(ctx, error.response.data['message']);
  }
}

showSuccess(BuildContext context, String text){
  showCustomSnackBar(context, text,
      Colors.green, Icon(MyIcons.warning), 3);
}

String formatDate(DateTime date, [bool isChat]) {
  final DateTime _now = DateTime.now();
  final int _diff = _now.difference(date).inSeconds;
  String dateStr = "";
  if (isChat != true) {
    if (_diff < 3600 && _diff > 59)
      dateStr = '${(_diff.round() / 60).round()} м. назад';
    else if (_diff > 3600 && _diff < 86400)
      dateStr = "${(_diff.round() / 3600).round()} ч. назад";
    else if (_diff >= 86400 && _diff <= 604800)
      dateStr = "${(_diff.round() / 86400).round()} д. назад";
    else if (_diff < 59)
      dateStr = "${(_diff.round())} сек. назад";
    else if (_diff > 604800)
      dateStr =
          "${date.day.toString().padLeft(2, '0')}:${date.month.toString().padLeft(2, '0')}:${date.year}";
    return dateStr;
  } else {
    if (_diff < 3600 && _diff > 59)
      dateStr = '${(_diff.round() / 60).round()} м. назад';
    else if (_diff > 3600 && _diff < 86400)
      dateStr = "${(_diff.round() / 3600).round()} ч. назад";
    else if (_diff >= 86400 && _diff <= 172800)
      dateStr = "${(_diff.round() / 86400).round()} д. назад";
    else if (_diff < 59)
      dateStr = "${(_diff.round())} сек. назад";
    else if (_diff > 172800)
      dateStr =
          "${date.day.toString().padLeft(2, '0')}:${date.month.toString().padLeft(2, '0')}:${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    return dateStr;
  }
}

SizedBox logo() {
  return SizedBox(
    height: 40,
    width: 80,
    child: Center(
        child: Text("Bibi Card",
            style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor))),
    // if you have svg logo
    // child: SvgPicture.asset(
    //   'logo.svg',
    //   height: 30,
    //   width: 65,
    // )
  );
}

redirectToScreen(BuildContext context, StatefulWidget widget) {
  Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => widget,
      ));
}

void makeRoutePage({BuildContext context, Widget pageRef}) {
  Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => pageRef),
          (Route<dynamic> route) => false);
}

appLogo(){
  return Image.asset('assets/images/logo.png');
}
