import 'package:flutter/material.dart';

/// Error display widget with retry functionality
/// Shows when API calls fail or network errors occur
class ErrorDisplayWidget extends StatelessWidget {
  /// Error message to display to the user
  final String message;

  /// Optional retry callback when user taps the retry button
  /// If null, no retry button will be shown
  final VoidCallback? onRetry;

  const ErrorDisplayWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Large error icon to make it clear something went wrong
          const Icon(Icons.error_outline, color: Colors.red, size: 64),
          const SizedBox(height: 16),
          // Error message text
          Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          // Retry button (only shown if onRetry callback is provided)
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              // White button with black text for contrast
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
