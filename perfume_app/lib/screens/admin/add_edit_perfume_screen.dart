import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/perfume.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';
import '../../utils/app_strings.dart';
import '../../widgets/widgets.dart';
import '../../widgets/image_widget.dart';

const _categories = [
  'Oud','Oriental','Floral','Woody','Gourmand',
  'Fresh','Musk','Leather','Citrus','Aquatic',
];

class AddEditPerfumeScreen extends StatefulWidget {
  final Perfume? perfume;
  const AddEditPerfumeScreen({super.key, this.perfume});
  @override
  State<AddEditPerfumeScreen> createState() => _State();
}

class _State extends State<AddEditPerfumeScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl, _nameArCtrl;
  late TextEditingController _descCtrl, _descArCtrl;
  late TextEditingController _inspCtrl, _inspArCtrl;
  late TextEditingController _topCtrl,  _midCtrl, _baseCtrl;

  String? _brandId;
  String? _category;
  bool _available = true;

  // Image state
  String  _existingBase64 = '';  // already-saved base64 from record
  Uint8List? _newBytes;           // newly picked bytes (web + mobile)
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.perfume;
    _nameCtrl   = TextEditingController(text: p?.name ?? '');
    _nameArCtrl = TextEditingController(text: p?.nameAr ?? '');
    _descCtrl   = TextEditingController(text: p?.description ?? '');
    _descArCtrl = TextEditingController(text: p?.descriptionAr ?? '');
    _inspCtrl   = TextEditingController(text: p?.inspiredBy ?? '');
    _inspArCtrl = TextEditingController(text: p?.inspiredByAr ?? '');
    _topCtrl    = TextEditingController(text: p?.topNotes ?? '');
    _midCtrl    = TextEditingController(text: p?.middleNotes ?? '');
    _baseCtrl   = TextEditingController(text: p?.baseNotes ?? '');
    _brandId    = p?.brandId;
    _category   = (p?.category.isNotEmpty == true) ? p!.category : null;
    _available  = p?.isAvailable ?? true;
    _existingBase64 = p?.imageBase64 ?? '';
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl,_nameArCtrl,_descCtrl,_descArCtrl,
        _inspCtrl,_inspArCtrl,_topCtrl,_midCtrl,_baseCtrl]) c.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked == null) return;
    // Always read as bytes — works on both web and mobile
    final bytes = await picked.readAsBytes();
    if (bytes.isNotEmpty) setState(() => _newBytes = bytes);
  }

  Future<void> _save(AppProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    if (_brandId == null || _brandId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a brand')));
      return;
    }
    setState(() => _saving = true);
    try {
      final id = widget.perfume?.id ?? const Uuid().v4();

      // Convert newly picked bytes to base64
      String finalBase64 = _existingBase64;
      if (_newBytes != null) {
        finalBase64 = await provider.imageToBase64(
          webBytes: _newBytes,
          filePath: kIsWeb ? null : '', // bytes already loaded, filePath unused
        );
        if (finalBase64.isEmpty && _newBytes != null) {
          // Fallback: encode directly since bytes are already in memory
          finalBase64 = base64Encode(_newBytes!);
        }
      }

      final pf = Perfume(
        id: id,
        name: _nameCtrl.text.trim(),
        nameAr: _nameArCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        descriptionAr: _descArCtrl.text.trim(),
        brandId: _brandId!,
        imageBase64: finalBase64,
        inspiredBy: _inspCtrl.text.trim(),
        inspiredByAr: _inspArCtrl.text.trim(),
        category: _category ?? '',
        topNotes: _topCtrl.text.trim(),
        middleNotes: _midCtrl.text.trim(),
        baseNotes: _baseCtrl.text.trim(),
        isAvailable: _available,
      );

      if (widget.perfume == null) await provider.addPerfume(pf);
      else await provider.updatePerfume(pf);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e'), backgroundColor: kError));
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = AppStrings(isAr: provider.isArabic);
    final brands = provider.brands;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(widget.perfume != null ? s.editPerfume : s.addPerfume),
        actions: [
          _saving
              ? const Padding(padding: EdgeInsets.all(16),
                  child: SizedBox(width:20,height:20,
                    child: CircularProgressIndicator(color:kGold,strokeWidth:2)))
              : TextButton(
                  onPressed: () => _save(provider),
                  child: Text(s.save,
                      style: const TextStyle(color:kGold,fontWeight:FontWeight.w700))),
        ],
      ),
      body: Form(key: _formKey, child: ListView(
        padding: const EdgeInsets.all(kPaddingM),
        children: [
          // ── Image ──────────────────────────────────────────
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 200, width: double.infinity,
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(kRadiusL),
                border: Border.all(color: kGold.withOpacity(0.4))),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(kRadiusL),
                child: _imagePreview(s)),
            ),
          ),
          const SizedBox(height: 20),

          // ── Brand ──────────────────────────────────────────
          SectionLabel(label: s.brand, icon: Icons.label_outline_rounded),
          const SizedBox(height: 8),
          brands.isEmpty
              ? _infoBox('Add brands first')
              : DropdownButtonFormField<String>(
                  value: _brandId,
                  dropdownColor: kSurface2,
                  style: const TextStyle(color: kText),
                  decoration: InputDecoration(hintText: s.selectBrand),
                  items: brands.map((b) => DropdownMenuItem(
                      value: b.id,
                      child: Text(provider.isArabic ? b.nameAr : b.name)))
                    .toList(),
                  onChanged: (v) => setState(() => _brandId = v)),
          const SizedBox(height: 16),

          // ── Category ───────────────────────────────────────
          SectionLabel(label: s.category, icon: Icons.category_outlined),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _category,
            dropdownColor: kSurface2,
            style: const TextStyle(color: kText),
            decoration: const InputDecoration(hintText: 'Select category'),
            items: _categories.map((c) =>
                DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v)),
          const SizedBox(height: 20),

          // ── Names ──────────────────────────────────────────
          SectionLabel(label: s.perfumeName, icon: Icons.drive_file_rename_outline_rounded),
          const SizedBox(height: 8),
          _field(_nameCtrl, s.perfumeName, required: true),
          const SizedBox(height: 12),
          _field(_nameArCtrl, s.perfumeNameAr, isAr: true),
          const SizedBox(height: 20),

          SectionLabel(label: s.inspiredBy, icon: Icons.lightbulb_outline_rounded),
          const SizedBox(height: 8),
          _field(_inspCtrl, s.inspiredByEn),
          const SizedBox(height: 12),
          _field(_inspArCtrl, s.inspiredByAr, isAr: true),
          const SizedBox(height: 20),

          SectionLabel(label: s.description, icon: Icons.description_outlined),
          const SizedBox(height: 8),
          _field(_descCtrl, s.descriptionEn, maxLines: 3),
          const SizedBox(height: 12),
          _field(_descArCtrl, s.descriptionAr, maxLines: 3, isAr: true),
          const SizedBox(height: 20),

          // ── Notes ──────────────────────────────────────────
          SectionLabel(label: s.scentNotes, icon: Icons.blur_on_rounded),
          const SizedBox(height: 8),
          _field(_topCtrl,  s.topNotes),
          const SizedBox(height: 10),
          _field(_midCtrl,  s.middleNotes),
          const SizedBox(height: 10),
          _field(_baseCtrl, s.baseNotes),
          const SizedBox(height: 20),

          // ── Available toggle ───────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: kSurface,
              borderRadius: BorderRadius.circular(kRadius),
              border: Border.all(color: kDivider)),
            child: SwitchListTile(
              value: _available,
              onChanged: (v) => setState(() => _available = v),
              title: Text(s.markAvailable,
                  style: const TextStyle(color: kText, fontSize: 14)),
              activeColor: kGold,
              contentPadding: EdgeInsets.zero)),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: _saving ? null : () => _save(provider),
            child: Text(widget.perfume != null ? s.save : s.addPerfume)),
          const SizedBox(height: 40),
        ],
      )),
    );
  }

  Widget _imagePreview(AppStrings s) {
    // Newly picked — show from bytes directly
    if (_newBytes != null) {
      return Stack(fit: StackFit.expand, children: [
        Image.memory(_newBytes!, fit: BoxFit.cover),
        Positioned(bottom: 8, right: 8, child: _changeBtn(s)),
      ]);
    }
    // Existing saved image
    if (_existingBase64.isNotEmpty) {
      return Stack(fit: StackFit.expand, children: [
        AppImage(imageBase64: _existingBase64, fit: BoxFit.cover),
        Positioned(bottom: 8, right: 8, child: _changeBtn(s)),
      ]);
    }
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.add_photo_alternate_outlined, color: kGold, size: 40),
      const SizedBox(height: 8),
      Text(s.addPhoto, style: const TextStyle(color: kTextSecondary, fontSize: 13)),
    ]);
  }

  Widget _changeBtn(AppStrings s) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: kBackground.withOpacity(0.75),
      borderRadius: BorderRadius.circular(20)),
    child: Text(s.changePhoto,
        style: const TextStyle(color: kGold, fontSize: 11)));

  Widget _infoBox(String msg) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: kSurface,
      borderRadius: BorderRadius.circular(kRadius),
      border: Border.all(color: kDivider)),
    child: Text(msg, style: const TextStyle(color: kTextSecondary)));

  Widget _field(TextEditingController ctrl, String label,
      {int maxLines = 1, bool required = false, bool isAr = false}) =>
      Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: TextFormField(
          controller: ctrl, maxLines: maxLines,
          style: const TextStyle(color: kText),
          decoration: InputDecoration(labelText: label),
          validator: required
              ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
              : null));
}
