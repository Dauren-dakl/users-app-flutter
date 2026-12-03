import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  PackageInfo? _info;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) => setState(() => _info = info));
  }

  @override
  Widget build(BuildContext context) {
    if (_info == null) return const Center(child: CircularProgressIndicator());

    final mode = kReleaseMode ? 'release' : kProfileMode ? 'profile' : 'debug';

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Version'),
            subtitle: Text('${_info!.version} (${_info!.buildNumber})'),
          ),
          ListTile(
            title: const Text('Build mode'),
            subtitle: Text(mode),
          ),
          ListTile(
            title: const Text('Environment'),
            subtitle: Text(Env.name),
          ),
          ListTile(
            title: const Text('API host'),
            subtitle: Text(Env.host),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Licenses'),
            onTap: () => showLicensePage(context: context),
          ),
        ],
      ),
    );
  }
}