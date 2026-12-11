import 'package:flutter/material.dart';

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message case final text?) ...[
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
