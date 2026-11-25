import 'package:flutter/material.dart';

// Task 8
class FlagImage extends StatelessWidget {
  final String url;
  final double width;

  const FlagImage({super.key, required this.url, this.width = 40});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: width,
      // While the picture is downloading
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        return SizedBox(
          width: width,
          height: width,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      // If the picture fails to download
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.flag_outlined);
      },
    );
  }
}
