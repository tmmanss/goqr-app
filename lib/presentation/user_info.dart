import 'package:flutter/material.dart';
import '../data/services/service_locator.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _iinController = TextEditingController();
  final _userService = serviceLocator.userService;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _iinController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _nameController.clear();
    _phoneController.clear();
    _iinController.clear();
  }

  Future<void> _submitUserInfo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final cleanPhone = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');

      await _userService.saveUserInfo(
        name: _nameController.text.trim(),
        phone: cleanPhone,
        iin: _iinController.text.trim(),
        onSuccess: () {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('User information saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          _clearForm();
        },
        onError: (error) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unexpected error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Information'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/view-users');
            },
            icon: const Icon(Icons.list),
            tooltip: 'View all users',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                  hintText: 'Enter your full name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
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
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
                  if (cleanValue.length < 10) {
                    return 'Phone number must be at least 10 digits';
                  }
                  if (cleanValue.length > 15) {
                    return 'Phone number is too long';
                  }
                  return null;
                },
                onChanged: (value) {
                  final cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');
                  if (cleanValue.length > 0) {
                    String formatted = '';
                    for (int i = 0; i < cleanValue.length; i++) {
                      if (i == 0) formatted += '(';
                      if (i == 3) formatted += ') ';
                      if (i == 6) formatted += '-';
                      if (i == 8) formatted += '-';
                      formatted += cleanValue[i];
                    }
                    if (formatted != value) {
                      _phoneController.value = TextEditingValue(
                        text: formatted,
                        selection:
                            TextSelection.collapsed(offset: formatted.length),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _iinController,
                decoration: const InputDecoration(
                  labelText: 'IIN',
                  border: OutlineInputBorder(),
                  hintText: 'Enter your IIN',
                  prefixIcon: Icon(Icons.credit_card),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your IIN';
                  }
                  if (value.length != 12) {
                    return 'IIN must be 12 digits';
                  }
                  if (!RegExp(r'^\d+$').hasMatch(value)) {
                    return 'IIN must contain only numbers';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitUserInfo,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/view-users');
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.list),
        tooltip: 'View all users',
      ),
    );
  }
}
