import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class FormTextField extends StatelessWidget {
  String title;
  TextEditingController ctrl;
  String validationStr;
  bool isNumeric;
  bool isRequired;
  bool isPassword;
  bool isMultiline;
  bool isAutofocus;

  FormTextField(this.title, this.ctrl,
      {this.isNumeric = false,
      this.isRequired = false,
      this.isMultiline = false,
      this.isPassword = false,
      this.isAutofocus = false});

  @override
  Widget build(BuildContext context) {
    return _entryField();
  }

  Widget _entryField() {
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
            height: 8,
          ),
          TextFormField(
            autofocus: this.isAutofocus,
            controller: this.ctrl,
            obscureText: this.isPassword,
            maxLines: isMultiline ? 8 : 1,
            keyboardType: getTextInputType(),
            decoration: InputDecoration(
                border: InputBorder.none,
                fillColor: Color(0xfff3f3f4),
                filled: true),
            validator: (value) {
              if (this.isRequired && value.isEmpty) {
                return "Заполните поле";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  TextInputType getTextInputType() {
    if (this.isMultiline) return TextInputType.multiline;
    if (this.isNumeric) return TextInputType.number;
    return TextInputType.text;
  }
}
