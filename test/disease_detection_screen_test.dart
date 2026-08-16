import 'dart:typed_data';

import 'package:agriverse_app/core/config/env_config.dart';
import 'package:agriverse_app/features/disease_detection/presentation/providers/disease_detection_provider.dart';
import 'package:agriverse_app/features/disease_detection/presentation/screens/disease_detection_screen.dart';
import 'package:agriverse_app/features/disease_detection/presentation/screens/disease_prediction_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('disease detection home offers image sources', (tester) async {
    await EnvConfig.init('.env.dev');

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DiseaseDetectionScreen())),
    );

    expect(find.text('Disease Detection'), findsWidgets);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets('prediction result displays the mock disease details', (
    tester,
  ) async {
    await EnvConfig.init('.env.dev');
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(diseaseDetectionProvider.notifier)
        .selectImage(
          imageBytes: Uint8List.fromList([1]),
          imageName: 'leaf.jpg',
        );
    await container.read(diseaseDetectionProvider.notifier).predict();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DiseasePredictionResultScreen()),
      ),
    );

    expect(find.text('Tomato Early Blight'), findsOneWidget);
    expect(find.text('94%'), findsOneWidget);
    expect(find.text('Recommended treatment'), findsOneWidget);
  });
}
