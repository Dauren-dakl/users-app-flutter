import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});
  final User user;

  // Шаг 4: Правильный запуск с проверкой bool и SnackBar
  Future<void> _launch(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final success = await launchUrl(uri);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app can open this')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.email),
            title: Text(user.email),
            onTap: () => _launch(context, 'mailto:${user.email}'),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(user.phone),
            onTap: () => _launch(context, 'tel:${user.phoneDigits}'),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(user.website ?? 'Нет сайта'),
            onTap: user.website != null
                ? () => _launch(context, 'https://${user.website}')
                : null,
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: Text('${user.address.city}, ${user.address.street}'),
          ),

          // Шаг 5: Копирование токена (только в Debug)
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy token to clipboard'),
              onTap: () async {
                const store = SecureStore();
                final token = await store.readToken();
                if (token != null && context.mounted) {
                  await Clipboard.setData(ClipboardData(text: token));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Token copied!')),
                    );
                  }
                }
              },
            ),
        ],
      ),
    );
  }
}