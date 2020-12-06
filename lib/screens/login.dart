import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/common/auth.dart';
import 'package:bibicard_app/common/common_utils.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/resources/widgets/primary_button.dart';
import 'package:bibicard_app/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:bibicard_app/screens/registration_screen.dart';

class AuthorizationScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _AuthorizationScreenState();
  }
}

class _AuthorizationScreenState extends State<AuthorizationScreen> {
  int _smsCountdown = 60;
  PageController _pageController = PageController(initialPage: 0);
  Timer _timer;

  String verificationId;

  bool _smsCodeSent = false;

  MaskTextInputFormatter _phoneValueController = MaskTextInputFormatter(
      mask: '(###) ###-##-##',
      filter: {"#": RegExp(r'[0-9]')}); //phone number mask
  TextEditingController _smsCodeValueController = TextEditingController();
  TextEditingController textEditingController = TextEditingController();
  TextEditingController controller = TextEditingController();
  String pinCode;
  String currentText = "";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  ///
  /// UI elements
  ///

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      onLongPress: () {},
      child: ListView(
        children: <Widget>[
          SizedBox(height: 30),
          logo(),
          SizedBox(height: 65),
          NotificationListener<OverscrollIndicatorNotification>(
            onNotification: (overscroll) {
              overscroll.disallowGlow();
              return false;
            },
            child: SizedBox(
              height: 600,
              child: PageView(
                physics: NeverScrollableScrollPhysics(),
                controller: _pageController,
                children: <Widget>[
                  _buildPhoneInputPage(),
                  _buildCodeInputPage()
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Column _buildPhoneInputPage() {
    return Column(
      children: <Widget>[
        SizedBox(height: 35),
        _setHeaderLogin(),
        SizedBox(height: 15),
        _buildPhoneNumberInputField(),
        SizedBox(height: 13),
        _buildTermsArea(),
        SizedBox(height: 30),
        _buildSendButton(),
        SizedBox(height: 13),
        _buildRegistrationButton(),
        _buildSpecialistButtonBottom()
      ],
    );
  }

  Text _setHeaderLogin() {
    return Text('Войти с помощью номера',
        textAlign: TextAlign.start,
        style: TextStyle(
            color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold));
  }

  Center _buildTermsArea() {
    return Center(
        child: InkWell(
            borderRadius: BorderRadius.circular(10.0),
            enableFeedback: true,
            onTap: goRedirectSpecialistApp,
            child: Padding(
                padding: EdgeInsets.all(10.0),
                child: Text.rich(
                  TextSpan(
                    text: 'Продолжая, Вы соглашаетесь c \n',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                    children: <TextSpan>[
                      TextSpan(
                          text: 'правилами сервиса',
                          style: TextStyle(
                            color: Colors.black54,
                            decoration: TextDecoration.underline,
                          )),
                    ],
                  ),
                ))));
  }

  Builder _buildSendButton() {
    return Builder(
        builder: (ctx) => PrimaryButton(
              isLoading: isLoading ? true : false,
              color: AppColors.flatOrange,
              buttonText: 'Получить код',
              height: 40,
              width: 210,
              onPressed: () => _verifyPhoneNumberFirebase(ctx),
            ));
  }

  Builder _buildRegistrationButton() {
    return Builder(
      builder: (ctx) => SizedBox(
          height: 40,
          width: 210, // match_parent
          child: RaisedButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => new RegistrationScreen(),
                  ));
            },
            child: Text("Регистрация"),
          )),
    );
  }

  _buildSpecialistButtonBottom() {
    return Expanded(
      child: Align(
        alignment: FractionalOffset.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(right: 20, left: 20),
          child: Container(
              child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Divider(
                height: 5.0,
              ),
              InkWell(
                  borderRadius: BorderRadius.circular(10.0),
                  splashColor: Colors.blue[300],
                  onTap: goRedirectSpecialistApp,
                  child: SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            'Войдите как Предприниматель',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                                decoration: TextDecoration.underline),
                          )
                        ],
                      )))
            ],
          )),
        ),
      ),
    );
  }

  Column _buildCodeInputPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SizedBox(height: 20),
        Text(
          'Введите код',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 15),
        _buildCodeInputField(),
        SizedBox(height: 20),
        _buildCountDownSection(),
        SizedBox(height: 20),
        _buildCodeInputButtons(),
        SizedBox(height: 10),
      ],
    );
  }

  Flexible _buildCountDownSection() {
    return Flexible(
        child: SizedBox(
      height: 65,
      width: 220,
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
            style: TextStyle(
              fontSize: 14.0,
              color: Colors.black,
            ),
            children: _smsCodeSent
                ? <TextSpan>[
                    TextSpan(text: 'Вы получите SMS код на \n '),
                    TextSpan(
                        text: '+7 ${_phoneValueController.getMaskedText()}',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: ' в течение  $_smsCountdown сек. \n '),
                  ]
                : <TextSpan>[
                    TextSpan(
                        text: 'Вы можете попробовать еще раз',
                        style: TextStyle(fontSize: 15, color: Colors.black)),
                  ]),
      ),
    ));
  }

  SizedBox _buildPhoneNumberInputField() {
    return SizedBox(
      width: 230,
      child: Container(
          padding: EdgeInsets.only(left: 10.0),
          decoration: BoxDecoration(
              color: Color.fromRGBO(235, 235, 240, 1),
              borderRadius: BorderRadius.all(Radius.circular(10.0))),
          child: TextField(
            cursorColor: AppColors.flatOrange,
            cursorRadius: Radius.circular(10.0),
            cursorWidth: 3.0,
            inputFormatters: [_phoneValueController],
            keyboardType: TextInputType.phone,
            controller: textEditingController,
            decoration: InputDecoration(
              hintStyle: TextStyle(fontSize: 18, color: Colors.grey),
              hintText: '(777) 777 77 77',
              border: InputBorder.none,
              prefixIcon: Container(
                alignment: Alignment.center,
                width: 70,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: Image.asset("assets/images/kaz_flag.png"),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Text(
                        "+7",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            style: TextStyle(fontSize: 19),
          )),
    );
  }

  Center _buildCodeInputField() {
    return Center(
        child: Padding(
      padding: EdgeInsets.only(left: 50.0, right: 50.0),
      child: ClipPath(
          clipper: ShapeBorderClipper(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          child: PinCodeTextField(
            length: 6,
            autoFocus: true,
            borderRadius: BorderRadius.all(Radius.circular(40.0)),
            obsecureText: false,
            borderWidth: 2.0,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            textStyle: TextStyle(fontSize: 25),
            animationType: AnimationType.fade,
            shape: PinCodeFieldShape.underline,
            animationDuration: Duration(milliseconds: 250),
            fieldHeight: 45,
            fieldWidth: 30,
            // enableActiveFill: true,
            activeFillColor: AppColors.flatOrange,
            inactiveColor: Colors.black,
            activeColor: Colors.grey,
            backgroundColor: Colors.white,
            textInputType: TextInputType.number,
            onChanged: (value) {
              setState(() {
                currentText = value;
                if (currentText.length == 6)
                  pinCode = currentText;
                else
                  pinCode = currentText;
              });
            },
          )),
    ));
  }

  SizedBox _buildCodeInputButtons() {
    return SizedBox(
      width: 180,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            children: <Widget>[
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor,
                ),
                child: FloatingActionButton(
                  highlightElevation: 5,
                  backgroundColor:
                      (_smsCodeSent ? Colors.grey : AppColors.flatOrange),
                  elevation: 3,
                  heroTag: "again",
                  child: Icon(
                    MyIcons.redo,
                    color: Colors.white,
                    size: 25,
                  ),
                  onPressed: _smsCodeSent
                      ? null
                      : () => _pageController.animateToPage(0,
                          duration: Duration(milliseconds: 450),
                          curve: Curves.ease),
                  tooltip: "Повторить еще раз",
                ),
              ),
              Text("Повторить", style: TextStyle(fontSize: 12)),
            ],
          ),
          Column(
            children: <Widget>[
              Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  child: Builder(
                      builder: (ctx) => FloatingActionButton(
                          backgroundColor: AppColors.flatOrange,
                          elevation: 3,
                          heroTag: "confirm",
                          child: Icon(MyIcons.chevron_right,
                              color: Colors.white, size: 25),
                          onPressed: () {
                            _sendPinCode(ctx);
                          }
                          // sending verific  ation code from firebase to firebase and Backend
                          ))),
              Text("Подтвердить",
                  textAlign: TextAlign.start, style: TextStyle(fontSize: 12))
            ],
          )
        ],
      ),
    );
  }

