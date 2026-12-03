import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/settings_model.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/error_view.dart';       // <-- Импорт нового виджета
import 'widgets/offline_banner.dart';  // <-- Импорт нового баннера

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();

    final filtered = settings.city == null
        ? m.items
        : m.items.where((u) => u.address.city == settings.city).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: m.loading
          ? const Center(child: CircularProgressIndicator())
          : switch (m.error) {
        null => Column(
          children: [
            if (m.fromCache)
              OfflineBanner(onRetry: m.load), // <-- Новый баннер
            Expanded(
              child: RefreshIndicator(
                onRefresh: m.load,
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, i) {
                    final u = filtered[i];
                    return ListTile(
                      title: Text(u.name),
                      subtitle: Text('${u.email} · ${u.address.city}'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDetailScreen(user: u),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        NoConnectionException() => ErrorView(
          icon: Icons.wifi_off,
          text: 'Нет соединения',
          showRetry: true,
          onRetry: m.load,
        ),
        ServerException(:final status) => ErrorView(
          icon: Icons.cloud_off,
          text: 'Ошибка сервера: $status',
          showRetry: true,
          onRetry: m.load,
        ),
        BadResponseException() => const ErrorView(
          icon: Icons.error_outline,
          text: 'Что-то пошло не так (ошибка данных)',
          showRetry: false,
        ),
        NotFoundException() || UnauthorizedException() => const ErrorView(
          icon: Icons.lock_outline,
          text: 'Доступ запрещен или не найдено',
          showRetry: false,
        ),
      },
    );
  }
}