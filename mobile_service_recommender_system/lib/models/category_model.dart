class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.description = '',
    this.iconName = 'handyman',
    this.isActive = true,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final String iconName;
  final bool isActive;
  final DateTime createdAt;

  static final List<CategoryModel> defaultCategories =
      [
            'Electrician',
            'Plumber',
            'Carpenter',
            'Welder',
            'Bricklayer',
            'Painter',
            'Mechanic',
            'Tailor',
            'Fashion Designer',
            'Hair Stylist',
            'Barber',
            'AC Technician',
            'POP Installer',
            'Interior Decorator',
            'CCTV Installer',
            'Solar Technician',
            'Generator Repair',
            'Phone Repair',
            'Computer Technician',
            'Graphic Designer',
            'Photographer',
            'Cleaner',
            'Event Planner',
            'Furniture Maker',
          ]
          .asMap()
          .entries
          .map(
            (e) => CategoryModel(
              id: 'cat_${e.key + 1}',
              name: e.value,
              description: '${e.value} services',
              iconName: e.value.toLowerCase().replaceAll(' ', '_'),
              createdAt: DateTime(2026, 1, 1),
            ),
          )
          .toList();

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return CategoryModel(
      id: id ?? map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      iconName: (map['iconName'] ?? map['icon_name']) as String? ?? 'handyman',
      isActive: (map['isActive'] ?? map['is_active']) as bool? ?? true,
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'icon_name': iconName,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
  };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
