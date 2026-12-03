import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  @override
  Future<UsersResult> getAll() async {
    await Future.delayed(delay);
    if (fail) throw const NoConnectionException();

    return UsersResult([
      User(
        id: 1,
        name: 'Leanne Graham',
        username: 'Bret',
        email: 'Sincere@april.biz',
        phone: '1-770-736-8031 x56442',
        website: 'hildegard.org',
        address: Address(
          street: 'Kulas Light',
          suite: 'Apt. 556',
          city: 'Gwenborough',
          zipcode: '92998-3874',
          geo: Geo(lat: 123.0, lng: 81.1496),
        ),
        company: (name: 'Romaguera-Crona', catchPhrase: 'Multi-layered client-server neural-net'),
      ),
      User(
        id: 2,
        name: 'Ervin Howell',
        username: 'Antonette',
        email: 'Shanna@melissa.tv',
        phone: '010-692-6593 x09125',
        website: 'anastasia.net',
        address: Address(
          street: 'Victor Plains',
          suite: 'Suite 879',
          city: 'Wisokyburgh',
          zipcode: '90566-7771',
          geo: Geo(lat: -43.9509, lng: -34.4618),
        ),
        company: (name: 'Deckow-Crist', catchPhrase: 'Proactive didactic contingency'),
      ),
    ], fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await Future.delayed(delay);
    if (fail) throw const NoConnectionException();
    final users = await getAll();
    return users.items.firstWhere((u) => u.id == id);
  }

  @override
  Future<User> create(User draft) async {
    await Future.delayed(delay);
    if (fail) throw const NoConnectionException();
    return draft;
  }
}