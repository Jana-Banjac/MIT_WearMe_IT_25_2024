import 'package:flutter/material.dart';
import 'package:wearme/screens/inner_screen/orders/orders_screen.dart';
import 'package:wearme/screens/inner_screen/view_recently.dart';
import 'package:wearme/screens/inner_screen/wishlist.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const routeName = '/ProfileScreen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    child: Icon(Icons.person_outline, size: 36),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Please login to have unlimited access',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const _SectionHeader(title: 'General'),
          CustomListTile(
            imagePath: 'assets/user/profile/orders.png',
            text: 'All Orders',
            function: () =>
                Navigator.pushNamed(context, OrdersScreen.routeName),
          ),
          CustomListTile(
            imagePath: 'assets/user/profile/wishlist.png',
            text: 'Wishlist',
            function: () =>
                Navigator.pushNamed(context, WishlistScreen.routeName),
          ),
          CustomListTile(
            imagePath: 'assets/user/profile/viewed.png',
            text: 'View recently',
            function: () =>
                Navigator.pushNamed(context, ViewedRecentlyScreen.routeName),
          ),
          CustomListTile(
            imagePath: 'assets/user/address.png',
            text: 'Address',
            function: () => _showLoginInfo(context),
          ),
          const SizedBox(height: 16),
          const _SectionHeader(title: 'Settings'),
          CustomListTile(
            imagePath: 'assets/user/profile/settings.png',
            text: 'Settings',
            function: () => _showLoginInfo(context),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _showLoginInfo(context),
            icon: const Icon(Icons.login),
            label: const Text('Login'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLoginInfo(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guest account'),
        content: const Text('Please login to access this feature.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class CustomListTile extends StatelessWidget {
  const CustomListTile({
    super.key,
    required this.imagePath,
    required this.text,
    required this.function,
  });

  final String imagePath;
  final String text;
  final VoidCallback function;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Image.asset(
        imagePath,
        width: 26,
        height: 26,
        errorBuilder: (_, __, ___) => const Icon(Icons.circle_outlined),
      ),
      title: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: function,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      );
}
