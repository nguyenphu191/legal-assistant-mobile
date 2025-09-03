// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';

import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  final firebase_auth.FirebaseAuth _firebaseAuth =
      firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  // State variables
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _currentUser != null;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _initializeAuth();
  }

  /// Khởi tạo authentication và lắng nghe thay đổi trạng thái
  Future<void> _initializeAuth() async {
    _setLoading(true);

    try {
      // Lắng nghe thay đổi auth state
      _firebaseAuth
          .authStateChanges()
          .listen((firebase_auth.User? firebaseUser) async {
        if (firebaseUser != null) {
          await _loadUserProfile(firebaseUser.uid);
          _logger.i('User authenticated: ${firebaseUser.email}');
        } else {
          _currentUser = null;
          _logger.i('User signed out');
        }

        if (!_isInitialized) {
          _isInitialized = true;
        }

        _setLoading(false);
      });
    } catch (e) {
      _logger.e('Auth initialization failed: $e');
      _setError('Lỗi khởi tạo xác thực');
      _isInitialized = true;
      _setLoading(false);
    }
  }

  /// Tải thông tin user từ Firestore
  Future<void> _loadUserProfile(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        _currentUser = UserModel.fromFirestore(doc);
        _logger.i('User profile loaded: ${_currentUser?.email}');
      } else {
        _logger.w('User profile not found in Firestore');
        _setError('Không tìm thấy thông tin người dùng');
      }
    } catch (e) {
      _logger.e('Failed to load user profile: $e');
      _setError('Lỗi tải thông tin người dùng');
    }
  }

  /// Đăng ký tài khoản mới
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    String? company,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Tạo tài khoản Firebase Auth
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Tạo document user trong Firestore
        await _createUserDocument(
          credential.user!,
          displayName,
          company,
        );

        // Tải lại thông tin user
        await _loadUserProfile(credential.user!.uid);

        _logger.i('Registration successful: $email');
        return true;
      }

      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Registration FirebaseAuthException: ${e.code} - ${e.message}');
      _handleAuthException(e);
      return false;
    } catch (e) {
      _logger.e('Registration error: $e');
      _setError('Lỗi không xác định khi đăng ký');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Đăng nhập
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await _loadUserProfile(credential.user!.uid);
        _logger.i('Login successful: $email');
        return true;
      }

      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger.e('Login FirebaseAuthException: ${e.code} - ${e.message}');
      _handleAuthException(e);
      return false;
    } catch (e) {
      _logger.e('Login error: $e');
      _setError('Lỗi không xác định khi đăng nhập');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Đăng xuất
  Future<bool> logout() async {
    _setLoading(true);

    try {
      await _firebaseAuth.signOut();
      _currentUser = null;
      _logger.i('User logged out successfully');
      return true;
    } catch (e) {
      _logger.e('Logout error: $e');
      _setError('Lỗi khi đăng xuất');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Tạo document user trong Firestore
  Future<void> _createUserDocument(
    firebase_auth.User firebaseUser,
    String displayName, [
    String? company,
  ]) async {
    final now = DateTime.now();
    final userData = {
      'uid': firebaseUser.uid,
      'email': firebaseUser.email,
      'displayName': displayName,
      'company': company ?? '',
      'role': 'user',
      'photoURL': firebaseUser.photoURL,
      'emailVerified': firebaseUser.emailVerified,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(firebaseUser.uid)
        .set(userData);

    _logger.i('User document created in Firestore');
  }

  /// Cập nhật thông tin người dùng
  Future<bool> updateUserProfile({
    String? displayName,
    String? company,
    String? photoURL,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final updates = <String, dynamic>{
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (displayName != null) updates['displayName'] = displayName;
      if (company != null) updates['company'] = company;
      if (photoURL != null) updates['photoURL'] = photoURL;

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .update(updates);

      // Cập nhật Firebase Auth profile nếu cần
      if (displayName != null || photoURL != null) {
        await _firebaseAuth.currentUser?.updateDisplayName(displayName);
        await _firebaseAuth.currentUser?.updatePhotoURL(photoURL);
      }

      // Reload user profile
      await _loadUserProfile(_currentUser!.uid);

      _logger.i('User profile updated successfully');
      return true;
    } catch (e) {
      _logger.e('Profile update error: $e');
      _setError('Lỗi cập nhật thông tin');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Reset mật khẩu
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      _logger.i('Password reset email sent to: $email');
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _logger
          .e('Password reset FirebaseAuthException: ${e.code} - ${e.message}');
      _handleAuthException(e);
      return false;
    } catch (e) {
      _logger.e('Password reset error: $e');
      _setError('Lỗi gửi email đặt lại mật khẩu');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Xử lý các lỗi Firebase Auth
  void _handleAuthException(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        _setError('Không tìm thấy tài khoản với email này');
        break;
      case 'wrong-password':
        _setError('Mật khẩu không chính xác');
        break;
      case 'email-already-in-use':
        _setError('Email này đã được sử dụng');
        break;
      case 'weak-password':
        _setError('Mật khẩu quá yếu (tối thiểu 6 ký tự)');
        break;
      case 'invalid-email':
        _setError('Định dạng email không hợp lệ');
        break;
      case 'user-disabled':
        _setError('Tài khoản đã bị vô hiệu hóa');
        break;
      case 'too-many-requests':
        _setError('Quá nhiều yêu cầu. Vui lòng thử lại sau');
        break;
      case 'network-request-failed':
        _setError('Lỗi kết nối mạng. Kiểm tra kết nối internet');
        break;
      case 'invalid-credential':
        _setError('Thông tin đăng nhập không hợp lệ');
        break;
      default:
        _setError(e.message ?? 'Lỗi xác thực không xác định');
    }
  }

  /// Set loading state
  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Clear error manually (từ UI)
  void clearError() {
    _clearError();
  }

  /// Refresh current user data
  Future<void> refreshUser() async {
    if (_currentUser != null) {
      await _loadUserProfile(_currentUser!.uid);
    }
  }
}
