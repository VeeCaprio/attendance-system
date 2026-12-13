import 'package:flutter/foundation.dart';
import 'package:attendance_mobile/core/network/api_exception.dart';
import 'package:attendance_mobile/core/storage/secure_storage.dart';
import 'package:attendance_mobile/data/models/user_model.dart';
import 'package:attendance_mobile/data/models/employee_model.dart';
import 'package:attendance_mobile/data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  UserModel? _user;
  EmployeeModel? _employee;
  String? _token;
  String? _role;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  UserModel? get user => _user;
  EmployeeModel? get employee => _employee;
  String? get token => _token;
  String? get role => _role;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isInitialized => _isInitialized;
  String? get error => _error;

  Future<bool> initialize() async {
    if (_isInitialized) return isAuthenticated;
    _isInitialized = true;

    try {
      final token = await SecureStorage.getToken();
      if (token != null && token.isNotEmpty) {
        _token = token;
        _role = await SecureStorage.getString('user_role');
        final userJson = await SecureStorage.getUser();
        if (userJson != null) {
          _user = UserModel.fromJson(userJson);
        }
        final empJson = await SecureStorage.getEmployee();
        if (empJson != null) {
          _employee = EmployeeModel.fromJson(empJson);
        }
        notifyListeners();
      }
    } catch (e) {
      // Data sesi rusak/tidak terbaca: bersihkan agar aplikasi tidak
      // tertahan di layar loading dan user bisa login ulang.
      debugPrint('INIT SESSION ERROR: $e');
      _token = null;
      _user = null;
      _employee = null;
      _role = null;
      try {
        await SecureStorage.clearAll();
      } catch (_) {}
    }
    return isAuthenticated;
  }

  Future<bool> login({
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repository.login(
        email: email,
        password: password,
        role: role,
      );

      debugPrint('LOGIN RESPONSE: $data');

      // Validasi response dari backend
      if (data['success'] == false) {
        throw ApiException(
          message: data['message'] ?? 'Login gagal',
          data: data,
        );
      }

      final token = data['token'] ?? data['access_token'];
      if (token == null || token.toString().isEmpty) {
        throw ApiException(message: 'Token tidak diterima dari server');
      }

      final userModel = UserModel.fromJson(
        data['user'] is Map ? data['user'] : {},
      );
      _token = token.toString();
      _user = userModel;

      // Employee bisa null, handle dengan aman
      if (data['employee'] is Map && data['employee'].isNotEmpty) {
        _employee = EmployeeModel.fromJson(data['employee']);
      }

      _role = role;

      await SecureStorage.saveToken(_token!);
      await SecureStorage.saveUser(userModel.toJson());
      await SecureStorage.saveString('user_role', role);
      if (_employee != null) {
        await SecureStorage.saveEmployee(_employee!.toJson());
      }

      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      if (e is ApiException) {
        _error = e.message;
      } else if (e is Exception) {
        _error = e.toString();
      } else {
        _error = 'Login gagal: $e';
      }
      debugPrint('LOGIN ERROR: $_error');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.logout();
    } catch (_) {
      // Abaikan error logout dari server, tetap clear lokal
    }

    _token = null;
    _user = null;
    _employee = null;
    _role = null;
    await SecureStorage.clearAll();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return true;
    } catch (e) {
      _error = e is ApiException ? e.message : e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
