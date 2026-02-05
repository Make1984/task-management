import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import '../models/user.dart' as models;

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';

  // Hash password for security
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Get all users from storage
  Future<Map<String, dynamic>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) return {};
    return Map<String, dynamic>.from(json.decode(usersJson));
  }

  // Save users to storage
  Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, json.encode(users));
  }

  // Get current user
  Future<models.AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);
    if (userJson == null) return null;
    return models.AppUser.fromJson(json.decode(userJson));
  }

  // Save current user
  Future<void> _saveCurrentUser(models.AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, json.encode(user.toJson()));
  }

  // Clear current user
  Future<void> _clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Sign up with email and password
  Future<models.AppUser?> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final users = await _getUsers();

    // Check if user already exists
    if (users.containsKey(email)) {
      throw 'このメールアドレスは既に使用されています。';
    }

    // Validate email
    if (!email.contains('@')) {
      throw '無効なメールアドレスです。';
    }

    // Validate password
    if (password.length < 6) {
      throw 'パスワードは6文字以上である必要があります。';
    }

    // Create new user
    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    final hashedPassword = _hashPassword(password);

    users[email] = {
      'id': userId,
      'email': email,
      'displayName': displayName,
      'password': hashedPassword,
    };

    await _saveUsers(users);

    final user = models.AppUser(
      id: userId,
      email: email,
      displayName: displayName,
    );

    await _saveCurrentUser(user);
    return user;
  }

  // Sign in with email and password
  Future<models.AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    final users = await _getUsers();

    // Check if user exists
    if (!users.containsKey(email)) {
      throw 'ユーザーが見つかりません。';
    }

    final userData = users[email];
    final hashedPassword = _hashPassword(password);

    // Check password
    if (userData['password'] != hashedPassword) {
      throw 'パスワードが間違っています。';
    }

    final user = models.AppUser(
      id: userData['id'],
      email: userData['email'],
      displayName: userData['displayName'],
    );

    await _saveCurrentUser(user);
    return user;
  }

  // Sign out
  Future<void> signOut() async {
    await _clearCurrentUser();
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }
}
