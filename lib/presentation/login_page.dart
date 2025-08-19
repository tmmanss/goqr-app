import 'package:bibicard_app/presentation/home_page.dart'; 
import 'package:bibicard_app/presentation/qr_scanner_overlay.dart';
import 'package:bibicard_app/presentation/register_page.dart';
import 'package:bibicard_app/data/services/service_locator.dart';
import 'package:bibicard_app/presentation/utils/phone_formatter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneController = TextEditingController();
  final _smsController = TextEditingController();
  final _authService = serviceLocator.authService;
  final MobileScannerController _scannerController = MobileScannerController();
  bool _handlingScan = false;
  String? _verificationId;
  bool _codeSent = false;

  void _startPhoneVerificationLogin() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter phone number')),
      );
      return;
    }

    final cleanPhone = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');

    try {
      final userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('phoneNumber', isEqualTo: '+7$cleanPhone')
          .get();

      if (userQuery.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User with this phone not found')),
        );
        return;
      }

      _authService.verifyPhoneNumber(
        phoneNumber: cleanPhone,
        onCodeSent: (String verificationId) {
          setState(() {
            _verificationId = verificationId;
            _codeSent = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('SMS code sent')),
          );
        },
        onError: (String error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error)),
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _verifyCodeLogin() {
    if (_verificationId == null || _smsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the SMS code')),
      );
      return;
    }

    _authService.verifyCodeAndLogin(
      verificationId: _verificationId!,
      smsCode: _smsController.text,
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

  void _onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        final currentContext = context;
        final scannedUserId = barcode.rawValue!;

        () async {
          if (_handlingScan) return;
          _handlingScan = true;
          try {
            await _scannerController.stop();
            await Future.delayed(const Duration(milliseconds: 150));

            if (!mounted) return;
            Navigator.pop(currentContext);

            final user =
                await serviceLocator.userRepository.getUserInfo(scannedUserId);
            if (user != null) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('scannedUserId', scannedUserId);
              if (!mounted) return;
              Navigator.push(
                currentContext,
                MaterialPageRoute(builder: (_) => const RegisterPage()),
              );
            } else {
              if (mounted) {
                ScaffoldMessenger.of(currentContext).showSnackBar(
                  const SnackBar(content: Text('User not found')),
                );
              }
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(currentContext).showSnackBar(
                const SnackBar(content: Text('Error verifying QR code')),
              );
            }
          }
          _handlingScan = false;
        }();

        break;
      }
    }
  }

  Widget _buildQRView() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
      ),
      body: MobileScanner(
        controller: _scannerController,
        onDetect: _onDetect,
        overlay: const QRScannerOverlay(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: Padding(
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
              onPressed:
                  _codeSent ? _verifyCodeLogin : _startPhoneVerificationLogin,
              child: Text(_codeSent ? 'Verify Code' : 'Send Code'),
            ),
            // const SizedBox(height: 16),
            // ElevatedButton(
            //   onPressed: () {
            //     Navigator.pushNamed(context, '/user-info');
            //   },
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: Colors.green,
            //     foregroundColor: Colors.white,
            //   ),
            //   child: const Text('Submit User Information'),
            // ),
            const Text('Don\'t have an account? Register by QR'),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => _buildQRView(),
                    ),
                  );
                },
                icon: const Icon(Icons.qr_code_scanner, size: 56),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
