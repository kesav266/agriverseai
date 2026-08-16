import 'package:equatable/equatable.dart';

class CropRecommendationInput extends Equatable {
  const CropRecommendationInput({
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.soilPh,
    required this.rainfall,
  });

  static const double minimumValue = 0;
  static const double maxNutrientValue = 300;
  static const double maxSoilPh = 14;
  static const double maxRainfall = 4000;

  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final double soilPh;
  final double rainfall;

  Map<String, String> get validationErrors {
    final errors = <String, String>{};

    if (!_isWithinRange(
      nitrogen,
      minimum: minimumValue,
      maximum: maxNutrientValue,
    )) {
      errors['nitrogen'] = 'Enter a nitrogen value from 0 to 300';
    }
    if (!_isWithinRange(
      phosphorus,
      minimum: minimumValue,
      maximum: maxNutrientValue,
    )) {
      errors['phosphorus'] = 'Enter a phosphorus value from 0 to 300';
    }
    if (!_isWithinRange(
      potassium,
      minimum: minimumValue,
      maximum: maxNutrientValue,
    )) {
      errors['potassium'] = 'Enter a potassium value from 0 to 300';
    }
    if (!_isWithinRange(soilPh, minimum: minimumValue, maximum: maxSoilPh)) {
      errors['soilPh'] = 'Enter a soil pH from 0 to 14';
    }
    if (!_isWithinRange(
      rainfall,
      minimum: minimumValue,
      maximum: maxRainfall,
    )) {
      errors['rainfall'] = 'Enter annual rainfall from 0 to 4,000 mm';
    }

    return errors;
  }

  bool get isValid => validationErrors.isEmpty;

  static bool _isWithinRange(
    double value, {
    required double minimum,
    required double maximum,
  }) {
    return value.isFinite && value >= minimum && value <= maximum;
  }

  @override
  List<Object?> get props => [
    nitrogen,
    phosphorus,
    potassium,
    soilPh,
    rainfall,
  ];
}
