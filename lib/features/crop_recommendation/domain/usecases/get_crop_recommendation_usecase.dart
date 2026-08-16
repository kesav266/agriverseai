import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/crop_recommendation.dart';
import '../entities/crop_recommendation_input.dart';
import '../repositories/crop_recommendation_repository.dart';

class GetCropRecommendationUseCase {
  GetCropRecommendationUseCase(this._repository);

  final CropRecommendationRepository _repository;

  Future<Either<Failure, CropRecommendation>> call(
    CropRecommendationInput input,
  ) {
    return _repository.recommend(input);
  }
}
