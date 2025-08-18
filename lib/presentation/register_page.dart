import 'package:bibicard_app/data/services/service_locator.dart';
import 'package:bibicard_app/presentation/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bibicard_app/presentation/utils/phone_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _phoneController = TextEditingController();
  final _iinController = TextEditingController();
  final _smsController = TextEditingController();
  String? referral;
  final String _uid = '';
  final _authService = serviceLocator.authService;

  String? _verificationId;
  bool _codeSent = false;

  @override
  void initState() {
    super.initState();
    _loadReferral();
  }

  Future<void> _loadReferral() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      referral = prefs.getString('scannedUserId');
    });
  }

  void _startPhoneVerification() {
    if (_phoneController.text.isEmpty || _iinController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    _authService.verifyPhoneNumber(
      phoneNumber: _phoneController.text,
      onCodeSent: (String verificationId) {
        setState(() {
          _verificationId = verificationId;
          _codeSent = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SMS code sent!')),
        );
      },
      onError: (String error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      },
    );
  }

  void _verifyCode() {
    if (_smsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter SMS code')),
      );
      return;
    }

    _authService.verifyCodeAndRegister(
      verificationId: _verificationId!,
      smsCode: _smsController.text,
      iin: _iinController.text.trim(),
      referral: referral ?? '',
      uid: _uid,
      onSuccess: (String phoneNumber) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login successful! uid')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => HomePage(
                    phoneNumber: phoneNumber,
                  )),
        );
      },
      onError: (String error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone',
                border: OutlineInputBorder(),
                hintText: 'Enter your phone number',
                prefixIcon: Icon(Icons.phone),
                prefixText: '+7 ',
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
                PhoneFormatter(),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your phone number';
                }
                final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
                if (cleanValue.length < 10) {
                  return 'Phone number must be 10 digits';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _iinController,
              decoration: const InputDecoration(
                labelText: 'IIN',
                hintText: '12 digits',
              ),
              keyboardType: TextInputType.number,
              maxLength: 12,
              enabled: !_codeSent,
            ),
            const SizedBox(height: 16),
            if (_codeSent) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _smsController,
                decoration: const InputDecoration(
                  labelText: 'SMS Code',
                  hintText: '6-digit code',
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _codeSent ? _verifyCode : _startPhoneVerification,
              child: Text(_codeSent ? 'Verify Code' : 'Register'),
            ),
          ],
        ),
      ),
    );
  }
}
