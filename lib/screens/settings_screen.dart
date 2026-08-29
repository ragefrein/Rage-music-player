import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.equalizer, color: Colors.white, size: 28),
            ),
            title: const Text('Equalizer (EQ)', style: TextStyle(color: Colors.white, fontSize: 18)),
            subtitle: Text('Atur frekuensi audio', style: TextStyle(color: Colors.grey[500])),
            trailing: const Icon(Icons.chevron_right, color: Colors.white),
            onTap: () {},
          ),
          const Divider(color: Colors.white24, height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.folder_outlined, color: Colors.white, size: 28),
            ),
            title: const Text('Download Folder', style: TextStyle(color: Colors.white, fontSize: 18)),
            subtitle: Text('/storage/emulated/0/Music/RageMusic', style: TextStyle(color: Colors.grey[500])),
            trailing: const Icon(Icons.edit, color: Colors.white54, size: 20),
            onTap: () {},
          ),
          const Divider(color: Colors.white24, height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.info_outline, color: Colors.white, size: 28),
            ),
            title: const Text('Tentang', style: TextStyle(color: Colors.white, fontSize: 18)),
            subtitle: Text('Rage Music Player v1.0.0', style: TextStyle(color: Colors.grey[500])),
          ),
        ],
      ),
    );
  }
}
