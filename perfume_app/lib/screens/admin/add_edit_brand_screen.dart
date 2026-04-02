import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/brand.dart';
import '../../providers/app_provider.dart';
import '../../utils/constants.dart';
import '../../utils/app_strings.dart';
import '../../widgets/widgets.dart';
import '../../widgets/image_widget.dart';

class AddEditBrandScreen extends StatefulWidget {
  final Brand? brand;
  const AddEditBrandScreen({super.key, this.brand});
  @override
  State<AddEditBrandScreen> createState() => _State();
}

class _State extends State<AddEditBrandScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl, _nameArCtrl, _descCtrl, _descArCtrl;

  String    _existingBase64 = '';
  Uint8List? _newBytes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.brand;
    _nameCtrl   = TextEditingController(text: b?.name ?? '');
    _nameArCtrl = TextEditingController(text: b?.nameAr ?? '');
    _descCtrl   = TextEditingController(text: b?.description ?? '');
    _descArCtrl = TextEditingController(text: b?.descriptionAr ?? '');
    _existingBase64 = b?.imageBase64 ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _nameArCtrl.dispose();
    _descCtrl.dispose(); _descArCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 80,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.isNotEmpty) setState(() => _newBytes = bytes);
  }

  Future<void> _save(AppProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final id = widget.brand?.id ?? const Uuid().v4();

      String finalBase64 = _existingBase64;
      if (_newBytes != null) {
        // Encode bytes directly — works on both web and mobile
        finalBase64 = base64Encode(_newBytes!);
      }

      final brand = Brand(
        id: id,
        name: _nameCtrl.text.trim(),
        nameAr: _nameArCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        descriptionAr: _descArCtrl.text.trim(),
        imageBase64: finalBase64,
      );

      if (widget.brand == null) await provider.addBrand(brand);
      else await provider.updateBrand(brand);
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
    final isEdit = widget.brand != null;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(isEdit ? s.editBrand : s.addBrand),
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
          // ── Logo ───────────────────────────────────────────
          Center(
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 140, height: 140,
                decoration: BoxDecoration(
                  color: kSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: kGold.withOpacity(0.4), width: 2)),
                child: ClipOval(child: _imagePreview(s)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(child: Text('Tap to add brand logo',
              style: TextStyle(color: kTextSecondary, fontSize: 12))),
          const SizedBox(height: 24),

          // ── Names ──────────────────────────────────────────
          SectionLabel(label: s.brandName, icon: Icons.label_outline_rounded),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameCtrl,
            style: const TextStyle(color: kText),
            decoration: InputDecoration(labelText: s.brandName),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
          const SizedBox(height: 12),
          Directionality(textDirection: TextDirection.rtl,
            child: TextFormField(
              controller: _nameArCtrl,
              style: const TextStyle(color: kText),
              decoration: InputDecoration(labelText: s.brandNameAr))),
          const SizedBox(height: 20),

          SectionLabel(label: s.description, icon: Icons.description_outlined),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descCtrl, maxLines: 3,
            style: const TextStyle(color: kText),
            decoration: InputDecoration(labelText: s.descriptionEn)),
          const SizedBox(height: 12),
          Directionality(textDirection: TextDirection.rtl,
            child: TextFormField(
              controller: _descArCtrl, maxLines: 3,
              style: const TextStyle(color: kText),
              decoration: InputDecoration(labelText: s.descriptionAr))),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: _saving ? null : () => _save(provider),
            child: Text(isEdit ? s.save : s.addBrand)),
          const SizedBox(height: 40),
        ],
      )),
    );
  }

  Widget _imagePreview(AppStrings s) {
    if (_newBytes != null) return Image.memory(_newBytes!, fit: BoxFit.cover);
    if (_existingBase64.isNotEmpty) {
      return AppImage(imageBase64: _existingBase64, fit: BoxFit.cover);
    }
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.add_photo_alternate_outlined, color: kGold, size: 32),
      const SizedBox(height: 4),
      Text(s.addPhoto,
          style: const TextStyle(color: kTextSecondary, fontSize: 11)),
    ]);
  }
}
