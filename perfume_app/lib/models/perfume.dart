class Perfume {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final String brandId;
  final String imageBase64;   // base64 image stored directly in record
  final String inspiredBy;
  final String inspiredByAr;
  final String category;
  final String topNotes;
  final String middleNotes;
  final String baseNotes;
  final bool isAvailable;

  const Perfume({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.brandId,
    this.imageBase64 = '',
    this.inspiredBy = '',
    this.inspiredByAr = '',
    this.category = '',
    this.topNotes = '',
    this.middleNotes = '',
    this.baseNotes = '',
    this.isAvailable = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'nameAr': nameAr,
        'description': description,
        'descriptionAr': descriptionAr,
        'brandId': brandId,
        'imageBase64': imageBase64,
        'inspiredBy': inspiredBy,
        'inspiredByAr': inspiredByAr,
        'category': category,
        'topNotes': topNotes,
        'middleNotes': middleNotes,
        'baseNotes': baseNotes,
        'isAvailable': isAvailable ? 1 : 0,
      };

  factory Perfume.fromMap(Map<String, dynamic> map) => Perfume(
        id: _s(map['id']),
        name: _s(map['name']),
        nameAr: _s(map['nameAr']),
        description: _s(map['description']),
        descriptionAr: _s(map['descriptionAr']),
        brandId: _s(map['brandId']),
        // Support old 'imagePath' key during migration — ignored for new records
        imageBase64: _s(map['imageBase64']),
        inspiredBy: _s(map['inspiredBy']),
        inspiredByAr: _s(map['inspiredByAr']),
        category: _s(map['category']),
        topNotes: _s(map['topNotes'] ?? map['scentNotes']),
        middleNotes: _s(map['middleNotes']),
        baseNotes: _s(map['baseNotes']),
        isAvailable: _b(map['isAvailable']),
      );

  static String _s(dynamic v) => v?.toString() ?? '';
  static bool _b(dynamic v) {
    if (v == null) return true;
    if (v is bool) return v;
    if (v is int)  return v != 0;
    return v.toString() == '1' || v.toString().toLowerCase() == 'true';
  }

  Perfume copyWith({
    String? id, String? name, String? nameAr,
    String? description, String? descriptionAr,
    String? brandId, String? imageBase64,
    String? inspiredBy, String? inspiredByAr,
    String? category, String? topNotes,
    String? middleNotes, String? baseNotes,
    bool? isAvailable,
  }) => Perfume(
        id: id ?? this.id,
        name: name ?? this.name,
        nameAr: nameAr ?? this.nameAr,
        description: description ?? this.description,
        descriptionAr: descriptionAr ?? this.descriptionAr,
        brandId: brandId ?? this.brandId,
        imageBase64: imageBase64 ?? this.imageBase64,
        inspiredBy: inspiredBy ?? this.inspiredBy,
        inspiredByAr: inspiredByAr ?? this.inspiredByAr,
        category: category ?? this.category,
        topNotes: topNotes ?? this.topNotes,
        middleNotes: middleNotes ?? this.middleNotes,
        baseNotes: baseNotes ?? this.baseNotes,
        isAvailable: isAvailable ?? this.isAvailable,
      );
}
