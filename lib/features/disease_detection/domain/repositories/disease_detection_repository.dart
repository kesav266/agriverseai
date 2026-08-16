import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/disease_detection_input.dart';
import '../entities/disease_prediction.dart';

abstract class DiseaseDetectionRepository {
  Future<Either<Failure, DiseasePrediction>> predictDisease(
    DiseaseDetectionInput input,
  );
}
