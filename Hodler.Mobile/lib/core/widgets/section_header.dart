import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const SectionHeader({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppThemes.primary, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: context.theme.textTheme.titleMedium?.copyWith(fontSize: 17),
          ),
        ],
      ),
    );
  }
}