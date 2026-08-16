import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/route_names.dart';
import '../models/dashboard_card_item.dart';

final dashboardCardsProvider = Provider<List<DashboardCardItem>>((ref) {
  return [
    const DashboardCardItem(
      title: 'Weather',
      subtitle: 'Today • 28°C',
      description:
          'Light winds and moderate humidity favor spraying in the morning.',
      icon: Icons.wb_sunny_outlined,
      accentColor: Color(0xFFFFC107),
    ),
    const DashboardCardItem(
      title: 'Crop Recommendation',
      subtitle: 'Rice • 2 days left',
      description: 'Apply nitrogen-rich feed and monitor for water stress.',
      icon: Icons.agriculture_outlined,
      accentColor: Color(0xFF4CAF50),
      routeName: RouteNames.cropRecommend,
    ),
    const DashboardCardItem(
      title: 'Disease Detection',
      subtitle: '2 alerts',
      description: 'Leaf spot risk is increasing on the north field.',
      icon: Icons.healing_outlined,
      accentColor: Color(0xFFEF5350),
      routeName: RouteNames.diseaseDetect,
    ),
    const DashboardCardItem(
      title: 'Market Price',
      subtitle: 'Wheat • ₹2,180/q',
      description: 'Prices are stable compared with last week.',
      icon: Icons.attach_money_outlined,
      accentColor: Color(0xFF2196F3),
    ),
    const DashboardCardItem(
      title: 'Government Schemes',
      subtitle: '3 new updates',
      description: 'Subsidy eligibility checks are ready for review.',
      icon: Icons.account_balance_outlined,
      accentColor: Color(0xFF7E57C2),
    ),
    const DashboardCardItem(
      title: 'Community Knowledge',
      subtitle: '12 discussions',
      description: 'Neighbors are sharing pest-control tips for this season.',
      icon: Icons.group_outlined,
      accentColor: Color(0xFF26A69A),
    ),
  ];
});
