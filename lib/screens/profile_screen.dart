import 'package:flutter/material.dart';
import 'package:wearme/widgets/title_text.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const routeName = '/ProfileScreen';

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: TitlesTextWidget(label: 'Profile')),
    );
  }
}
