import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadSavedImage(); // Загружаем фото при старте
  }

  Future<void> _loadSavedImage() async {
    final prefs = SharedPreferencesAsync();
    final path = await prefs.getString('avatarPath');
    if (path != null && File(path).existsSync()) {
      setState(() => _imageFile = File(path));
    }
  }

  // Сохраняем фото в Documents (Level 5)
  Future<void> _saveImagePermanently(XFile pickedFile) async {
    final dir = await getApplicationDocumentsDirectory();
    final newFile = await File(pickedFile.path).copy('${dir.path}/avatar.jpg');
    final prefs = SharedPreferencesAsync();
    await prefs.setString('avatarPath', newFile.path);
    setState(() => _imageFile = newFile);
  }

  // Выбор из галереи
  Future<void> _pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked != null) await _saveImagePermanently(picked);
  }

  // Съемка на камеру с обработкой разрешений
  Future<void> _takePhoto() async {
    // 1. Запрашиваем разрешение В МОМЕНТ ТАПА
    final status = await Permission.camera.request();

    if (status.isGranted) {
      final picked = await _picker.pickImage(source: ImageSource.camera);
      if (picked != null) await _saveImagePermanently(picked);
    } else if (status.isDenied) {
      // Отказано, но можно спросить еще раз
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Разрешение на камеру отклонено')),
        );
      }
    } else if (status.isPermanentlyDenied) {
      // Отказано навсегда (нужен диалог с Open Settings)
      _showSettingsDialog();
    }
  }

  // Свой диалог для PermanentlyDenied
  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Требуется разрешение'),
        content: const Text('Пожалуйста, разрешите доступ к камере в настройках.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings(); // Открываем настройки ОС
            },
            child: const Text('Настройки'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
              child: _imageFile == null ? const Icon(Icons.person, size: 60) : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo),
              label: const Text('Choose photo'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take photo'),
            ),
          ],
        ),
      ),
    );
  }
}