import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/screens/search_result_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SearchField extends StatelessWidget {
  TextEditingController controller = new TextEditingController(text: "");

  SearchField({this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) {
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SearchResultScreen(
                searchStr: value,
              ),
            ));
      },
      maxLines: null,
      onChanged: (value) {},
      onEditingComplete: () {},
      inputFormatters: [
        LengthLimitingTextInputFormatter(71),
      ],
      style: TextStyle(fontSize: 15),
      cursorColor: Colors.orange,
      decoration: InputDecoration(
          hintText: "Введите название заведения",
          prefixIcon: Icon(MyIcons.search, color: Colors.orange),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15.0, horizontal: 5.0),
          border: InputBorder.none),
    );
  }
}
