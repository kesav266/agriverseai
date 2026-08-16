import 'package:flutter/material.dart';

import '../../error/failures.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.failure,
    this.onRetry,
  });

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = _iconForFailure(failure);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              _titleForFailure(failure),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              failure.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForFailure(Failure failure) {
    return switch (failure) {
      NetworkFailure() => Icons.wifi_off_rounded,
      AuthFailure() => Icons.lock_outline_rounded,
      ServerFailure() => Icons.cloud_off_rounded,
      CacheFailure() => Icons.storage_rounded,
      ValidationFailure() => Icons.warning_amber_rounded,
      _ => Icons.error_outline_rounded,
    };
  }

  String _titleForFailure(Failure failure) {
    return switch (failure) {
      NetworkFailure(isTimeout: true) => 'Connection Timed Out',
      NetworkFailure() => 'No Connection',
      AuthFailure() => 'Authentication Error',
      ServerFailure() => 'Server Error',
      CacheFailure() => 'Local Storage Error',
      ValidationFailure() => 'Validation Error',
      _ => 'Something Went Wrong',
    };
  }
}
