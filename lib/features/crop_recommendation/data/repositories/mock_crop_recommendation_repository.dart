import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/crop_recommendation.dart';
import '../../domain/entities/crop_recommendation_input.dart';
import '../../domain/repositories/crop_recommendation_repository.dart';

class MockCropRecommendationRepository implements CropRecommendationRepository {
  const MockCropRecommendationRepository();

  @override
  Future<Either<Failure, CropRecommendation>> recommend(
    CropRecommendationInput input,
  ) {
    final validationErrors = input.validationErrors;
    if (validationErrors.isNotEmpty) {
      return Future.value(
        Left(
          ValidationFailure(
            message: 'Please correct the soil details and try again.',
            fieldErrors: validationErrors,
          ),
        ),
      );
    }

    return Future.value(Right(_recommendFor(input)));
  }

  CropRecommendation _recommendFor(CropRecommendationInput input) {
    if (input.rainfall >= 180 && input.soilPh >= 5.5 && input.soilPh <= 7.5) {
      return const CropRecommendation(
        cropName: 'Rice',
        confidence: 92,
        season: 'Kharif',
        description:
            'Your rainfall and near-neutral soil conditions are a strong fit for paddy cultivation.',
        reasons: [
          'Annual rainfall supports the crop\'s water requirement.',
          'Soil pH is within rice\'s preferred range.',
          'Balanced nutrient values can support steady early growth.',
        ],
        cultivationTips: [
          'Prepare level fields to help retain water evenly.',
          'Split nitrogen applications between transplanting and tillering.',
          'Monitor standing water and drainage after heavy rainfall.',
        ],
      );
    }

    if (input.rainfall < 100 && input.soilPh >= 6 && input.soilPh <= 8) {
      return const CropRecommendation(
        cropName: 'Millet',
        confidence: 89,
        season: 'Kharif',
        description:
            'The lower rainfall profile favors a resilient millet crop with modest water needs.',
        reasons: [
          'Millet performs well in low-rainfall conditions.',
          'The soil pH is suitable for nutrient uptake.',
          'Available potassium supports drought tolerance.',
        ],
        cultivationTips: [
          'Sow after the first effective rainfall.',
          'Use mulch to conserve moisture between rows.',
          'Keep the field weed-free during the first month.',
        ],
      );
    }

    if (input.nitrogen >= 80 &&
        input.phosphorus >= 35 &&
        input.potassium >= 35) {
      return const CropRecommendation(
        cropName: 'Maize',
        confidence: 86,
        season: 'Kharif',
        description:
            'Your nutrient profile can support maize when paired with timely moisture management.',
        reasons: [
          'Nitrogen availability supports vigorous vegetative growth.',
          'Phosphorus and potassium levels support root and grain development.',
          'The crop can adapt to a broad range of rainfall conditions.',
        ],
        cultivationTips: [
          'Use a well-drained seedbed with consistent spacing.',
          'Apply nitrogen in split doses through the growing season.',
          'Irrigate at tasseling and grain-filling if rainfall is insufficient.',
        ],
      );
    }

    return const CropRecommendation(
      cropName: 'Wheat',
      confidence: 82,
      season: 'Rabi',
      description:
          'Wheat is a dependable match for this balanced soil profile with managed irrigation.',
      reasons: [
        'The soil pH range supports wheat root development.',
        'Moderate nutrient levels can be supplemented at sowing.',
        'Rainfall can be balanced with scheduled irrigation.',
      ],
      cultivationTips: [
        'Sow into a fine, firm seedbed after the monsoon season.',
        'Apply phosphorus at sowing and nitrogen in split doses.',
        'Irrigate at crown-root initiation and flowering stages.',
      ],
    );
  }
}
