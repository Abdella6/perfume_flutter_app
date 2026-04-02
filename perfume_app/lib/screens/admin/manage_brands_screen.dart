import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';
import '../../utils/app_strings.dart';
import '../../widgets/widgets.dart';
import 'add_edit_brand_screen.dart';

class ManageBrandsScreen extends StatelessWidget {
  const ManageBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);
    final brands = provider.brands;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(s.manageBrands),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: kGold),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditBrandScreen()),
            ),
          ),
        ],
      ),
      body: brands.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.label_outline_rounded,
                      color: kTextHint, size: 48),
                  const SizedBox(height: 12),
                  Text(s.noItems,
                      style: const TextStyle(color: kTextSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddEditBrandScreen()),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(s.addBrand),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(kPaddingM),
              itemCount: brands.length,
              itemBuilder: (ctx, i) {
                final b = brands[i];
                final perfumeCount = provider.getPerfumesByBrand(b.id).length;
                return AdminItemTile(
                  title: provider.isArabic ? b.nameAr : b.name,
                  subtitle: provider.isArabic
                      ? '$perfumeCount عطر'
                      : '$perfumeCount perfumes',
                  imagePath: b.imageBase64,
                  onEdit: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AddEditBrandScreen(brand: b)),
                  ),
                  onDelete: () => _confirmDelete(context, s, provider, b.id),
                );
              },
            ),
      floatingActionButton: brands.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: kGold,
              foregroundColor: kBackground,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditBrandScreen()),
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
        content: const Text(
          'All perfumes under this brand will become unbranded.',
          style: TextStyle(color: kTextSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text(s.cancel, style: const TextStyle(color: kTextSecondary)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteBrand(id);
              Navigator.pop(context);
            },
            child: Text(s.delete, style: const TextStyle(color: kError)),
          ),
        ],
      ),
    );
  }
}
