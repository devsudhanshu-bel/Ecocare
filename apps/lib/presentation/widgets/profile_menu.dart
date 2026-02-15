import 'package:flutter/material.dart';
import '../screens/login_screen.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const CircleAvatar(
        radius: 16,
        backgroundColor: Colors.grey,
        child: Icon(Icons.person, color: Colors.white, size: 18),
      ),
      onSelected: (value) {
        if (value == 'login') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        } else if (value == 'settings') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Settings coming soon')),
          );
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'login',
          child: Text('Login'),
        ),
        PopupMenuItem(
          value: 'settings',
          child: Text('Settings'),
        ),
      ],
    );
  }
}
