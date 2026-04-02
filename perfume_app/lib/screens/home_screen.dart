import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';
import '../utils/app_strings.dart';
import '../widgets/widgets.dart';
import 'perfume_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);
    final perfumes = provider.filteredPerfumes;
    final brands = provider.brands;

    return Scaffold(
      backgroundColor: kBackground,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────
          SliverAppBar(
            floating: true,
            pinned: true,
            expandedHeight: 160,
            backgroundColor: kBackground,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeader(context, s, provider),
              collapseMode: CollapseMode.none,
            ),
            actions: [
              // Language Toggle
              _LanguageToggle(),
              // Admin icon — long press on mobile, double-tap on web
              GestureDetector(
                onLongPress: kIsWeb
                    ? null
                    : () => Navigator.pushNamed(context, '/admin-login'),
                onDoubleTap: kIsWeb
                    ? () => Navigator.pushNamed(context, '/admin-login')
                    : null,
                child: Tooltip(
                  message: kIsWeb ? 'Double-tap for admin' : 'Hold for admin',
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.settings_outlined,
                        color: kTextHint, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ── Search Bar ────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => provider.setSearch(v),
                style: const TextStyle(color: kText),
                decoration: InputDecoration(
                  hintText: s.search,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearch('');
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),

          // ── Brand Filter Chips ────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 54,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                scrollDirection: Axis.horizontal,
                reverse: false,
                children: [
                  _BrandChip(
                    label: s.all,
                    isSelected: provider.selectedBrandFilter == 'all',
                    onTap: () => provider.setFilter('all'),
                  ),
                  ...brands.map((b) => _BrandChip(
                        label: provider.isArabic ? b.nameAr : b.name,
                        isSelected: provider.selectedBrandFilter == b.id,
                        onTap: () => provider.setFilter(b.id),
                      )),
                ],
              ),
            ),
          ),

          // ── Section Header ────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SectionLabel(
                      label: s.availableSamples, icon: Icons.spa_outlined),
                  Text(
                    '${perfumes.length}',
                    style: const TextStyle(color: kTextSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // ── Perfume Grid ──────────────────────────────────
          provider.isLoading
              ? const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child:
                        CircularProgressIndicator(color: kGold, strokeWidth: 2),
                  ),
                )
              : perfumes.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded,
                                color: kTextHint, size: 48),
                            const SizedBox(height: 12),
                            Text(s.noItems,
                                style: const TextStyle(color: kTextSecondary)),
                          ],
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final perfume = perfumes[i];
                            final brand =
                                provider.getBrandById(perfume.brandId);
                            return PerfumeCard(
                              perfume: perfume,
                              brand: brand,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PerfumeDetailScreen(perfume: perfume),
                                ),
                              ),
                            );
                          },
                          childCount: perfumes.length,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                      ),
                    ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, AppStrings s, AppProvider provider) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kSurface, kBackground],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.spa, color: kGold, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    s.appName.toUpperCase(),
                    style: const TextStyle(
                      color: kGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                s.tagline,
                style: const TextStyle(
                  color: kText,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const GoldDivider(width: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Language Toggle ────────────────────────────────────────────
class _LanguageToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    return GestureDetector(
      onTap: () => provider.toggleLanguage(),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(color: kGold, width: 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'EN',
              style: TextStyle(
                color: !provider.isArabic ? kGold : kTextSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            Container(width: 1, height: 12, color: kDivider),
            const SizedBox(width: 4),
            Text(
              'AR',
              style: TextStyle(
                color: provider.isArabic ? kGold : kTextSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Brand Chip ─────────────────────────────────────────────────
class _BrandChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BrandChip(
      {required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? kGold : kSurface2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? kGold : kDivider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? kBackground : kTextSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
