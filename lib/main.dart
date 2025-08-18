import 'package:bibicard_app/app.dart';
import 'package:bibicard_app/data/services/firebase_config_service.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfigService.initialize();
  runApp(const MyApp());
}
