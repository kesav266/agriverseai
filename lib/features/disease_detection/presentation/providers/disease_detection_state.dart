import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/disease_prediction.dart';

class DiseaseDetectionState extends Equatable {
  const DiseaseDetectionState({
    this.imageBytes,
    this.imageName,
    this.isLoading = false,
    this.prediction,
    this.failure,
  });

  final Uint8List? imageBytes;
  final String? imageName;
  final bool isLoading;
  final DiseasePrediction? prediction;
  final Failure? failure;

  bool get hasImage => imageBytes != null && imageBytes!.isNotEmpty;

  DiseaseDetectionState copyWith({
    Uint8List? imageBytes,
    String? imageName,
    bool? isLoading,
    DiseasePrediction? prediction,
    Failure? failure,
    bool clearImage = false,
    bool clearPrediction = false,
    bool clearFailure = false,
  }) {
    return DiseaseDetectionState(
      imageBytes: clearImage ? null : (imageBytes ?? this.imageBytes),
      imageName: clearImage ? null : (imageName ?? this.imageName),
      isLoading: isLoading ?? this.isLoading,
      prediction: clearPrediction ? null : (prediction ?? this.prediction),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    imageBytes,
    imageName,
    isLoading,
    prediction,
    failure,
  ];
}
