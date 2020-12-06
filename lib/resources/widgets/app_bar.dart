import 'package:flutter/material.dart';

AppBar MyAppBar({String title, BuildContext context}){
  return AppBar(
    title: Text(title),
    backgroundColor: Colors.deepPurple,
    elevation: 0,
    leading: IconButton(
      icon: Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => Navigator.of(context).pop(),
    ),
  );
}