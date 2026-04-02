import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/perfume.dart';
import '../models/brand.dart';
import 'image_widget.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';
import '../utils/app_strings.dart';

// ── Perfume Card ───────────────────────────────────────────────
class PerfumeCard extends StatelessWidget {
  final Perfume perfume;
  final Brand? brand;
  final VoidCallback onTap;

  const PerfumeCard({
    super.key,
    required this.perfume,
    required this.brand,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = context.watch<AppProvider>().isArabic;
    final name = isAr ? perfume.nameAr : perfume.name;
    final brandName = brand != null ? (isAr ? brand!.nameAr : brand!.name) : '';
    final inspired = isAr ? perfume.inspiredByAr : perfume.inspiredBy;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(kRadiusL),
          border: Border.all(color: kDivider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(kRadiusL),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildImage(),
                    // Gradient overlay at bottom
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              kSurface.withOpacity(0.9),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Brand badge
                    if (brandName.isNotEmpty)
                      Positioned(
                        top: 10,
                        left: 10,
                        right: 10,
                        child: Align(
                          alignment: isAr
                              ? Alignment.topLeft
                              : Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: kBackground.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: kGold.withOpacity(0.5), width: 0.8),
                            ),
                            child: Text(
                              brandName,
                              style: const TextStyle(
                                color: kGoldLight,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: kText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (inspired.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      inspired,
                      style: const TextStyle(
                        color: kTextSecondary,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: kGold, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        AppStrings(isAr: isAr).requestSample,
                        style: const TextStyle(
                          color: kGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    return AppImage(
      imageBase64: perfume.imageBase64,
      fit: BoxFit.cover,
      placeholder: _placeholder(),
    );
  }

  Widget _placeholder() => Container(
        color: kSurface2,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.spa_outlined, color: kGold.withOpacity(0.4), size: 48),
          ],
        ),
      );
}

// ── Gold Divider ───────────────────────────────────────────────
class GoldDivider extends StatelessWidget {
  final double width;
  const GoldDivider({super.key, this.width = 60});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 1.5,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [kGoldDark, kGold, kGoldDark]),
        ),
      );
}

// ── Section Label ──────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String label;
  final IconData? icon;
  const SectionLabel({super.key, required this.label, this.icon});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: kGold, size: 16),
            const SizedBox(width: 8),
          ],
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: kGold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      );
}

// ── Admin Item Tile ────────────────────────────────────────────
class AdminItemTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? imagePath; // actually imageBase64 string
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminItemTile({
    super.key,
    required this.title,
    this.subtitle,
    this.imagePath,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kDivider),
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 52,
              height: 52,
              child: _buildThumb(),
            ),
          ),
          const SizedBox(width: 12),
          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: kText,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(subtitle!,
                      style: const TextStyle(
                          color: kTextSecondary, fontSize: 12)),
              ],
            ),
          ),
          // Actions
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: kGold, size: 20),
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: kError, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  Widget _buildThumb() {
    return AppImage(
      imageBase64: imagePath,
      fit: BoxFit.cover,
      placeholder: _ph(),
    );
  }

  Widget _ph() => Container(
      color: kSurface2,
      child:
          const Icon(Icons.image_outlined, color: kTextHint, size: 24));
}

// ── Stat Card ──────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const StatCard(
      {super.key,
      required this.label,
      required this.value,
      required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: kDivider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: kGold, size: 22),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                    color: kText,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  )),
              Text(label,
                  style: const TextStyle(
                    color: kTextSecondary,
                    fontSize: 12,
                  )),
            ],
          ),
        ),
      );
}
