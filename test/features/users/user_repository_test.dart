import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

void main() {
  group('UserRepository', () {
    // 1. Проверка 404
    test('getById throws NotFoundException on 404', () async {
      final mockClient = MockClient((req) async {
        return http.Response('{"error":"gone"}', 404);
      });
      final api = ApiClient(mockClient);
      final repo = HttpUserRepository(api, UsersCache());

      expect(() => repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    // 2. Проверка 500
    test('getById throws ServerException on 500', () async {
      final mockClient = MockClient((req) async {
        return http.Response('{"error":"server"}', 500);
      });
      final api = ApiClient(mockClient);
      final repo = HttpUserRepository(api, UsersCache());

      expect(() => repo.getById(99), throwsA(isA<ServerException>()));
    });

    // 3. Проверка отсутствия сети (SocketException)
    test('getById throws NoConnectionException on SocketException', () async {
      final mockClient = MockClient((req) async {
        throw const SocketException('down');
      });
      final api = ApiClient(mockClient);
      final repo = HttpUserRepository(api, UsersCache());

      expect(() => repo.getById(99), throwsA(isA<NoConnectionException>()));
    });
  });
}