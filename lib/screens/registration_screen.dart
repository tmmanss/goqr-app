import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/models/User.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/screens/dashboard_screen.dart';
import 'package:bibicard_app/screens/home_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'login.dart';

class RegistrationScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _RegistrationScreenState();
  }
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final usernameController = TextEditingController();
  final phoneController = TextEditingController();
  final referalController = TextEditingController();
  bool isPartner = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: GestureDetector(
      child: ListView(
        padding: EdgeInsets.only(left: 10, right: 10),
        children: <Widget>[
          SizedBox(height: 50),
          logo(),
          SizedBox(height: 30),
          _formFieldsWidget(),
          _buildRegistrationButton(),
          _loginAccountLabel(),
        ],
      ),
    ));
  }

  Widget _entryField(String title, TextEditingController controller,
      {bool isPassword = false}) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          SizedBox(
            height: 10,
          ),
          TextField(
              controller: controller,
              obscureText: isPassword,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  fillColor: Color(0xfff3f3f4),
                  filled: true))
        ],
      ),
    );
  }

  Widget _loginAccountLabel() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20),
      alignment: Alignment.bottomCenter,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            'Есть аккаунт ?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          SizedBox(
            width: 10,
          ),
          InkWell(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => AuthorizationScreen()));
            },
            child: Text(
              'Войти',
              style: TextStyle(
                  color: Color(0xfff79c4f),
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
          )
        ],
      ),
    );
  }

  Builder _buildRegistrationButton() {
    return Builder(
      builder: (ctx) => SizedBox(
          height: 40,
          width: 210, // match_parent
          child: RaisedButton(
            color: AppColors.flatOrange,
            onPressed: () {
              User user = new User();
              user.username = usernameController.text;
              user.phone = phoneController.text;
              user.referal = referalController.text;
              user.isPartner = isPartner;

              if (isEmpty(user.username) ||
                  isEmpty(user.phone) ||
                  isEmpty(user.referal)) {
                print('need referal');
                showCustomSnackBar(ctx, "Ошибка! Заполните все поля",
                    Colors.red, Icon(MyIcons.warning), 3);
                return;
              }

              Api.Instanse.createUser(user).then((value) {
                showSuccess(ctx, "Пользователь успешно создан");
                Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (context) => new AuthorizationScreen(),
                    ));
              }).catchError((obj) {
                print('error is occurred');
                if (obj is DioError) {
                  DioError error = obj as DioError;
                  showError(ctx, error.response.data['message']);
                }
              });
            },
            child: Text("Регистрация"),
          )),
    );
  }

  Widget _formFieldsWidget() {
    return Column(
      children: <Widget>[
        _entryField("Имя пользователя", usernameController),
        _entryField("Номер телефона", phoneController),
        _entryField("Реферал", referalController),
        Row(
          children: <Widget>[
            Checkbox(
              value: isPartner,
              onChanged: (bool value) {
                setState(() {
                  this.isPartner = value;
                });
              },
            ),
            Text(
              "Предприниматель?",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        )
      ],
    );
  }
}
