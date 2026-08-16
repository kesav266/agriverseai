import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/disease_detection_input.dart';
import '../../domain/entities/disease_prediction.dart';
import '../../domain/repositories/disease_detection_repository.dart';
import '../services/mock_disease_prediction_service.dart';

class MockDiseaseDetectionRepository implements DiseaseDetectionRepository {
  const MockDiseaseDetectionRepository({
    this.predictionService = const MockDiseasePredictionService(),
  });

  final DiseasePredictionService predictionService;

  @override
  Future<Either<Failure, DiseasePrediction>> predictDisease(
    DiseaseDetectionInput input,
  ) async {
    if (!input.hasImage) {
      return const Left(
        ValidationFailure(
          message: 'Select a leaf image before starting the analysis.',
          fieldErrors: {'image': 'A leaf image is required'},
        ),
      );
    }

    final prediction = await predictionService.predict(input);
    return Right(prediction);
  }
}
