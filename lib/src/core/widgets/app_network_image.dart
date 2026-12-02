import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Displays a remote image and gracefully handles empty or invalid image URLs.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({super.key, required this.url, this.width, this.height, this.fit = BoxFit.cover});

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  bool get _isValidUrl {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  Widget _fallback() => SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(color: Colors.grey.shade100),
          child: const Center(
            child: Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 28),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (!_isValidUrl) return _fallback();
    return CachedNetworkImage(
      imageUrl: url.trim(),
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, _) => SizedBox(
        width: width,
        height: height,
        child: const Center(
          child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      errorWidget: (context, _, __) => _fallback(),
    );
  }
}
