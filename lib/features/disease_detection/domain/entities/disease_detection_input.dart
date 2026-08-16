import 'dart:typed_data';

class DiseaseDetectionInput {
  const DiseaseDetectionInput({
    required this.imageBytes,
    required this.imageName,
  });

  final Uint8List imageBytes;
  final String imageName;

  bool get hasImage => imageBytes.isNotEmpty;
}
