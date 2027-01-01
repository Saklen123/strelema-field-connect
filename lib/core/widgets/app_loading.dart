import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

class AppLoading extends StatelessWidget {
  final String message;

  const AppLoading({super.key, this.message = 'Please wait...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 3),
          const SizedBox(height: 16),
          Text(message, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
