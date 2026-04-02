import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';

/// Displays a perfume/brand image from a base64 string.
/// The base64 string is stored directly in the Hive record (field: imageBase64).
/// Falls back to [placeholder] if empty or null.
class AppImage extends StatelessWidget {
  final String? imageBase64;   // base64-encoded image string
  final BoxFit fit;
  final Widget? placeholder;

  const AppImage({
    super.key,
    required this.imageBase64,
    this.fit = BoxFit.cover,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final ph = placeholder ??
        Container(
          color: kSurface2,
          child: const Center(
            child: Icon(Icons.spa_outlined, color: kGold, size: 36),
          ),
        );

    if (imageBase64 == null || imageBase64!.isEmpty) return ph;

    final bytes = DatabaseHelper.base64ToBytes(imageBase64);
    if (bytes == null) return ph;

    return Image.memory(bytes, fit: fit,
      errorBuilder: (_, __, ___) => ph);
  }
}
