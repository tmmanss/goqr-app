import 'package:cached_network_image/cached_network_image.dart';
import 'package:bibicard_app/common/api.dart';
import 'package:bibicard_app/screens/company_screen.dart';
import 'package:bibicard_app/screens/detailed_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SingleImageView extends StatelessWidget {
  String url;
  final GlobalKey<ScaffoldState> _scaffoldKey = new GlobalKey<ScaffoldState>();

  SingleImageView(this.url);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.purple,
        actions: <Widget>[
          _popupMenu(),
        ],
      ),
      body: GestureDetector(
        child: Center(
          child: Image.network(this.url),
        ),
      ),
    );
  }

  _popupMenu() {
    return PopupMenuButton<String>(
      onSelected: handleClick,
      itemBuilder: (BuildContext context) {
        return {
          'Удалить',
        }.map((String choice) {
          return PopupMenuItem<String>(
            value: choice,
            child: Text(choice),
          );
        }).toList();
      },
    );
  }

  void handleClick(String value) {
    switch (value) {
      case 'Удалить':
        _deleteImage();
        break;
      case 'Settings':
        break;
    }
  }

  _deleteImage() {
    Api.Instanse.delete(this.url, null).then((value) {
      Navigator.of(_scaffoldKey.currentState.context).pop();
      print(value);
    }).catchError((error) {
      print(error);
    });
  }
}
