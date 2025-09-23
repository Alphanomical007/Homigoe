import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case for user registration
class RegisterUseCase {
  final AuthRepository repository;

  const RegisterUseCase(this.repository);

  /// Execute registration operation
  Future<User> call({
    required String email,
    required String password,
    required String name,
    String? phoneNumber,
  }) async {
    // Validate input
    _validateInput(email, password, name, phoneNumber);

    // Execute registration
    return await repository.register(
      email: email.trim().toLowerCase(),
      password: password,
      name: name.trim(),
      phoneNumber: phoneNumber?.trim(),
    );
  }

  /// Validate registration input
  void _validateInput(String email, String password, String name, String? phoneNumber) {
    if (email.isEmpty) {
      throw ArgumentError('Email cannot be empty');
    }
    if (!_isValidEmail(email)) {
      throw ArgumentError('Invalid email format');
    }
    if (password.isEmpty) {
      throw ArgumentError('Password cannot be empty');
    }
    if (password.length < 8) {
      throw ArgumentError('Password must be at least 8 characters long');
    }
    if (name.isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }
    if (name.length < 2) {
      throw ArgumentError('Name must be at least 2 characters long');
    }
    if (phoneNumber != null && phoneNumber.isNotEmpty && !_isValidPhoneNumber(phoneNumber)) {
      throw ArgumentError('Invalid phone number format');
    }
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validate phone number format
  bool _isValidPhoneNumber(String phoneNumber) {
    return RegExp(r'^\+?[\d\s\-\(\)]{10,}$').hasMatch(phoneNumber);
  }
}