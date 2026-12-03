import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_model.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');

  // --- ЗАГЛУШКИ ДЛЯ ВЕБА ---
  // На реальном телефоне раскомментируй 2 строки ниже, а заглушку удали
  // const secureStore = SecureStore();
  // final token = await secureStore.readToken();

  const secureStore = SecureStore();
  final token = null; // Заглушка, чтобы компилировалось
  // -------------------------

  final api = ApiClient(http.Client(), secureStore: secureStore);
  final cache = UsersCache();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthModel(secureStore, initialToken: token),
        ),
        ChangeNotifierProvider(
          create: (_) => UsersModel(HttpUserRepository(api, cache))..load(),
          //create: (_) => UsersModel(UserRepository(api, cache))..load(),
        ),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();

    return MaterialApp(
      title: 'Users',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
      themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
      home: auth.signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}