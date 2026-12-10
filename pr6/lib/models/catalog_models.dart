class EnergyDrink {
  final int id;
  final String name;
  final String brand;
  final String flavor;
  final String category;
  final int caffeine;
  final int volume;
  final double price;
  final int year;
  final bool sugarFree;
  final DateTime? deletedAt;
  const EnergyDrink({
    required this.id,
    required this.name,
    required this.brand,
    required this.flavor,
    required this.category,
    required this.caffeine,
    required this.volume,
    required this.price,
    required this.year,
    required this.sugarFree,
    this.deletedAt,
  });
  bool get isDeleted => deletedAt != null;
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'flavor': flavor,
    'category': category,
    'caffeine': caffeine,
    'volume': volume,
    'price': price,
    'year': year,
    'sugarFree': sugarFree,
    'deletedAt': deletedAt?.toIso8601String(),
  };
  factory EnergyDrink.fromJson(Map<String, dynamic> json) => EnergyDrink(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    brand: json['brand'] as String? ?? '',
    flavor: json['flavor'] as String? ?? '',
    category: json['category'] as String? ?? '',
    caffeine: (json['caffeine'] as num?)?.toInt() ?? 0,
    volume: (json['volume'] as num?)?.toInt() ?? 0,
    price: (json['price'] as num?)?.toDouble() ?? 0,
    year: (json['year'] as num?)?.toInt() ?? 0,
    sugarFree: json['sugarFree'] as bool? ?? false,
    deletedAt: json['deletedAt'] == null
        ? null
        : DateTime.tryParse(json['deletedAt'] as String),
  );
  EnergyDrink copyWith({
    String? name,
    String? brand,
    String? flavor,
    String? category,
    int? caffeine,
    int? volume,
    double? price,
    int? year,
    bool? sugarFree,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) => EnergyDrink(
    id: id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    flavor: flavor ?? this.flavor,
    category: category ?? this.category,
    caffeine: caffeine ?? this.caffeine,
    volume: volume ?? this.volume,
    price: price ?? this.price,
    year: year ?? this.year,
    sugarFree: sugarFree ?? this.sugarFree,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
  );
}

class Brand {
  final int id;
  final String name;
  final String country;
  final int founded;
  final int products;
  final DateTime? deletedAt;
  const Brand({
    required this.id,
    required this.name,
    required this.country,
    required this.founded,
    required this.products,
    this.deletedAt,
  });
  bool get isDeleted => deletedAt != null;
  Brand copyWith({
    String? name,
    String? country,
    int? founded,
    int? products,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) => Brand(
    id: id,
    name: name ?? this.name,
    country: country ?? this.country,
    founded: founded ?? this.founded,
    products: products ?? this.products,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
  );
}

/// Дополнительные сущности предметной области ПР3.
/// Они подготовлены для следующих экранов каталога и демонстрируют связи:
/// напиток имеет бренд, ингредиенты и теги; покупатель имеет одну карту лояльности.
class Ingredient {
  final int id;
  final String name;
  final String effect;
  const Ingredient({
    required this.id,
    required this.name,
    required this.effect,
  });
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'effect': effect};
  factory Ingredient.fromJson(Map<String, dynamic> j) => Ingredient(
    id: (j['id'] as num?)?.toInt() ?? 0,
    name: (j['name'] as String?) ?? '',
    effect: (j['effect'] as String?) ?? '',
  );
}

class DrinkTag {
  final int id;
  final String name;
  const DrinkTag({required this.id, required this.name});
  Map<String, dynamic> toJson() => {'id': id, 'name': name};
  factory DrinkTag.fromJson(Map<String, dynamic> j) => DrinkTag(
    id: (j['id'] as num?)?.toInt() ?? 0,
    name: (j['name'] as String?) ?? '',
  );
}

class LoyaltyCard {
  final String number;
  final int points;
  const LoyaltyCard({required this.number, required this.points});
  Map<String, dynamic> toJson() => {'number': number, 'points': points};
  factory LoyaltyCard.fromJson(Map<String, dynamic> j) => LoyaltyCard(
    number: (j['number'] as String?) ?? '',
    points: (j['points'] as num?)?.toInt() ?? 0,
  );
}

class Customer {
  final int id;
  final String name;
  final String email;
  final LoyaltyCard card;
  const Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.card,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'card': card.toJson(),
  };
  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
    id: (j['id'] as num?)?.toInt() ?? 0,
    name: (j['name'] as String?) ?? '',
    email: (j['email'] as String?) ?? '',
    card: LoyaltyCard.fromJson(
      Map<String, dynamic>.from((j['card'] as Map?) ?? {}),
    ),
  );
}

class CatalogQuery {
  final String search;
  final String? category;
  final String? brand;
  final int? yearFrom;
  final int? yearTo;
  final String sort;
  final bool ascending;
  final int page;
  final int size;
  final bool includeDeleted;
  const CatalogQuery({
    this.search = '',
    this.category,
    this.brand,
    this.yearFrom,
    this.yearTo,
    this.sort = 'name',
    this.ascending = true,
    this.page = 1,
    this.size = 10,
    this.includeDeleted = false,
  });
  CatalogQuery copyWith({
    String? search,
    Object? category = _unset,
    Object? brand = _unset,
    Object? yearFrom = _unset,
    Object? yearTo = _unset,
    String? sort,
    bool? ascending,
    int? page,
    int? size,
    bool? includeDeleted,
  }) => CatalogQuery(
    search: search ?? this.search,
    category: category == _unset ? this.category : category as String?,
    brand: brand == _unset ? this.brand : brand as String?,
    yearFrom: yearFrom == _unset ? this.yearFrom : yearFrom as int?,
    yearTo: yearTo == _unset ? this.yearTo : yearTo as int?,
    sort: sort ?? this.sort,
    ascending: ascending ?? this.ascending,
    page: page ?? 1,
    size: size ?? this.size,
    includeDeleted: includeDeleted ?? this.includeDeleted,
  );
  static const _unset = Object();
}

class PageResult<T> {
  final List<T> items;
  final int page;
  final int size;
  final int total;
  const PageResult({
    required this.items,
    required this.page,
    required this.size,
    required this.total,
  });
  int get totalPages => total == 0 ? 1 : (total / size).ceil();
  bool get hasPrevious => page > 1;
  bool get hasNext => page < totalPages;
  PageResult.empty() : items = <T>[], page = 1, size = 10, total = 0;
}
