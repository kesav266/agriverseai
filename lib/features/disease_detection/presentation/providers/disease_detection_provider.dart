import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../data/repositories/mock_disease_detection_repository.dart';
import '../../data/services/mock_disease_prediction_service.dart';
import '../../domain/entities/disease_detection_input.dart';
import '../../domain/repositories/disease_detection_repository.dart';
import 'disease_detection_state.dart';

final diseasePredictionServiceProvider = Provider<DiseasePredictionService>((
  ref,
) {
  return const MockDiseasePredictionService();
});

final diseaseDetectionRepositoryProvider = Provider<DiseaseDetectionRepository>(
  (ref) {
    return MockDiseaseDetectionRepository(
      predictionService: ref.watch(diseasePredictionServiceProvider),
    );
  },
);

final diseaseDetectionProvider =
    StateNotifierProvider<DiseaseDetectionNotifier, DiseaseDetectionState>((
      ref,
    ) {
      return DiseaseDetectionNotifier(
        repository: ref.watch(diseaseDetectionRepositoryProvider),
        logger: ref.watch(loggerProvider),
      );
    });

class DiseaseDetectionNotifier extends StateNotifier<DiseaseDetectionState> {
  DiseaseDetectionNotifier({required this.repository, required this.logger})
    : super(const DiseaseDetectionState());

  final DiseaseDetectionRepository repository;
  final AppLogger logger;

  void selectImage({required Uint8List imageBytes, required String imageName}) {
    state = state.copyWith(
      imageBytes: imageBytes,
      imageName: imageName,
      clearPrediction: true,
      clearFailure: true,
    );
  }

  Future<bool> predict() async {
    if (!state.hasImage) {
      state = state.copyWith(
        failure: const ValidationFailure(
          message: 'Select a leaf image before starting the analysis.',
          fieldErrors: {'image': 'A leaf image is required'},
        ),
      );
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      clearPrediction: true,
      clearFailure: true,
    );

    final result = await repository.predictDisease(
      DiseaseDetectionInput(
        imageBytes: state.imageBytes!,
        imageName: state.imageName!,
      ),
    );

    return result.fold(
      (failure) {
        logger.error('Disease prediction failed', failure.message);
        state = state.copyWith(isLoading: false, failure: failure);
        return false;
      },
      (prediction) {
        logger.info('Disease prediction generated', prediction.diseaseName);
        state = state.copyWith(
          isLoading: false,
          prediction: prediction,
          clearFailure: true,
        );
        return true;
      },
    );
  }

  void clearImage() {
    state = const DiseaseDetectionState();
  }
}