////////////////////////
//// ui related functions
///////////////////////
  void _verifyPhoneNumberFirebase(BuildContext cxt) {
    FocusScope.of(cxt).requestFocus(FocusNode());
    String formattedPhone = _phoneValueController
        .getUnmaskedText()
        .replaceAll(RegExp(r'\s\b|\b\s'), '');
    String phoneNumber = "+7" + formattedPhone;
    if (phoneNumber.length < 12) {
      showCustomSnackBar(cxt, 'Введите действующий номер телефона', Colors.red,
          Icon(MyIcons.warning), 3);
    } else {
      Api.Instanse.checkUser(phoneNumber).then((value) {
        print(value);
        print(value['data']);
        if (value['data'] == true) {
          verifyPhone(phoneNumber);
          setState(() {
            _smsCodeSent = true;
          });
          _pageController.animateToPage(1,
              duration: Duration(milliseconds: 850), curve: Curves.easeInCubic);
          _startSmsTimer();
        } else {
          showError(cxt, "Пользователь с таким номером не существует");
        }
      });
    }
  }

  void _sendPinCode(BuildContext ctx) async {
    print('_sendPinCode()');
    if (pinCode == null || pinCode.length != 6) {
      showCustomSnackBar(ctx, 'Пожалуйста введите код корректно!', Colors.red,
          Icon(MyIcons.warning), 3);
    } else {
      showCustomSnackBar(
        ctx,
        'Загрузка...',
        Colors.green,
        CircularProgressIndicator(
          backgroundColor: AppColors.primaryColor,
        ),
      );
      AuthService().signInWithOTP(pinCode, verificationId, () {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (BuildContext context) => HomeScreen()));
      }, (String msg) {
        print('asdada sd ad asd');
        print(msg);
        showCustomSnackBar(ctx, msg, Colors.red, Icon(MyIcons.warning), 3);
      });
    }
  }

  void _startSmsTimer() {
    if (this.mounted) {
      _timer = Timer.periodic(Duration(seconds: 1), (Timer timer) {
        if (this.mounted)
          setState(() {
            if (_smsCountdown < 1) {
              _smsCountdown = 60;
              _timer.cancel();
              if (this.mounted)
                setState(() {
                  _smsCodeSent = false;
                  //_codeValueController = null;
                });
            } else {
              _smsCountdown = _smsCountdown - 1;
            }
          });
      });
    }
  }

  Future<void> verifyPhone(phoneNo) async {
    final PhoneVerificationCompleted verified = (AuthCredential authResult) {
      AuthService().signIn(authResult);
    };

    final PhoneVerificationFailed verificationfailed =
        (AuthException authException) {
      print('${authException.message}');
    };

    final PhoneCodeSent smsSent = (String verId, [int forceResend]) {
      this.verificationId = verId;
      setState(() {
        this._smsCodeSent = true;
      });
    };

    final PhoneCodeAutoRetrievalTimeout autoTimeout = (String verId) {
      this.verificationId = verId;
    };

    await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNo,
        timeout: const Duration(seconds: 5),
        verificationCompleted: verified,
        verificationFailed: verificationfailed,
        codeSent: smsSent,
        codeAutoRetrievalTimeout: autoTimeout);
  }

  @override
  void dispose() {
    super.dispose();
    if (_phoneValueController != null) _phoneValueController = null;
    _timer?.cancel();
    _smsCodeValueController?.clear();
    textEditingController?.clear();
    controller?.clear();
  }
}
