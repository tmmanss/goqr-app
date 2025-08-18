import 'package:firebase_auth/firebase_auth.dart';
import '../repositories/user_repository.dart';
import '../repositories/auth_repository.dart';
import '../models/user_model.dart';

class UserService {
  final UserRepository _userRepository;
  final AuthRepository _authRepository;

  UserService({
    UserRepository? userRepository,
    AuthRepository? authRepository,
  })  : _userRepository = userRepository ?? UserRepository(),
        _authRepository = authRepository ?? AuthRepository();

  Future<void> saveUserInfo({
    required String name,
    required String phone,
    required String iin,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    try {
      await _userRepository.saveUserInfo(
        name: name,
        phone: phone,
        iin: iin,
      );
      onSuccess();
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    return await _userRepository.getAllUsers();
  }

  Future<void> saveUserInfoAuthenticated({
    required String name,
    required String phone,
    required String iin,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    try {
      User? currentUser = _authRepository.getCurrentUser();
      if (currentUser == null) {
        onError('User not authenticated');
        return;
      }

      await _userRepository.saveUserInfoAuthenticated(
        uid: currentUser.uid,
        name: name,
        phone: phone,
        iin: iin,
      );

      onSuccess();
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<UserModel?> getCurrentUserInfo() async {
    try {
      User? currentUser = _authRepository.getCurrentUser();
      if (currentUser == null) return null;

      return await _userRepository.getUserInfo(currentUser.uid);
    } catch (e) {
      return null;
    }
  }
}
