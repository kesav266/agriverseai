import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/crop_recommendation.dart';
import '../entities/crop_recommendation_input.dart';

abstract class CropRecommendationRepository {
  Future<Either<Failure, CropRecommendation>> recommend(
    CropRecommendationInput input,
  );
}
