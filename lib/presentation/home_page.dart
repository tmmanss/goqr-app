// import 'package:bibicard_app/presentation/user_info.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'settings_page.dart';

class HomePage extends StatefulWidget {
  final String phoneNumber;
  const HomePage({super.key, required this.phoneNumber});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _phoneNumber;
  String? _iin;
  String? _refferal;
  late String _docId;

  String? _referralPhone;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadUserData();
    await _loadReferralData();
  }

  Future<void> _loadUserData() async {
    try {
      final phoneNumber = widget.phoneNumber;

      final userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .get();

      if (userQuery.docs.isNotEmpty) {
        final userDoc = userQuery.docs.first;
        final userData = userDoc.data();
        final docId = userDoc.id;

        setState(() {
          _phoneNumber = widget.phoneNumber;
          _iin = userData['iin'] as String;
          _refferal = userData['referral'] ?? '';
          _docId = docId;
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  Future<void> _loadReferralData() async {
    try {
      if (_refferal == null || _refferal!.isEmpty) {
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_refferal)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data();
        setState(() {
          _referralPhone = userData?['phoneNumber'] as String?;
        });
      } else {}
    } catch (e) {
      debugPrint('Error loading referral data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        automaticallyImplyLeading: false,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.person),
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) => const UserInfoScreen(),
          //       ),
          //     );
          //   },
          // ),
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
        child: (_phoneNumber != null && _iin != null && _docId != null)
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_referralPhone != null)
                    Text('Referral Phone: $_referralPhone'),
                  const SizedBox(height: 8),
                  Text('Phone: $_phoneNumber'),
                  const SizedBox(height: 8),
                  Text('IIN: $_iin'),
                  // const SizedBox(height: 8),
                  // Text('Referral ID: ${_refferal}'),
                  // const SizedBox(height: 8),
                  // Text('User ID: ${_docId}'),
                  // const SizedBox(height: 16),
                  QrImageView(
                    data: _docId,
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                  // const SizedBox(height: 24),
                  // ElevatedButton(
                  //   onPressed: () {
                  //     Navigator.pushNamed(context, '/view-users');
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.blue,
                  //     foregroundColor: Colors.white,
                  //   ),
                  //   child: const Text('View All Users'),
                  // ),
                ],
              )
            : const Text('No data'),
      ),
    );
  }
}
