import 'auth_service.dart';
import 'user_service.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  // Repositories
  late final AuthRepository _authRepository = AuthRepository();
  late final UserRepository _userRepository = UserRepository();

  // Services
  late final AuthService _authService = AuthService(
    authRepository: _authRepository,
    userRepository: _userRepository,
  );
  late final UserService _userService = UserService(
    userRepository: _userRepository,
    authRepository: _authRepository,
  );

  // Getters
  AuthService get authService => _authService;
  UserService get userService => _userService;
  AuthRepository get authRepository => _authRepository;
  UserRepository get userRepository => _userRepository;

  // Reset method for testing
  void reset() {
    // This method can be used to reset services for testing purposes
  }
}

// Global instance
final serviceLocator = ServiceLocator();
