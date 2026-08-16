import '../../domain/entities/disease_detection_input.dart';
import '../../domain/entities/disease_prediction.dart';

abstract class DiseasePredictionService {
  Future<DiseasePrediction> predict(DiseaseDetectionInput input);
}

class MockDiseasePredictionService implements DiseasePredictionService {
  const MockDiseasePredictionService();

  static const _prediction = DiseasePrediction(
    diseaseName: 'Tomato Early Blight',
    confidence: 94,
    description:
        'Early blight is a fungal disease that commonly causes dark, concentric spots on older tomato leaves.',
    recommendedTreatment: [
      'Remove and discard affected leaves away from the field.',
      'Apply a labeled copper or mancozeb fungicide as directed.',
      'Water the soil at the base of plants and improve airflow between rows.',
    ],
  );

  @override
  Future<DiseasePrediction> predict(DiseaseDetectionInput input) {
    return Future.value(_prediction);
  }
}
