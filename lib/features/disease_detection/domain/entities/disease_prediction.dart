import 'package:equatable/equatable.dart';

class DiseasePrediction extends Equatable {
  const DiseasePrediction({
    required this.diseaseName,
    required this.confidence,
    required this.description,
    required this.recommendedTreatment,
  });

  final String diseaseName;
  final int confidence;
  final String description;
  final List<String> recommendedTreatment;

  @override
  List<Object?> get props => [
    diseaseName,
    confidence,
    description,
    recommendedTreatment,
  ];
}
