import 'package:flutter/material.dart';

class ProductImageWidget extends StatelessWidget {
  const ProductImageWidget({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const Icon(Icons.image_not_supported_outlined);

    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        height: height,
        width: width,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.image_not_supported_outlined),
      );
    }

    return Image.network(
      url,
      fit: fit,
      height: height,
      width: width,
      gaplessPlayback: true,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        final expectedBytes = loadingProgress.expectedTotalBytes;
        return Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: expectedBytes == null || expectedBytes == 0
                  ? null
                  : loadingProgress.cumulativeBytesLoaded / expectedBytes,
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.image_not_supported_outlined),
    );
  }
}
