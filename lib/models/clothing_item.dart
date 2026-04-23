class ClothingItem {
  final int id;
  final String name;
  final String category;
  final int wears;
  final int colorValue;
  final double? price;
  final int? lastWornDays;

  ClothingItem({
    required this.id,
    required this.name,
    required this.category,
    required this.wears,
    required this.colorValue,
    this.price,
    this.lastWornDays,
  });

  factory ClothingItem.fromJson(Map<String, dynamic> json) {
    return ClothingItem(
      id: json['id'],
      name: json['name'],
      category: json['category'] ?? 'General',
      wears: json['wearCount'] ?? 0,
      colorValue: 0xFFFAF9F6, // Default background color
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      lastWornDays: json['lastWornDate'] != null 
          ? DateTime.now().difference(DateTime.parse(json['lastWornDate'])).inDays 
          : 999,
    );
  }
}
