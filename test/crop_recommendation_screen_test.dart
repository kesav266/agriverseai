import 'package:agriverse_app/core/config/env_config.dart';
import 'package:agriverse_app/features/crop_recommendation/presentation/screens/crop_recommendation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('validates inputs and displays a mock crop recommendation', (
    tester,
  ) async {
    await EnvConfig.init('.env.dev');

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: CropRecommendationScreen())),
    );

    await tester.ensureVisible(find.text('Get Recommendation'));
    await tester.tap(find.text('Get Recommendation'));
    await tester.pump();

    expect(find.text('Nitrogen is required'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '90');
    await tester.enterText(fields.at(1), '45');
    await tester.enterText(fields.at(2), '40');
    await tester.enterText(fields.at(3), '6.5');
    await tester.enterText(fields.at(4), '220');

    await tester.ensureVisible(find.text('Get Recommendation'));
    await tester.tap(find.text('Get Recommendation'));
    await tester.pumpAndSettle();

    expect(find.text('Recommended crop'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);
  });
}
