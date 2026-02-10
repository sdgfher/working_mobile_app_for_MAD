import 'package:flutter/foundation.dart';

/// User Data Model
class UserData {
  final String name;
  final String email;
  final String password;

  UserData({
    required this.name,
    required this.email,
    required this.password,
  });
}

/// Authentication Service
/// Manages user credentials, authentication state, and guest mode
class AuthService extends ChangeNotifier {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // In-memory database (simulates a real database)
  // Maps email to UserData
  final Map<String, UserData> _userDatabase = {
    'thadhong07@gmail.com': UserData(
      name: 'Thaddaeus Hong',
      email: 'thadhong07@gmail.com',
      password: 'Dage012@gmail.com@12',
    ),
  };

  // Current logged-in user
  String? _currentUserEmail;

  // Guest mode flag
  bool _isGuestMode = false;

  /// Get current logged-in user email
  String? get currentUserEmail => _currentUserEmail;

  /// Get current logged-in user name
  String? get currentUserName {
    if (_currentUserEmail != null &&
        _userDatabase.containsKey(_currentUserEmail)) {
      return _userDatabase[_currentUserEmail]!.name;
    }
    return null;
  }

  /// Check if user is logged in
  bool get isLoggedIn => _currentUserEmail != null;

  /// Check if user is in guest mode
  bool get isGuestMode => _isGuestMode;

  /// Check if user is authenticated (either logged in or guest)
  bool get isAuthenticated => isLoggedIn || isGuestMode;

  /// Register a new user with name
  /// Returns true if registration successful, false if email already exists
  bool registerUser(String email, String password, String name) {
    // Normalize email to lowercase
    final normalizedEmail = email.toLowerCase();

    // Check if email already exists
    if (_userDatabase.containsKey(normalizedEmail)) {
      return false;
    }

    // Add new user to database
    _userDatabase[normalizedEmail] = UserData(
      name: name,
      email: normalizedEmail,
      password: password,
    );

    notifyListeners();
    return true;
  }

  /// Login user
  /// Returns:
  /// - 'success' if login successful
  /// - 'email_not_found' if email doesn't exist
  /// - 'incorrect_password' if password is wrong
  String login(String email, String password) {
    // Normalize email to lowercase
    final normalizedEmail = email.toLowerCase();

    // Check if email exists
    if (!_userDatabase.containsKey(normalizedEmail)) {
      return 'email_not_found';
    }

    // Check if password matches
    if (_userDatabase[normalizedEmail]!.password != password) {
      return 'incorrect_password';
    }

    // Login successful
    _currentUserEmail = normalizedEmail;
    _isGuestMode = false; // Disable guest mode when logging in
    notifyListeners();
    return 'success';
  }

  /// Get user data by email
  UserData? getUserData(String email) {
    final normalizedEmail = email.toLowerCase();
    return _userDatabase[normalizedEmail];
  }

  /// Enter guest mode (skip login)
  /// Allows user to access app without authentication
  void enterGuestMode() {
    _isGuestMode = true;
    _currentUserEmail = null; // No user email in guest mode
    notifyListeners();
  }

  /// Logout current user or exit guest mode
  void logout() {
    _currentUserEmail = null;
    _isGuestMode = false;
    notifyListeners();
  }

  /// Check if email exists in database
  bool emailExists(String email) {
    final normalizedEmail = email.toLowerCase();
    return _userDatabase.containsKey(normalizedEmail);
  }

  /// Get all registered users (for debugging)
  Map<String, UserData> getAllUsers() {
    return Map.from(_userDatabase);
  }

  /// Get total number of registered users
  int get totalUsers => _userDatabase.length;

  /// Update user password
  /// Returns true if successful, false if email not found
  bool updatePassword(String email, String newPassword) {
    final normalizedEmail = email.toLowerCase();

    if (_userDatabase.containsKey(normalizedEmail)) {
      final existingData = _userDatabase[normalizedEmail]!;

      // Overwrite the entry with the new password, keeping name and email same
      _userDatabase[normalizedEmail] = UserData(
        name: existingData.name,
        email: existingData.email,
        password: newPassword,
      );

      notifyListeners();
      return true;
    }
    return false;
  }
}
