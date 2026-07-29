import '../core/constants/app_config.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

abstract class AuthRepository {
  Future<UserProfile> login(String email, String password, {bool remember});
  Future<void> logout();
  Future<bool> isLoggedIn();
  UserProfile? currentUser();
}

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._storage);

  final StorageService _storage;
  UserProfile? _user;

  @override
  Future<UserProfile> login(
    String email,
    String password, {
    bool remember = false,
  }) async {
    // Demo gate — swap for real OAuth/JWT later without touching UI.
    final ok = (email == AppConfig.demoEmail &&
            password == AppConfig.demoPassword) ||
        (email.contains('@') && password.length >= 6);

    if (!ok) {
      throw AuthException('Invalid credentials');
    }

    final first = email.split('@').first;
    final name = first.isEmpty
        ? 'Farmer'
        : '${first[0].toUpperCase()}${first.substring(1)}';

    _user = UserProfile(
      id: 'u1',
      firstName: name,
      lastName: '',
      email: email,
    );

    await _storage.setLoggedIn(true);
    await _storage.setRememberMe(remember);
    await _storage.setUserFirstName(name);
    await _storage.setUserEmail(email);
    if (remember) {
      await _storage.setSavedEmail(email);
    } else {
      await _storage.setSavedEmail(null);
    }
    return _user!;
  }

  @override
  Future<void> logout() async {
    _user = null;
    await _storage.clearSession();
  }

  @override
  Future<bool> isLoggedIn() async {
    if (_storage.isLoggedIn) {
      _user = UserProfile(
        id: 'u1',
        firstName: _storage.userFirstName,
        lastName: '',
        email: _storage.userEmail,
      );
      return true;
    }
    return false;
  }

  @override
  UserProfile? currentUser() => _user;
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}
