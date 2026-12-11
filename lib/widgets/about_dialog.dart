import 'package:flutter/material.dart';

import '../app_config.dart';

Future<void> showAppAboutDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const AppAboutDialog(),
  );
}

class AppAboutDialog extends StatelessWidget {
  const AppAboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      icon: ClipOval(
        child: Image.asset(
          'assets/images/profile.jpg',
          width: 88,
          height: 88,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return CircleAvatar(
              radius: 44,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 48,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            );
          },
        ),
      ),
      title: const Text(appName, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(studentName, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Student ID: $studentId'),
          const SizedBox(height: 4),
          Text(courseName, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(
            'Browse recipes by category, search by name, and keep your '
            'favorite meals on this device. Recipe data and images are '
            'provided by TheMealDB.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
