import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SearchScreen extends StatelessWidget {
  TextEditingController editingController = TextEditingController();
  FocusNode _focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.flatOrange,
        leading: IconButton(
            icon: Icon(MyIcons.chevron_left),
            onPressed: () => Navigator.pop(context)),
        title: Container(
          width: 400,
          decoration: BoxDecoration(
              color: Color.fromRGBO(240, 240, 240, 1),
              borderRadius: BorderRadius.all(Radius.circular(10.0))),
          child: TextField(
            focusNode: _focusNode,
            maxLines: null,
            onChanged: (value) {},
            onEditingComplete: () {},
            inputFormatters: [
              LengthLimitingTextInputFormatter(71),
            ],
            autofocus: true,
            cursorColor: Colors.orange,
            decoration: InputDecoration(
                hintText: "Пишите описание жалобы",
                suffixIcon: Icon(MyIcons.magnifier, color: Colors.orange),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 15.0, horizontal: 5.0),
                border: InputBorder.none),
          ),
        ),
      ),
      body: Center(
        child: Text("data"),
      ),
    );
  }
}
