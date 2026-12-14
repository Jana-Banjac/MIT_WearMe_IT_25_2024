import 'package:flutter/material.dart';
import 'package:wearme/screens/root_screen.dart';

import 'title_text.dart';
import 'subtitle_text.dart';

class EmptyBagWidget extends StatelessWidget {
  const EmptyBagWidget({
    super.key,
    this.imagePath,
    this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
  }) : assert(imagePath != null || icon != null);

  final String? imagePath;
  final IconData? icon;
  final String title;
  final String subtitle;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(
                icon,
                size: 96,
                color: Colors.grey.shade400,
              )
            else
              Image.asset(
                imagePath!,
                height: 96,
                width: 96,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.shopping_bag_outlined,
                  size: 96,
                  color: Colors.grey.shade400,
                ),
              ),
            const SizedBox(height: 16),
            TitlesTextWidget(label: title),
            const SizedBox(height: 8),
            SubtitleTextWidget(
              label: subtitle,
              color: Colors.grey,
              fontSize: 16,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                RootScreen.routeName,
                (route) => false,
              ),
              child: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}
