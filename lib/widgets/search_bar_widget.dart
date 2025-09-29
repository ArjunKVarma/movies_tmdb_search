import 'package:flutter/material.dart';

/// Custom search bar widget with dark theme styling
/// Provides a consistent search input across the app
class SearchBarWidget extends StatelessWidget {
  /// Controller for managing the text input
  final TextEditingController controller;

  /// Callback triggered when the text changes
  /// Used for implementing search debouncing
  final ValueChanged<String> onChanged;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Add padding around the search bar
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: controller,
        // White text color for dark theme
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          // Placeholder text to guide users
          hintText: 'Search movies, TV shows...',
          // Grey hint text that's visible but not too prominent
          hintStyle: const TextStyle(color: Colors.grey),
          // Search icon on the left side
          prefixIcon: const Icon(Icons.search, color: Colors.white),
          // Fill the background with dark grey
          filled: true,
          fillColor: Colors.grey[900],
          // Rounded border with no visible border line
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25.0),
            borderSide: BorderSide.none,
          ),
          // Internal padding for text and icon spacing
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20.0,
            vertical: 16.0,
          ),
        ),
        // Trigger callback when user types
        onChanged: onChanged,
      ),
    );
  }
}
