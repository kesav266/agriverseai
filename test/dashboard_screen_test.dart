import 'package:agriverse_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard shows farmer insight cards', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Farmer Dashboard'), findsOneWidget);
    expect(find.text('Weather'), findsWidgets);
    expect(find.byType(Card), findsAtLeastNWidgets(2));
  });
}
