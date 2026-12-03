import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/storage/settings_model.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart'; // Импорт экрана About

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>().items;
    final cities = users.map((u) => u.address.city).toSet().toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: settings.dark,
            onChanged: (val) => settings.setDark(val),
          ),
          DropdownButtonFormField<String>(
            value: settings.city,
            decoration: const InputDecoration(
              labelText: 'City Filter',
              contentPadding: EdgeInsets.all(16),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All cities')),
              ...cities.map((c) => DropdownMenuItem(value: c, child: Text(c))),
            ],
            onChanged: (val) => settings.setCity(val),
          ),

          // --- НОВАЯ КНОПКА ABOUT (Level 1) ---
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
          // -----------------------------------

          ListTile(
            title: const Text('Sign Out'),
            leading: const Icon(Icons.logout),
            onTap: () => context.read<AuthModel>().logout(),
          ),
        ],
      ),
    );
  }
}