import 'package:flutter/material.dart';

/// Simple loading indicator widget with white color for dark theme
/// Used when fetching data from the API
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        // White color to match the dark theme
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }
}
