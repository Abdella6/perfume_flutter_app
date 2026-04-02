import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';
import '../../utils/app_strings.dart';
import '../../widgets/widgets.dart';
import 'add_edit_perfume_screen.dart';

class ManagePerfumesScreen extends StatelessWidget {
  const ManagePerfumesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);
    final perfumes = provider.perfumes;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(s.managePerfumes),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: kGold),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditPerfumeScreen()),
            ),
          ),
        ],
      ),
      body: perfumes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.spa_outlined, color: kTextHint, size: 48),
                  const SizedBox(height: 12),
                  Text(s.noItems,
                      style: const TextStyle(color: kTextSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddEditPerfumeScreen()),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(s.addPerfume),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(kPaddingM),
              itemCount: perfumes.length,
              itemBuilder: (ctx, i) {
                final p = perfumes[i];
                final brand = provider.getBrandById(p.brandId);
                final brandName = brand != null
                    ? (provider.isArabic ? brand.nameAr : brand.name)
                    : '';
                return AdminItemTile(
                  title: provider.isArabic ? p.nameAr : p.name,
                  subtitle: brandName.isNotEmpty
                      ? '$brandName · ${p.isAvailable ? s.available : s.unavailable}'
                      : p.isAvailable
                          ? s.available
                          : s.unavailable,
                  // imagePath: p.imagePath,
                  onEdit: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AddEditPerfumeScreen(perfume: p)),
                  ),
                  onDelete: () => _confirmDelete(context, s, provider, p.id),
                );
              },
            ),
      floatingActionButton: perfumes.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: kGold,
              foregroundColor: kBackground,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditPerfumeScreen()),
              ),
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }

  void _confirmDelete(
      BuildContext context, AppStrings s, AppProvider provider, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kSurface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius)),
        title: Text(s.deleteConfirm,
            style: const TextStyle(color: kText, fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text(s.cancel, style: const TextStyle(color: kTextSecondary)),
          ),
          TextButton(
            onPressed: () {
              provider.deletePerfume(id);
              Navigator.pop(context);
            },
            child: Text(s.delete, style: const TextStyle(color: kError)),
          ),
        ],
      ),
    );
  }
}
