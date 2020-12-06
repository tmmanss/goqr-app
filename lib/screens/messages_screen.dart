import 'dart:convert';

import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/resources/icons/my_icons_icons.dart';
import 'package:bibicard_app/resources/styles/app_colors.dart';
import 'package:bibicard_app/screens/message_details_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MessagesScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _MessagesScreenState();
  }
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<dynamic> messages = [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Сообщения",
            style: TextStyle(color: Colors.white, fontSize: 17)),
        backgroundColor: AppColors.flatPurple,
      ),
      body: SingleChildScrollView(
          child: Column(
              children: this.messages != null && this.messages.length > 0
                  ? this.messages.map<Widget>((e) => _getListTile(e)).toList()
                  : [_noData()])),
    );
  }

  _loadMessages() {
    Api.Instanse.getMessages().then((value) {
      print(value);
      setState(() {
        this.messages = value['data'];
      });
    }).catchError((error) {
      print(error);
    });
  }

  Card _getListTile(item) {
    return Card(
      child: InkWell(
        child: ListTile(
            leading: _image(item),
            title: Text(item['company_name']),
            subtitle: Row(
              children: <Widget>[Text(item['text'])],
            )),
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    MessageDetailsScreen(id: int.parse(item['id'])),
              ));
        },
      ),
    );
  }

  _image(item) {
    if (item['company_img_guid'] != null) {
      return Image.network(
        Api.Instanse.getCompanyImageUrl(item['company_img_guid']),
        width: 50,
      );
    }
    return Image.asset(
      'assets/images/logo.png',
      width: 56,
    );
  }

  _noData() {
    return Padding(
      padding: EdgeInsets.all(20.0),
      child: Align(
        alignment: Alignment.center,
        // Align however you like (i.e .centerRight, centerLeft)
        child: Text("Нет соббщений"),
      ),
    );
  }
}
