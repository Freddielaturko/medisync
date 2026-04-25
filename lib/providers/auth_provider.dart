import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider extends ChangeNotifier {

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool    _isLoading = false;
  String? _errorMessage;

  bool    get isLoggedIn    => _auth.currentUser != null;
  String? get userId        => _auth.currentUser?.uid;
  String? get userEmail     => _auth.currentUser?.email;
  bool    get isLoading     => _isLoading;
  String? get errorMessage  => _errorMessage;

  // Kayıt ol
  Future<bool> register(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _turkishError(e.code);
      _setLoading(false);
      return false;
    }
  }

  // Giriş yap
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _turkishError(e.code);
      _setLoading(false);
      return false;
    }
  }

  // Çıkış yap
  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  // Hata mesajlarını Türkçe göster
  String _turkishError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Bu e-posta ile kayıtlı kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'Şifre hatalı.';
      case 'email-already-in-use':
        return 'Bu e-posta zaten kullanımda.';
      case 'weak-password':
        return 'Şifre en az 6 karakter olmalı.';
      case 'invalid-email':
        return 'Geçersiz e-posta adresi.';
      default:
        return 'Bir hata oluştu: $code';
    }
  }
}