import 'package:flutter/material.dart';
import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken}) : _token = initialToken;

  final SecureStore _store;
  String? _token;

  bool get signedIn => _token != null;

  Future<void> login(String email, String password) async {
    if (password.length < 8) throw Exception('Password too short');
    await Future.delayed(const Duration(seconds: 1)); // Fake delay
    _token = 'tok_${email.hashCode}';
    await _store.saveToken(_token!);
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    await _store.clear();
    notifyListeners();
  }
}