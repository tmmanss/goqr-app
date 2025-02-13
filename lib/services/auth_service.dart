import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Verify phone number
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification if Android supports it
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      onError(e.toString());
    }
  }

  // Verify SMS code and register user
  Future<void> verifyCodeAndRegister({
    required String verificationId,
    required String smsCode,
    required String iin,
    required String password,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    try {
      // Create credential
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      // Sign in with credential
      UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        final phoneQuery = await _firestore
            .collection('users')
            .where('phoneNumber', isEqualTo: userCredential.user!.phoneNumber)
            .get();
        if (phoneQuery.docs.isNotEmpty) {
          throw 'Phone number already registered';
        }

        final iinQuery = await _firestore
            .collection('users')
            .where('iin', isEqualTo: iin)
            .get();
        if (iinQuery.docs.isNotEmpty) {
          throw 'IIN already registered';
        }

        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'phoneNumber': userCredential.user!.phoneNumber,
          'iin': iin,
          'password': password,
          'createdAt': FieldValue.serverTimestamp(),
        });

        onSuccess();
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  // Sign in with phone and password
  Future<void> signInWithPhoneAndPassword({
    required String phoneNumber,
    required String password,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    try {
      // Query Firestore to find user with matching phone number
      QuerySnapshot userQuery = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .where('password',
              isEqualTo:
                  password) // Note: Use proper password verification in production
          .get();

      if (userQuery.docs.isEmpty) {
        onError('Invalid credentials');
        return;
      }

      onSuccess();
    } catch (e) {
      onError(e.toString());
    }
  }
}
