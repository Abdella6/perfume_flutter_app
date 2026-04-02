import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../home_screen.dart';
import '../../utils/constants.dart';
import '../../utils/app_strings.dart';
import '../../widgets/widgets.dart';
import 'manage_perfumes_screen.dart';
import 'manage_brands_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(s.adminPanel),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: () {
              provider.setAdmin(false);
              Navigator.of(context)
                  .pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
                );
            },
            icon: const Icon(Icons.logout_rounded, color: kError, size: 18),
            label: Text(s.logout,
                style: const TextStyle(color: kError, fontSize: 13)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(kPaddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Stats ──────────────────────────────────────
            Row(
              children: [
                StatCard(
                  label: s.totalPerfumes,
                  value: provider.perfumes.length.toString(),
                  icon: Icons.spa_outlined,
                ),
                const SizedBox(width: 12),
                StatCard(
                  label: s.totalBrands,
                  value: provider.brands.length.toString(),
                  icon: Icons.label_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: 32),

            SectionLabel(label: s.managePerfumes.toUpperCase()),
            const SizedBox(height: 16),

            // ── Manage Perfumes ────────────────────────────
            _DashCard(
              icon: Icons.spa_outlined,
              title: s.managePerfumes,
              subtitle: provider.isArabic
                  ? '${provider.perfumes.length} عطر في المجموعة'
                  : '${provider.perfumes.length} perfumes in collection',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ManagePerfumesScreen()),
              ),
            ),
            const SizedBox(height: 12),

            // ── Manage Brands ──────────────────────────────
            _DashCard(
              icon: Icons.label_outline_rounded,
              title: s.manageBrands,
              subtitle: provider.isArabic
                  ? '${provider.brands.length} ماركة'
                  : '${provider.brands.length} brands',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ManageBrandsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(kRadiusL),
          border: Border.all(color: kDivider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kGold.withOpacity(0.12),
                borderRadius: BorderRadius.circular(kRadius),
              ),
              child: Icon(icon, color: kGold, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: kText,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: const TextStyle(
                          color: kTextSecondary, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: kTextSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}
