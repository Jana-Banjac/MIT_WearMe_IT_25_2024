import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/user_provider.dart';

class DashboardButtonWidget extends StatelessWidget {
  const DashboardButtonWidget({
    super.key,
    required this.text,
    this.icon,
    this.imagePath,
    required this.onPressed,
  }) : assert(icon != null || imagePath != null);

  final String text;
  final IconData? icon;
  final String? imagePath;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Icon(icon, size: 42, color: Theme.of(context).colorScheme.primary)
                else
                  Image.asset(
                    imagePath!,
                    height: 42,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.dashboard_outlined,
                      size: 42,
                    ),
                  ),
                const SizedBox(height: 12),
                Text(text, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
}

class AdminAccessGuard extends StatefulWidget {
  const AdminAccessGuard({super.key, required this.child});

  final Widget child;

  @override
  State<AdminAccessGuard> createState() => _AdminAccessGuardState();
}

class _AdminAccessGuardState extends State<AdminAccessGuard> {
  bool _popScheduled = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    if (userProvider.isLoading && userProvider.getUserModel == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (userProvider.isAdmin) return widget.child;
    if (!_popScheduled) {
      _popScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !context.read<UserProvider>().isAdmin &&
            Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
    }
    return const Scaffold(
      body: Center(
        child: Text(
          'Access denied',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
