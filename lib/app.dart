import 'package:bibicard_app/presentation/login_page.dart';
import 'package:bibicard_app/presentation/user_info.dart';
import 'package:bibicard_app/presentation/view_users.dart';
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bibicard',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginPage(),
      routes: {
        '/user-info': (context) => const UserInfoScreen(),
        '/view-users': (context) => const ViewUsersScreen(),
      },
    );
  }
}
