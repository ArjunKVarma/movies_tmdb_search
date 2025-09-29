import 'package:flutter/material.dart';

/// Widget displayed when there are no search results or initial state
/// Provides helpful text to guide the user
class EmptyStateWidget extends StatelessWidget {
  /// Message to display to the user
  /// Usually instructions on what to do next
  final String message;

  const EmptyStateWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 18),
        textAlign: TextAlign.center,
      ),
    );
  }
}
