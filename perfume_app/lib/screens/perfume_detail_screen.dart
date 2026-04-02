import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/perfume.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';
import '../utils/app_strings.dart';
import '../widgets/widgets.dart';
import '../widgets/image_widget.dart';

class PerfumeDetailScreen extends StatefulWidget {
  final Perfume perfume;
  const PerfumeDetailScreen({super.key, required this.perfume});
  @override
  State<PerfumeDetailScreen> createState() => _PerfumeDetailScreenState();
}

class _PerfumeDetailScreenState extends State<PerfumeDetailScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl= TextEditingController();
  final _concCtrl = TextEditingController();
  final _notesCtrl= TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _concCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(AppStrings s, AppProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final p = widget.perfume;
    final perfumeName = provider.isArabic ? p.nameAr : p.name;
    final brand = provider.getBrandById(p.brandId);
    final brandName = brand != null ? (provider.isArabic ? brand.nameAr : brand.name) : '-';
    final inspired  = provider.isArabic ? p.inspiredByAr : p.inspiredBy;
    final conc = _concCtrl.text.trim().replaceAll('%','');

    final msg = '''
🌹 *New Sample Request*
━━━━━━━━━━━━━━━━━━
👤 Name: ${_nameCtrl.text.trim()}
📱 Phone: ${_phoneCtrl.text.trim()}
━━━━━━━━━━━━━━━━━━
🎀 Perfume: $perfumeName
🏷️ Brand: $brandName
${inspired.isNotEmpty ? '💡 Inspired By: $inspired\n' : ''}🏷️ Category: ${p.category}
💧 Concentration: $conc%
📝 Notes: ${_notesCtrl.text.trim().isEmpty ? '-' : _notesCtrl.text.trim()}
━━━━━━━━━━━━━━━━━━
    '''.trim();

    final uri = Uri.parse('https://wa.me/$kAdminWhatsApp?text=${Uri.encodeComponent(msg)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (mounted) _showSuccess(s);
      } else {
        if (mounted) _showError('WhatsApp not available');
      }
    } catch (e) { if (mounted) _showError(e.toString()); }
    if (mounted) setState(() => _submitting = false);
  }

  void _showSuccess(AppStrings s) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusL)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: kGold.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle_outline, color: kGold, size: 48)),
        const SizedBox(height: 16),
        Text(s.requestSent, style: const TextStyle(color: kText, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(s.requestSentDesc, style: const TextStyle(color: kTextSecondary), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('OK')),
      ]),
    ),
  );

  void _showError(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: kError));

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);
    final p = widget.perfume;
    final brand = provider.getBrandById(p.brandId);
    final name      = provider.isArabic ? p.nameAr      : p.name;
    final desc      = provider.isArabic ? p.descriptionAr : p.description;
    final inspiredBy= provider.isArabic ? p.inspiredByAr  : p.inspiredBy;
    final brandName = brand != null ? (provider.isArabic ? brand.nameAr : brand.name) : '';

    return Scaffold(
      backgroundColor: kBackground,
      body: CustomScrollView(slivers: [
        // ── Hero image ─────────────────────────────────────
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: kBackground.withOpacity(0.7), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_ios_new_rounded, color: kText, size: 18)),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: _heroImage(p),
            collapseMode: CollapseMode.parallax,
          ),
          backgroundColor: kBackground,
        ),

        // ── Body ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(kPaddingL),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Category + brand row
              Row(children: [
                if (p.category.isNotEmpty)
                  _CategoryBadge(p.category),
                if (brandName.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      border: Border.all(color: kGold.withOpacity(0.6)),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(brandName, style: const TextStyle(color: kGoldLight, fontSize: 11, letterSpacing: 0.8))),
                ],
              ]),
              const SizedBox(height: 10),

              // Name
              Text(name, style: const TextStyle(color: kText, fontSize: 28, fontWeight: FontWeight.w700, height: 1.2)),
              const SizedBox(height: 8),
              const GoldDivider(width: 50),
              const SizedBox(height: 20),

              // Inspired by
              if (inspiredBy.isNotEmpty) ...[
                SectionLabel(label: s.inspiredBy, icon: Icons.lightbulb_outline_rounded),
                const SizedBox(height: 6),
                Text(inspiredBy, style: const TextStyle(color: kTextSecondary, fontSize: 14, height: 1.5)),
                const SizedBox(height: 20),
              ],

              // Description
              if (desc.isNotEmpty) ...[
                SectionLabel(label: s.description, icon: Icons.description_outlined),
                const SizedBox(height: 6),
                Text(desc, style: const TextStyle(color: kTextSecondary, fontSize: 14, height: 1.6)),
                const SizedBox(height: 20),
              ],

              // Notes pyramid
              if (p.topNotes.isNotEmpty || p.middleNotes.isNotEmpty || p.baseNotes.isNotEmpty) ...[
                SectionLabel(label: s.scentNotes, icon: Icons.blur_on_rounded),
                const SizedBox(height: 12),
                _NotesTier(label: s.topNotes,    notes: p.topNotes,    icon: Icons.arrow_upward_rounded,   color: const Color(0xFF6EC6F5)),
                const SizedBox(height: 8),
                _NotesTier(label: s.middleNotes, notes: p.middleNotes, icon: Icons.favorite_border_rounded, color: kGold),
                const SizedBox(height: 8),
                _NotesTier(label: s.baseNotes,   notes: p.baseNotes,   icon: Icons.arrow_downward_rounded,  color: const Color(0xFFC9A46E)),
                const SizedBox(height: 24),
              ],

              // ── Request form ────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(kRadiusL),
                  border: Border.all(color: kDivider)),
                child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionLabel(label: s.sampleRequest, icon: Icons.send_outlined),
                  const SizedBox(height: 16),

                  // Concentration
                  TextFormField(
                    controller: _concCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: kText),
                    decoration: InputDecoration(
                      labelText: s.concentration, hintText: s.concentrationHint,
                      prefixIcon: const Icon(Icons.percent_rounded), suffixText: '%'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return s.fieldRequired;
                      final n = double.tryParse(v.trim().replaceAll('%',''));
                      if (n == null || n <= 0 || n > 100) return s.invalidConcentration;
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(s.concentrationInfo, style: const TextStyle(color: kTextHint, fontSize: 11)),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nameCtrl, style: const TextStyle(color: kText),
                    decoration: InputDecoration(labelText: s.customerName, hintText: s.customerNameHint,
                      prefixIcon: const Icon(Icons.person_outline_rounded)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? s.fieldRequired : null,
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _phoneCtrl, keyboardType: TextInputType.phone,
                    style: const TextStyle(color: kText),
                    decoration: InputDecoration(labelText: s.phone, hintText: s.phoneHint,
                      prefixIcon: const Icon(Icons.phone_outlined)),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return s.fieldRequired;
                      if (v.trim().length < 7) return s.invalidPhone;
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _notesCtrl, maxLines: 3,
                    style: const TextStyle(color: kText),
                    decoration: InputDecoration(
                      labelText: s.specialNotes, hintText: s.specialNotesHint,
                      alignLabelWithHint: true, prefixIcon: const Icon(Icons.notes_rounded)),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: _submitting ? null : () => _submit(s, provider),
                    icon: _submitting
                        ? const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(color: kBackground, strokeWidth: 2))
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(s.sendViaWhatsApp),
                  ),
                ])),
              ),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _heroImage(Perfume p) => Stack(
    fit: StackFit.expand,
    children: [
      AppImage(imageBase64: p.imageBase64, fit: BoxFit.cover,
        placeholder: Container(color: kSurface,
          child: const Center(child: Icon(Icons.spa_outlined, color: kGold, size: 72)))),
      Container(decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.bottomCenter, end: Alignment.topCenter,
        stops: [0, 0.5], colors: [kBackground, Colors.transparent]))),
    ],
  );
}

