import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  group('User.fromJson', () {
    test('parses a valid user', () {
      final json = {
        "id": 1,
        "name": "Leanne Graham",
        "username": "Bret",
        "email": "Sincere@april.biz",
        "address": {
          "street": "Kulas Light",
          "suite": "Apt. 556",
          "city": "Gwenborough",
          "zipcode": "92998-3874",
          "geo": {"lat": "-37.3159", "lng": "81.1496"}
        },
        "phone": "1-770-736-8031 x56442",
        "website": "hildegard.org",
        "company": {
          "name": "Romaguera-Crona",
          "catchPhrase": "Multi-layered client-server neural-net",
          "bs": "harness real-time e-markets"
        }
      };

      final user = User.fromJson(json);
      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159); // double
    });

    test('throws TypeError when id is a string', () {
      final json = {
        "id": "1", // <-- ОШИБКА ТИПА
        "name": "Leanne Graham",
      };


      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
    test('throws TypeError when lat is a number', () {
      final json = {
        "id": 1,
        "name": "Leanne Graham",
        "address": {
          "city": "Gwenborough",
          "geo": {"lat": -37.3159, "lng": "81.1496"} // <--- БАГ: lat число!
        },
      };

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}