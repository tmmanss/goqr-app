import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _phoneNumber;
  String? _password;
  String? _iin;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final phoneNumber = prefs.getString('phoneNumber');
    final password = prefs.getString('password');

    if (phoneNumber != null && password != null) {
      try {
        final userQuery = await FirebaseFirestore.instance
            .collection('users')
            .where('phoneNumber', isEqualTo: phoneNumber)
            .get();

        if (userQuery.docs.isNotEmpty) {
          final userData = userQuery.docs.first.data();
          print(userData);
          setState(() {
            _phoneNumber = userData['phoneNumber'] as String;
            _password = userData['password'] as String;
            _iin = userData['iin'] as String;
            _userId = userQuery.docs.first.id;
          });
        }
      } catch (e) {
        debugPrint('Error loading user data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: _phoneNumber != null && _password != null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Phone: $_phoneNumber'),
                  const SizedBox(height: 8),
                  Text('IIN: $_iin'),
                  const SizedBox(height: 8),
                  Text('User ID: $_userId'),
                  const SizedBox(height: 16),
                  QrImageView(
                    data: _userId ?? '',
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                ],
              )
            : const Text('No user data found.'),
      ),
    );
  }
}
