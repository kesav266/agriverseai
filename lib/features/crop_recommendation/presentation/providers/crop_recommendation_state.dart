import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/crop_recommendation.dart';

class CropRecommendationState extends Equatable {
  const CropRecommendationState({
    this.isLoading = false,
    this.recommendation,
    this.failure,
  });

  final bool isLoading;
  final CropRecommendation? recommendation;
  final Failure? failure;

  CropRecommendationState copyWith({
    bool? isLoading,
    CropRecommendation? recommendation,
    Failure? failure,
    bool clearRecommendation = false,
    bool clearFailure = false,
  }) {
    return CropRecommendationState(
      isLoading: isLoading ?? this.isLoading,
      recommendation: clearRecommendation
          ? null
          : (recommendation ?? this.recommendation),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [isLoading, recommendation, failure];
}
