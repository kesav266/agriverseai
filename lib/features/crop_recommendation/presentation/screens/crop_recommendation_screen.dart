import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/feedback/snackbar_helper.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../domain/entities/crop_recommendation.dart';
import '../../domain/entities/crop_recommendation_input.dart';
import '../providers/crop_recommendation_provider.dart';
import '../providers/crop_recommendation_state.dart';

class CropRecommendationScreen extends ConsumerStatefulWidget {
  const CropRecommendationScreen({super.key});

  @override
  ConsumerState<CropRecommendationScreen> createState() =>
      _CropRecommendationScreenState();
}

class _CropRecommendationScreenState
    extends ConsumerState<CropRecommendationScreen> {
  static const _numericKeyboardType = TextInputType.numberWithOptions(
    decimal: true,
  );

  final _formKey = GlobalKey<FormState>();
  final _nitrogenController = TextEditingController();
  final _phosphorusController = TextEditingController();
  final _potassiumController = TextEditingController();
  final _soilPhController = TextEditingController();
  final _rainfallController = TextEditingController();

  @override
  void dispose() {
    _nitrogenController.dispose();
    _phosphorusController.dispose();
    _potassiumController.dispose();
    _soilPhController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref
        .read(cropRecommendationProvider.notifier)
        .recommend(_currentInput());
  }

  void _startOver() {
    _formKey.currentState?.reset();
    _nitrogenController.clear();
    _phosphorusController.clear();
    _potassiumController.clear();
    _soilPhController.clear();
    _rainfallController.clear();
    ref.read(cropRecommendationProvider.notifier).clearRecommendation();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CropRecommendationState>(cropRecommendationProvider, (
      previous,
      next,
    ) {
      if (next.failure != null && next.failure != previous?.failure) {
        showErrorSnackbar(context, next.failure!.message);
      }
    });

    final state = ref.watch(cropRecommendationProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Crop Recommendation')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.agriculture_outlined,
                  color: theme.colorScheme.primary,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  'Find the best crop for your field',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your latest soil test and annual rainfall details.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Text('Soil nutrients', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _buildNumericField(
                  controller: _nitrogenController,
                  label: 'Nitrogen (N)',
                  fieldName: 'Nitrogen',
                  hint: 'e.g. 90',
                  prefixIcon: Icons.science_outlined,
                  textInputAction: TextInputAction.next,
                  maximum: CropRecommendationInput.maxNutrientValue,
                ),
                const SizedBox(height: 16),
                _buildNumericField(
                  controller: _phosphorusController,
                  label: 'Phosphorus (P)',
                  fieldName: 'Phosphorus',
                  hint: 'e.g. 45',
                  prefixIcon: Icons.science_outlined,
                  textInputAction: TextInputAction.next,
                  maximum: CropRecommendationInput.maxNutrientValue,
                ),
                const SizedBox(height: 16),
                _buildNumericField(
                  controller: _potassiumController,
                  label: 'Potassium (K)',
                  fieldName: 'Potassium',
                  hint: 'e.g. 40',
                  prefixIcon: Icons.science_outlined,
                  textInputAction: TextInputAction.next,
                  maximum: CropRecommendationInput.maxNutrientValue,
                ),
                const SizedBox(height: 24),
                Text('Field conditions', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                _buildNumericField(
                  controller: _soilPhController,
                  label: 'Soil pH',
                  fieldName: 'Soil pH',
                  hint: 'e.g. 6.5',
                  prefixIcon: Icons.water_drop_outlined,
                  textInputAction: TextInputAction.next,
                  maximum: CropRecommendationInput.maxSoilPh,
                ),
                const SizedBox(height: 16),
                _buildNumericField(
                  controller: _rainfallController,
                  label: 'Annual rainfall (mm)',
                  fieldName: 'Annual rainfall',
                  hint: 'e.g. 220',
                  prefixIcon: Icons.water_outlined,
                  textInputAction: TextInputAction.done,
                  maximum: CropRecommendationInput.maxRainfall,
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  onPressed: _submit,
                  text: 'Get Recommendation',
                  icon: Icons.auto_awesome_outlined,
                  isLoading: state.isLoading,
                ),
                if (state.recommendation != null) ...[
                  const SizedBox(height: 28),
                  _RecommendationResultCard(
                    recommendation: state.recommendation!,
                    onStartOver: _startOver,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  CropRecommendationInput _currentInput() {
    return CropRecommendationInput(
      nitrogen: double.parse(_nitrogenController.text.trim()),
      phosphorus: double.parse(_phosphorusController.text.trim()),
      potassium: double.parse(_potassiumController.text.trim()),
      soilPh: double.parse(_soilPhController.text.trim()),
      rainfall: double.parse(_rainfallController.text.trim()),
    );
  }

  AppTextField _buildNumericField({
    required TextEditingController controller,
    required String label,
    required String fieldName,
    required String hint,
    required IconData prefixIcon,
    required TextInputAction textInputAction,
    required double maximum,
  }) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      prefixIcon: prefixIcon,
      keyboardType: _numericKeyboardType,
      textInputAction: textInputAction,
      validator: (value) => _validateRange(
        value,
        fieldName: fieldName,
        minimum: CropRecommendationInput.minimumValue,
        maximum: maximum,
      ),
    );
  }

  static String? _validateRange(
    String? value, {
    required String fieldName,
    required double minimum,
    required double maximum,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    final parsedValue = double.tryParse(value.trim());
    if (parsedValue == null || !parsedValue.isFinite) {
      return 'Enter a valid $fieldName value';
    }
    if (parsedValue < minimum || parsedValue > maximum) {
      return 'Enter $fieldName from ${_formatNumber(minimum)} to ${_formatNumber(maximum)}';
    }
    return null;
  }

  static String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }
}

class _RecommendationResultCard extends StatelessWidget {
  const _RecommendationResultCard({
    required this.recommendation,
    required this.onStartOver,
  });

  final CropRecommendation recommendation;
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.spa_outlined,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommended crop',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        recommendation.cropName,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                Chip(label: Text(recommendation.season)),
              ],
            ),
            const SizedBox(height: 16),
            Text(recommendation.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Match confidence', style: theme.textTheme.titleSmall),
                Text(
                  '${recommendation.confidence}%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: recommendation.confidence / 100,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 20),
            _AdviceList(
              title: 'Why it fits',
              icon: Icons.check_circle_outline,
              items: recommendation.reasons,
            ),
            const SizedBox(height: 16),
            _AdviceList(
              title: 'Cultivation tips',
              icon: Icons.lightbulb_outline,
              items: recommendation.cultivationTips,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onStartOver,
              icon: const Icon(Icons.refresh),
              label: const Text('Start over'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdviceList extends StatelessWidget {
  const _AdviceList({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, color: theme.colorScheme.primary, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
