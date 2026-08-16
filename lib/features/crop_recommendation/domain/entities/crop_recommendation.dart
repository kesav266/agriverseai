import 'package:equatable/equatable.dart';

class CropRecommendation extends Equatable {
  const CropRecommendation({
    required this.cropName,
    required this.confidence,
    required this.season,
    required this.description,
    required this.reasons,
    required this.cultivationTips,
  });

  final String cropName;
  final int confidence;
  final String season;
  final String description;
  final List<String> reasons;
  final List<String> cultivationTips;

  @override
  List<Object?> get props => [
    cropName,
    confidence,
    season,
    description,
    reasons,
    cultivationTips,
  ];
}