// ── Category Badge ─────────────────────────────────────────────
class _CategoryBadge extends StatelessWidget {
  final String category;
  const _CategoryBadge(this.category);

  Color _color(String c) {
    switch (c.toLowerCase()) {
      case 'oud':      return const Color(0xFF8B6914);
      case 'oriental': return const Color(0xFF7B3F00);
      case 'floral':   return const Color(0xFF7B2D5E);
      case 'woody':    return const Color(0xFF4A5240);
      case 'gourmand': return const Color(0xFF7B4F00);
      case 'fresh':    return const Color(0xFF1A5276);
      case 'musk':     return const Color(0xFF5D4E6D);
      case 'leather':  return const Color(0xFF5D3A1A);
      case 'citrus':   return const Color(0xFF7B6F00);
      default:         return const Color(0xFF3D3D3D);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: _color(category).withOpacity(0.25),
      border: Border.all(color: _color(category).withOpacity(0.8)),
      borderRadius: BorderRadius.circular(20)),
    child: Text(category, style: TextStyle(color: _color(category).withOpacity(1.0),
      fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
  );
}

// ── Notes Tier Row ─────────────────────────────────────────────
class _NotesTier extends StatelessWidget {
  final String label;
  final String notes;
  final IconData icon;
  final Color color;
  const _NotesTier({required this.label, required this.notes, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kDivider)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 28, height: 28,
          decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 14)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 4),
          Text(notes, style: const TextStyle(color: kTextSecondary, fontSize: 13, height: 1.5)),
        ])),
      ]),
    );
  }
}
