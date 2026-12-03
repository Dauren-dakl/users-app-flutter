import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com', this.secureStore});

  final http.Client _client;
  final String host;
  final SecureStore? secureStore;

  // Геттер для заголовков (Level 3)
  Future<Map<String, String>> get headers async {
    final h = {'Accept': 'application/json'};
    if (secureStore != null) {
      final token = await secureStore!.readToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  // Делаем методы публичными (без _), чтобы репозиторий мог их вызвать
  Future<http.Response> send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void check(http.Response r) {
    if (r.statusCode == 401) throw const UnauthorizedException();
    if (r.statusCode == 404) throw const NotFoundException();
    if (r.statusCode >= 500) throw ServerException(r.statusCode);
  }

  dynamic decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  // Чтобы репозиторий мог сделать GET/POST, отдадим ему клиент
  http.Client get client => _client;
}