import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../domain/entities/disease_prediction.dart';
import '../providers/disease_detection_provider.dart';

class DiseasePredictionResultScreen extends ConsumerWidget {
  const DiseasePredictionResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prediction = ref.watch(diseaseDetectionProvider).prediction;

    if (prediction == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Prediction Result')),
        body: ErrorView(
          failure: const ValidationFailure(
            message: 'Analyze a leaf image to view a prediction.',
            fieldErrors: {},
          ),
          onRetry: () => context.pop(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Prediction Result')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: _PredictionDetails(
            prediction: prediction,
            onAnalyzeAnother: () {
              ref.read(diseaseDetectionProvider.notifier).clearImage();
              context.go(RouteNames.diseaseDetect);
            },
          ),
        ),
      ),
    );
  }
}

class _PredictionDetails extends StatelessWidget {
  const _PredictionDetails({
    required this.prediction,
    required this.onAnalyzeAnother,
  });

  final DiseasePrediction prediction;
  final VoidCallback onAnalyzeAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.health_and_safety_outlined,
              color: theme.colorScheme.primary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              prediction.diseaseName,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Confidence', style: theme.textTheme.titleSmall),
                Text(
                  '${prediction.confidence}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: prediction.confidence / 100,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 24),
            Text('Description', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(prediction.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            Text('Recommended treatment', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final treatment in prediction.recommendedTreatment)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: theme.colorScheme.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(treatment, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            PrimaryButton(
              onPressed: onAnalyzeAnother,
              text: 'Analyze Another Image',
              icon: Icons.refresh,
            ),
          ],
        ),
      ),
    );
  }
}
