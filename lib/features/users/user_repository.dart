import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

// 1. Интерфейс (контракт)
abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

// Вспомогательный класс
class UsersResult {
  final List<User> items;
  final bool fromCache;
  UsersResult(this.items, {this.fromCache = false});
}

// 2. Реализация (тот код, что у тебя был)
class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);
  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final uri = Uri.https(_api.host, '/users');
      final h = await _api.headers;
      final r = await _api.send(() => _api.client.get(uri, headers: h));
      _api.check(r);
      final data = _api.decode(r) as List<dynamic>;

      // Level 5
      try {
        final fresh = data.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
        await _cache.save(fresh);
        return UsersResult(fresh, fromCache: false);
      } catch (e) {
        // Ловим TypeError и превращаем в нормальную ошибку
        throw BadResponseException('users: $e');
      }

    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return UsersResult(saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final uri = Uri.https(_api.host, '/users/$id');
    final h = await _api.headers;
    final r = await _api.send(() => _api.client.get(uri, headers: h));
    _api.check(r);
    final data = _api.decode(r) as Map<String, dynamic>;
    return User.fromJson(data);
  }

  @override
  Future<User> create(User draft) async {
    final uri = Uri.https(_api.host, '/users');
    final h = await _api.headers;
    final r = await _api.send(() => _api.client.post(
      uri,
      headers: {...h, 'Content-Type': 'application/json'},
      body: '{}',
    ));
    _api.check(r);
    final data = _api.decode(r) as Map<String, dynamic>;
    return User.fromJson(data);
  }
}