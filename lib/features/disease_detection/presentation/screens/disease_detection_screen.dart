import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/feedback/snackbar_helper.dart';
import '../providers/disease_detection_provider.dart';
import '../providers/disease_detection_state.dart';

class DiseaseDetectionScreen extends ConsumerStatefulWidget {
  const DiseaseDetectionScreen({super.key});

  @override
  ConsumerState<DiseaseDetectionScreen> createState() =>
      _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState
    extends ConsumerState<DiseaseDetectionScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isPickingImage = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);

    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: AppConfig.imageQuality,
      );
      if (image == null) return;

      final imageBytes = await image.readAsBytes();
      if (imageBytes.lengthInBytes > AppConfig.maxImageSizeBytes) {
        if (mounted) {
          showErrorSnackbar(context, 'Choose an image smaller than 10 MB.');
        }
        return;
      }

      if (!mounted) return;
      ref
          .read(diseaseDetectionProvider.notifier)
          .selectImage(imageBytes: imageBytes, imageName: image.name);
    } on Exception {
      if (mounted) {
        showErrorSnackbar(
          context,
          'Unable to access the ${_sourceName(source)}. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _analyzeImage() async {
    final isDetected = await ref
        .read(diseaseDetectionProvider.notifier)
        .predict();
    if (mounted && isDetected) {
      context.push(RouteNames.diseaseResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DiseaseDetectionState>(diseaseDetectionProvider, (
      previous,
      next,
    ) {
      if (next.failure != null && next.failure != previous?.failure) {
        showErrorSnackbar(context, next.failure!.message);
      }
    });

    final state = ref.watch(diseaseDetectionProvider);
    final theme = Theme.of(context);
    final isBusy = _isPickingImage || state.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Disease Detection')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.health_and_safety_outlined,
                color: theme.colorScheme.primary,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'Disease Detection',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              if (state.hasImage)
                _SelectedImagePreview(
                  imageBytes: state.imageBytes!,
                  imageName: state.imageName!,
                  onClear: isBusy
                      ? null
                      : ref.read(diseaseDetectionProvider.notifier).clearImage,
                )
              else
                const _ImageCapturePlaceholder(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              if (state.hasImage) ...[
                const SizedBox(height: 20),
                PrimaryButton(
                  onPressed: _analyzeImage,
                  text: 'Analyze Image',
                  icon: Icons.biotech_outlined,
                  isLoading: state.isLoading,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _sourceName(ImageSource source) {
    return source == ImageSource.camera ? 'camera' : 'gallery';
  }
}

class _ImageCapturePlaceholder extends StatelessWidget {
  const _ImageCapturePlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 240,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Icon(
        Icons.add_a_photo_outlined,
        color: theme.colorScheme.onSurfaceVariant,
        size: 48,
      ),
    );
  }
}

class _SelectedImagePreview extends StatelessWidget {
  const _SelectedImagePreview({
    required this.imageBytes,
    required this.imageName,
    this.onClear,
  });

  final Uint8List imageBytes;
  final String imageName;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.memory(
                  imageBytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.image_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    imageName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  onPressed: onClear,
                  tooltip: 'Remove image',
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
