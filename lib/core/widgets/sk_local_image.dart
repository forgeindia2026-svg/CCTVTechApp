import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../theme/sk_colors.dart';

/// Platform-safe image widget for locally picked / captured photos.
///
/// - Flutter Web: picked file paths are `blob:` URLs -> rendered via [Image.network].
/// - Mobile/Desktop: real file system paths -> rendered via [Image.file].
/// - Remote URLs (http/https) -> [Image.network].
/// - Bundled assets (assets/...) -> [Image.asset].
class SkLocalImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SkLocalImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return _errorBox();

    if (path.startsWith('assets/')) {
      return Image.asset(path, width: width, height: height, fit: fit,
          errorBuilder: (_, __, ___) => _errorBox());
    }

    final isRemoteOrBlob = path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:') ||
        path.startsWith('data:');

    if (kIsWeb || isRemoteOrBlob) {
      return Image.network(path, width: width, height: height, fit: fit,
          errorBuilder: (_, __, ___) => _errorBox());
    }

    return Image.file(File(path), width: width, height: height, fit: fit,
        errorBuilder: (_, __, ___) => _errorBox());
  }

  Widget _errorBox() {
    return Container(
      width: width,
      height: height,
      color: SkColors.surfaceVariant,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image_outlined, color: SkColors.onSurfaceVariant, size: 32),
    );
  }
}
