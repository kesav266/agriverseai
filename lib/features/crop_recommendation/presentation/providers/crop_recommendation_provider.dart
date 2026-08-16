import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/logging/app_logger.dart';
import '../../data/repositories/mock_crop_recommendation_repository.dart';
import '../../domain/entities/crop_recommendation_input.dart';
import '../../domain/repositories/crop_recommendation_repository.dart';
import '../../domain/usecases/get_crop_recommendation_usecase.dart';
import 'crop_recommendation_state.dart';

final cropRecommendationRepositoryProvider =
    Provider<CropRecommendationRepository>((ref) {
      return const MockCropRecommendationRepository();
    });

final getCropRecommendationUseCaseProvider =
    Provider<GetCropRecommendationUseCase>((ref) {
      return GetCropRecommendationUseCase(
        ref.watch(cropRecommendationRepositoryProvider),
      );
    });

final cropRecommendationProvider =
    StateNotifierProvider<CropRecommendationNotifier, CropRecommendationState>((
      ref,
    ) {
      return CropRecommendationNotifier(
        getCropRecommendationUseCase: ref.watch(
          getCropRecommendationUseCaseProvider,
        ),
        logger: ref.watch(loggerProvider),
      );
    });

class CropRecommendationNotifier
    extends StateNotifier<CropRecommendationState> {
  CropRecommendationNotifier({
    required this.getCropRecommendationUseCase,
    required this.logger,
  }) : super(const CropRecommendationState());

  final GetCropRecommendationUseCase getCropRecommendationUseCase;
  final AppLogger logger;

  Future<void> recommend(CropRecommendationInput input) async {
    state = state.copyWith(
      isLoading: true,
      clearFailure: true,
      clearRecommendation: true,
    );

    final result = await getCropRecommendationUseCase(input);
    result.fold(
      (failure) {
        logger.error('Crop recommendation failed', failure.message);
        state = state.copyWith(isLoading: false, failure: failure);
      },
      (recommendation) {
        logger.info('Crop recommendation generated', recommendation.cropName);
        state = state.copyWith(
          isLoading: false,
          recommendation: recommendation,
          clearFailure: true,
        );
      },
    );
  }

  void clearRecommendation() {
    state = const CropRecommendationState();
  }
}
