import 'package:flutter/material.dart';

AppBar MyAppBar({String title, BuildContext context, bool hasBackBtn = false}) {
  return AppBar(
    title: Text(title),
    centerTitle: true,
    backgroundColor: Colors.blue[900],
    elevation: 0,
    leading: hasBackBtn
        ? IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          )
        : null,
  );
}
