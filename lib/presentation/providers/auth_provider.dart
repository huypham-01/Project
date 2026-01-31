import 'package:flutter/material.dart';
import 'package:todo/data/models/auth_token_model.dart';
import '../../domain/usecases/auth_user.dart';
import '../../core/constants/helper.dart';
import '../../services/secure_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthUser authUser;
  final SecureStorageService storage;
  AuthUserModel? currentUser;

  bool loading = false;
  bool hasLoggedOut = false;
  bool isAuthenticated;
  String? error; // ✅ Thêm error message

  AuthProvider({
    required this.authUser,
    required this.storage,
    required bool initialAuth,
  }) : isAuthenticated = initialAuth;

  // =========================
  // LOGIN
  // =========================
  Future<bool> login(String username, String password) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final token = await authUser(username, password);
      await storage.saveAccessToken(token.accessToken);

      currentUser = TokenUtils.decodeUser(token.accessToken);
      isAuthenticated = true;
      return true;
    } catch (e) {
      error = _mapError(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // =========================
  // LOGOUT (manual / auto)
  // =========================
  Future<void> logout() async {
    hasLoggedOut = true;
    debugPrint('LOGOUT CALLED');
    await storage.clearAll();
    debugPrint('TOKEN AFTER LOGOUT: ${await storage.getAccessToken()}');

    isAuthenticated = false;
    currentUser = null;
    error = null;

    notifyListeners();
  }

  // =========================
  // 🔥 SYNC STATE (TOKEN HẾT HẠN)
  // =========================
  Future<void> syncAuthState() async {
    if (hasLoggedOut) return;
    final token = await storage.getAccessToken();

    if (token == null || token.isEmpty || TokenUtils.isExpired(token)) {
      _setUnauthenticated();
      return;
    }

    currentUser = TokenUtils.decodeUser(token);
    isAuthenticated = true;
    notifyListeners();
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await authUser.changePass(
        oldPassword: oldPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // =========================
  // CLEAR ERROR
  // =========================
  void clearError() {
    error = null;
    notifyListeners();
  }

  // =========================
  // INTERNAL
  // =========================
  void _setUnauthenticated() {
    isAuthenticated = false;
    currentUser = null;
    error = null;

    notifyListeners();
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('Invalid credentials')) {
      return 'Invalid username or password';
    }
    if (msg.contains('Network')) {
      return 'Network error. Please check your connection';
    }
    if (msg.contains('timeout')) {
      return 'Request timeout. Please try again';
    }
    return 'Login failed. Please try again';
  }
}
