class Brand {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final String imageBase64;   // base64 image stored directly in record

  const Brand({
    required this.id,
    required this.name,
    required this.nameAr,
    this.description = '',
    this.descriptionAr = '',
    this.imageBase64 = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'nameAr': nameAr,
        'description': description,
        'descriptionAr': descriptionAr,
        'imageBase64': imageBase64,
      };

  factory Brand.fromMap(Map<String, dynamic> map) => Brand(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        nameAr: map['nameAr']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        descriptionAr: map['descriptionAr']?.toString() ?? '',
        imageBase64: map['imageBase64']?.toString() ?? '',
      );

  Brand copyWith({
    String? id, String? name, String? nameAr,
    String? description, String? descriptionAr,
    String? imageBase64,
  }) => Brand(
        id: id ?? this.id,
        name: name ?? this.name,
        nameAr: nameAr ?? this.nameAr,
        description: description ?? this.description,
        descriptionAr: descriptionAr ?? this.descriptionAr,
        imageBase64: imageBase64 ?? this.imageBase64,
      );
}
