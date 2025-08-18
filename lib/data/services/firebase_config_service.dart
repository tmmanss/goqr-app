import 'package:firebase_core/firebase_core.dart';

class FirebaseConfigService {
  static const FirebaseOptions _firebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyCUKvx2XRPCz1cg7yalkXDmRmiqKxY4mCA',
    appId: '1:11193977838:android:c7206b58cfc9a3ed345cff',
    messagingSenderId: '11193977838',
    projectId: 'bibi-card',
    storageBucket: 'bibi-card.appspot.com',
  );

  static Future<void> initialize() async {
    await Firebase.initializeApp(options: _firebaseOptions);
  }

  static FirebaseOptions get options => _firebaseOptions;
}
