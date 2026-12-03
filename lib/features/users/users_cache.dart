import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'user.dart';

class UsersCache {
  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/users.json');
  }

  Future<void> save(List<User> users) async {
    final file = await _getFile();
    final jsonStr = jsonEncode([for (final u in users) u.toJson()]);
    await file.writeAsString(jsonStr);
  }

  Future<List<User>?> load() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return null;
      final jsonStr = await file.readAsString();
      final list = jsonDecode(jsonStr) as List;
      return list.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }
}