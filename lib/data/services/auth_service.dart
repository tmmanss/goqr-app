import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

class AuthService {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  AuthService({
    AuthRepository? authRepository,
    UserRepository? userRepository,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _userRepository = userRepository ?? UserRepository();

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    try {
      await _authRepository.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onCodeSent: onCodeSent,
        onError: onError,
      );
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<void> verifyCodeAndRegister({
    required String verificationId,
    required String smsCode,
    required String iin,
    required String referral,
    required String uid,
    required Function(String phoneNumber) onSuccess,
    required Function(String) onError,
  }) async {
    try {
      final userCredential = await _authRepository.verifyCodeAndSignIn(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      if (userCredential.user != null) {
        final phoneExists = await _userRepository.checkPhoneNumberExists(
          userCredential.user!.phoneNumber!,
        );
        if (phoneExists) {
          throw 'Phone number already registered';
        }

        final iinExists = await _userRepository.checkIinExists(iin);
        if (iinExists) {
          throw 'IIN already registered';
        }

        await _userRepository.createUserProfile(
          uid: userCredential.user!.uid,
          referral: referral,
          phoneNumber: userCredential.user!.phoneNumber!,
          iin: iin,
        );

        onSuccess(userCredential.user!.phoneNumber!);
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<void> verifyCodeAndLogin({
    required String verificationId,
    required String smsCode,
    required Function(String phoneNumber) onSuccess,
    required Function(String) onError,
  }) async {
    try {
      final userCredential = await _authRepository.verifyCodeAndSignIn(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final user = userCredential.user;
      if (user != null) {
        final phoneNumber = user.phoneNumber;
        if (phoneNumber != null) {
          onSuccess(phoneNumber);
        } else {
          onError('Phone number is null');
        }
      } else {
        onError('Login failed');
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  User? getCurrentUser() {
    return _authRepository.getCurrentUser();
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }
}
