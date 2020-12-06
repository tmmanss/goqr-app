import 'package:bibicard_app/providers/users_model.dart';
import 'package:bibicard_app/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'common/auth.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => UsersModel(),
      child: MaterialApp(
        title: 'Bibi Card',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          platform: TargetPlatform.iOS,
          primarySwatch: Colors.deepOrange,
        ),
        home: AuthService().handleAuth(),
      ),
    );
  }
}
