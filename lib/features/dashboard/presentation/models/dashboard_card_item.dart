import 'package:flutter/material.dart';

class DashboardCardItem {
  const DashboardCardItem({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.routeName,
  });

  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String? routeName;
}
