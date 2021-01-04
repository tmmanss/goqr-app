import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/models/Company.dart';
import 'package:bibicard_app/models/Payment.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/bounce_effect.dart';
import 'package:bibicard_app/resources/widgets/key_item_button.dart';
import 'package:bibicard_app/resources/widgets/primary_button.dart';
import 'package:bibicard_app/screens/receipt_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef ActionCallBack = void Function(Key key);
typedef KeyCallBack = void Function(Key key);

class QrResultScreen extends StatefulWidget {
  final String scanData;

  QrResultScreen({@required this.scanData});

  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<QrResultScreen> {
  BuildContext scaffoldContext;

  Company company = Company.createEmpty();

  Key _sevenKey = Key('seven');
  Key _eightKey = Key('eight');
  Key _nineKey = Key('nine');
  Key _fourKey = Key('four');
  Key _fiveKey = Key('five');
  Key _sixKey = Key('six');
  Key _oneKey = Key('one');
  Key _twoKey = Key('two');
  Key _threeKey = Key('three');
  Key _zeroKey = Key('zero');
  Key _clearKey = Key('clear');

  double height;
  double width;
  List _currentValues = List();
  double lastValue;
  TextEditingController _textEditingController;
  bool savedLastValue = false;

  int _cashbackValue = 0;
  int _discountValue = 0;
  int resultValue = 0;

  void onKeyTapped(Key key) {
    if (savedLastValue == false && lastValue != null) {
      _currentValues.clear();
      savedLastValue = true;
    }

    if (_currentValues.length < 6) {
      setState(() {
        if (identical(_sevenKey, key)) {
          _currentValues.add('7');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_eightKey, key)) {
          _currentValues.add('8');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_nineKey, key)) {
          _currentValues.add('9');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_fourKey, key)) {
          _currentValues.add('4');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_fiveKey, key)) {
          _currentValues.add('5');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_sixKey, key)) {
          _currentValues.add('6');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_oneKey, key)) {
          _currentValues.add('1');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_twoKey, key)) {
          _currentValues.add('2');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_threeKey, key)) {
          _currentValues.add('3');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_zeroKey, key)) {
          _currentValues.add('0');
          _textEditingController.text = convertToString(_currentValues);
        } else if (identical(_clearKey, key)) {
          if (_currentValues.length > 0) _currentValues.removeLast();
          _textEditingController.text = convertToString(_currentValues);
          log(" -------- ${_textEditingController.text}");
        }
        if (_textEditingController.text.length > 0)
          calculateValue(_textEditingController.text);
        else if (_textEditingController.text.length == 0) calculateValue("0");
      });
    } else {
      if (identical(_clearKey, key)) {
        if (_currentValues.length > 0) _currentValues.removeLast();
        _textEditingController.text = convertToString(_currentValues);
        log(" -------- ${_textEditingController.text}");
      }
      if (_textEditingController.text.length > 0)
        calculateValue(_textEditingController.text);
      else if (_textEditingController.text.length == 0) calculateValue("0");
    }
    // showCustomSnackBar(context, "Максимальная длина суммы 6 цифр", Colors.red, Icon(MyIcons.warning));
  }

  void calculateValue(String money) {
    resultValue = int.tryParse(money);
    log("$money");
    if (resultValue != 0) {
      int discountLocal =
          (resultValue - (resultValue * company.discount) / 100).round();
      int cashLocal =
          ((discountLocal * company.cashback) / 100).round(); // cashback money

      setState(() {
        _cashbackValue = cashLocal;
        _discountValue = discountLocal;
      });
    } else {
      setState(() {
        _cashbackValue = 0;
        _discountValue = 0;
      });
    }
  }

  String convertToString(List values) {
    String val = '';
    print(_currentValues);
    for (int i = 0; i < values.length; i++) {
      val += _currentValues[i];
    }
    return val;
  }

  void initState() {
    super.initState();
    _textEditingController = TextEditingController();

    Map<String, dynamic> data = jsonDecode(this.widget.scanData);

    Api.Instanse.getCompany(data['company_id']).then((value) {
      setState(() {
        company = Company.GetCompany(value);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height;
    //debugPrint('Width :: $width and Height :: $height');
    return Scaffold(
        resizeToAvoidBottomPadding: true,
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 3,
          centerTitle: false,
          backgroundColor: Colors.white,
          leading: Padding(
            padding: const EdgeInsets.all(3.0),
            child: CachedNetworkImage(
              imageUrl: "https://picsum.photos/200/400",
              placeholder: (context, url) => Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.grayTwo,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(
                      backgroundColor: AppColors.primaryColor,
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) =>
                  Center(child: Icon(MyIcons.warning, color: Colors.red)),
              imageBuilder: (context, imageProvider) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Text(
                company.name,
                style: TextStyle(color: Colors.black, fontSize: 17),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  Text(
                    "Кэшбэк " + company.cashback.toString() + "%",
                    style: TextStyle(color: Colors.green, fontSize: 13),
                  ),
                  Text(
                    "Скидка " + company.discount.toString() + "%",
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ],
              )
            ],
          ),
          actions: <Widget>[
            BounceButton(
                icon: Icon(
                  MyIcons.cross,
                  color: Colors.grey,
                  size: 27,
                ),
                shadowLevel: 3,
                isServiceButton: false,
                onPressed: () {
                  Navigator.pop(context);
                }),
          ],
        ),
        body: Builder(
          builder: (BuildContext ctx) {
            scaffoldContext = ctx;
            return Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Container(
                  alignment: Alignment.bottomRight,
                  width: width,
                  color: Colors.grey[100],
                  height: (height / 100) * 10,
                  child: IgnorePointer(
                    child: TextField(
                      enabled: true,
                      controller: _textEditingController,
                      textAlign: TextAlign.right,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(5),
                      ],
                      showCursor: true,
                      style: TextStyle(
                        fontFamily: 'Avenir',
                        fontStyle: FontStyle.normal,
                        color: Colors.black,
                        fontSize: 40.0,
                      ),
                      decoration: InputDecoration.collapsed(
                          hintText: '0',
                          hintStyle:
                              TextStyle(color: Colors.black45, fontSize: 40.0)),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Container(
                      alignment: Alignment.centerRight,
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(10),
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: RichText(
                            text: TextSpan(
                                text: 'Итого ',
                                style: TextStyle(
                                    color: Colors.green, fontSize: 28),
                                children: <TextSpan>[
                              TextSpan(
                                  text: ' =  $_discountValue ₸',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22))
                            ])),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: RichText(
                          text: TextSpan(
                              text: 'Кэшбэк',
                              style:
                                  TextStyle(color: Colors.green, fontSize: 16),
                              children: <TextSpan>[
                            TextSpan(
                                text: ' +$_cashbackValue ₸',
                                style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18))
                          ])),
                    ),
                  ],
                ),
                Container(
                  height: 270,
                  padding: EdgeInsets.all(10.0),
                  color: Colors.grey[100],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            buildKeyItem('7', _sevenKey),
                            buildKeyItem('8', _eightKey),
                            buildKeyItem('9', _nineKey),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            buildKeyItem('4', _fourKey),
                            buildKeyItem('5', _fiveKey),
                            buildKeyItem('6', _sixKey),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            buildKeyItem('1', _oneKey),
                            buildKeyItem('2', _twoKey),
                            buildKeyItem('3', _threeKey),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            KeyItem(
                              key: Key("value"),
                              child: Text(
                                "",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontFamily: 'Avenir',
                                  fontStyle: FontStyle.normal,
                                  fontSize: 50.0,
                                ),
                              ),
                            ),
                            buildKeyItem('0', _zeroKey),
                            KeyItem(
                              key: _clearKey,
                              child: Icon(
                                Icons.backspace,
                                size: 30,
                                color: Colors.grey,
                              ),
                              onKeyTap: onKeyTapped,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PrimaryButton(
                    isLoading: false,
                    color: AppColors.flatOrange,
                    width: 300,
                    height: 50,
                    buttonText: " Оплатить ",
                    onPressed: () {
                      Payment payment = new Payment();
                      payment.summ = _discountValue;
                      payment.userId = CurrentUser.id;
                      payment.isOutcome = false;
                      payment.typeId = 2;
                      Map<String, dynamic> dev_msg = new Map();
                      dev_msg['company_name'] = this.company.name;
                      dev_msg['company_address'] = this.company.address;
                      dev_msg['company_id'] = this.company.id;
                      dev_msg['cashback'] = company.cashback;
                      dev_msg['cashback_value'] = _cashbackValue;
                      dev_msg['discount'] = company.discount;
                      dev_msg['discount_value'] = _discountValue;
                      dev_msg['price'] = resultValue;

                      payment.developerMessage = jsonEncode(dev_msg);

                      Api.Instanse.createPayment(payment).then((value) {
                        print(value['data']);
                        int paymentId = int.tryParse(value['data']);
                        //Navigator.of(context).popUntil((route) => route.isCurrent);
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (BuildContext context) =>
                                    ReceiptScreen(id: paymentId)));
                      }).catchError((obj) {
                        print('error is occurred');
                        if (obj is DioError) {
                          DioError error = obj as DioError;
                          showError(context, error.response.data['message']);
                        }
                      });
                    }),
              ],
            );
          },
        ));
  }

  KeyItem buildKeyItem(String val, Key key) {
    return KeyItem(
      key: key,
      child: Text(
        val,
        style: TextStyle(
          color: Colors.black,
          fontFamily: 'Avenir',
          fontStyle: FontStyle.normal,
          fontSize: 40.0,
        ),
      ),
      onKeyTap: onKeyTapped,
    );
  }
}
