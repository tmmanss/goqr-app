import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bibicard_app/screens/widgets/drawer.dart';
import 'package:bibicard_app/screens/widgets/my_appBar.dart';

class RegistrationScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  int selectedSex;
  int selectedAdType;
  List<dynamic> adTypes = [];
  bool myOptionIsVisible;

  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final firstNameCtrl = TextEditingController();
  final surNameCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final myOptionCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedSex = 2;
    myOptionIsVisible = false;
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
        drawer: DrawerWidget(),
        appBar: MyAppBar(title: "Регистрация пользователя", context: context),
        body: Container(
          constraints: BoxConstraints.expand(),
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage("assets/images/background.jpg"),
                  fit: BoxFit.cover)),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                vertical: height / 20, horizontal: width / 8),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  formTextField("Email", this.emailCtrl, {}),
                  formTextField("Телефон", this.phoneCtrl, {}),
                  formTextField("Имя", this.firstNameCtrl, {}),
                  formTextField("Фамилия", this.surNameCtrl, {}),
                  formTextField("Возраст", this.ageCtrl, {'isNumeric': true}),
                  sizedbox(10),
                  Container(
                    decoration: getBoxDecoration(),
                    child: Column(
                      children: createSexesRadioBtnList(),
                    ),
                  ),
                  sizedbox(20),
                  Container(
                    decoration: getBoxDecoration(),
                    child: this.adTypes != null
                        ? Column(
                            children: [
                              sizedbox(10),
                              Text(
                                "Как вы узнали об акции?",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              ...createAddTypesRadioBtnList(),
                              this.myOptionIsVisible
                                  ? Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 4),
                                      child: formTextField(
                                          "Свой вариант", myOptionCtrl, {}),
                                    )
                                  : Container(),
                            ],
                          )
                        : Container(),
                  ),
                  sizedbox(16),
                  _buildSubmitBtn(),
                ],
              ),
            ),
          ),
        ));
  }

  Widget formTextField(label, ctrl, options) {
    return Container(
      height: 44,
      margin: EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: ctrl,
        style: TextStyle(backgroundColor: Colors.white, fontSize: 15),
        keyboardType: this.getTextInputType(options),
        decoration: InputDecoration(
            border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4))),
            labelText: label,
            fillColor: Colors.white,
            filled: true),
        validator: (value) {
          if (value.isEmpty) {
            return "Заполните поле";
          }
          return null;
        },
      ),
    );
  }

  TextInputType getTextInputType(options) {
    if (options.containsKey('isNumeric') && options['isNumeric'])
      return TextInputType.number;
    /*
    if (options.containsKey('isMultiline') && options.isMultiline)
      return TextInputType.multiline;
    if (options.containsKey('isNumeric') && options.isNumeric)
      return TextInputType.number;
      */
    return TextInputType.text;
  }

  List<Widget> createSexesRadioBtnList() {
    List<Widget> widgets = [];
    var src = [
      {'id': 1, 'name': "Мужчина"},
      {'id': 2, 'name': "Женщина"}
    ];
    for (var item in src) {
      widgets.add(RadioListTile(
        value: item['id'],
        groupValue: selectedSex,
        title: Text(item['name']),
        onChanged: (e) => {
          setState(() {
            this.selectedSex = item['id'];
          })
        },
        activeColor: Colors.grey,
      ));
    }

    return widgets;
  }

  List<Widget> createAddTypesRadioBtnList() {
    List<Widget> widgets = [];

    for (var item in this.adTypes) {
      widgets.add(RadioListTile(
        value: int.parse(item['Id']),
        groupValue: selectedAdType,
        title: Text(item['Name']),
        onChanged: (e) => {
          setState(() {
            this.selectedAdType = int.parse(item['Id']);
            this.myOptionIsVisible = this.selectedAdType == 9;
          })
        },
        activeColor: Colors.grey,
      ));
    }

    return widgets;
  }

  Widget sizedbox(double height) {
    return SizedBox(
      height: height,
    );
  }

  BoxDecoration getBoxDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(4),
      color: Colors.white,
    );
  }

  Builder _buildSubmitBtn() {
    return Builder(
        builder: (ctx) => SizedBox(
              width: double.infinity,
              height: 40,
              child: RaisedButton(
                  color: Colors.orange,
                  child: Text(
                    "Отправить",
                    style: TextStyle(fontSize: 16),
                  ),
                  onPressed: () {}),
            ));
  }

  Object getData() {
    return {
      'Email': this.emailCtrl.text,
      'PhoneNumber': this.phoneCtrl.text,
      'FirstName': this.firstNameCtrl.text,
      'Surname': this.surNameCtrl.text,
      'Age': this.ageCtrl.text,
      'Sex': this.selectedSex,
      'AdTypeId': this.selectedAdType,
      'MyAdType': this.myOptionCtrl.text
    };
  }

  showSnackBar(ctx, msg) {
    final snackBar = SnackBar(
      content: Text(msg),
      action: SnackBarAction(
        label: 'Ок',
        onPressed: () {
          // Some code to undo the change.
        },
      ),
    );

    // Find the Scaffold in the widget tree and use
    // it to show a SnackBar.
    Scaffold.of(ctx).showSnackBar(snackBar);
  }

  navigateTo(ctx, widget) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) => widget,
        ));
  }

  clearForm() {
    setState(() {
      this.selectedSex = 2;
      this.myOptionIsVisible = false;
      this.selectedAdType = 0;
      this.emailCtrl.clear();
      this.phoneCtrl.clear();
      this.firstNameCtrl.clear();
      this.surNameCtrl.clear();
      this.ageCtrl.clear();
      //this.emailCtrl = TextEditingController();
    });
  }

  getFormValidationMessage() {}
}
