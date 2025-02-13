import 'package:bibicard_app/services/auth_service.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _phoneController = TextEditingController();
  final _iinController = TextEditingController();
  final _passwordController = TextEditingController();
  final _smsController = TextEditingController();
  final _authService = AuthService();

  String? _verificationId;
  bool _codeSent = false;

  void _startPhoneVerification() {
    if (_phoneController.text.isEmpty ||
        _iinController.text.isEmpty ||
        _passwordController.text.isEmpty) {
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
      iin: _iinController.text.trim(), // Trim whitespace
      password: _passwordController.text,
      onSuccess: () {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful!')),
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
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: '+7XXXXXXXXXX',
              ),
              keyboardType: TextInputType.phone,
              enabled: !_codeSent,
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
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
              ),
              obscureText: true,
              enabled: !_codeSent,
            ),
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
