String dbDate(DateTime d) => DateTime(d.year, d.month, d.day).toIso8601String().substring(0, 10);

class Category {
  final int? id;
  final String name;
  final String type; // income | expense
  final String icon;
  final bool isDefault;
  const Category({this.id, required this.name, required this.type, required this.icon, this.isDefault = false});

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int,
        name: m['name'] as String,
        type: m['type'] as String,
        icon: m['icon'] as String,
        isDefault: (m['is_default'] as int) == 1,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'type': type,
        'icon': icon,
        'is_default': isDefault ? 1 : 0,
      };
}

class TransactionItem {
  final int? id;
  final String type;
  final int amount; // Rupiah utuh (integer)
  final int categoryId;
  final DateTime date;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TransactionItem({
    this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.note = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionItem.fromMap(Map<String, Object?> m) => TransactionItem(
        id: m['id'] as int,
        type: m['type'] as String,
        amount: m['amount'] as int,
        categoryId: m['category_id'] as int,
        date: DateTime.parse(m['transaction_date'] as String),
        note: (m['note'] as String?) ?? '',
        createdAt: DateTime.parse(m['created_at'] as String),
        updatedAt: DateTime.parse(m['updated_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'type': type,
        'amount': amount,
        'category_id': categoryId,
        'transaction_date': dbDate(date),
        'note': note,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
