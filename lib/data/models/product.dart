class Product {
  final String id;
  final String name;
  final String category;
  final String barcode;
  final int hpp;
  final int sellPrice;
  final String unit;
  final int stock;
  final int minStock;
  final bool allowRetail;
  final int retailPerPack;
  final String retailUnit;
  final int retailPrice;
  final int retailRemainder;
  final String? imageAsset;
  final String? imageBase64;
  final bool isManualItem;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.barcode,
    required this.hpp,
    required this.sellPrice,
    required this.unit,
    required this.stock,
    this.minStock = 5,
    this.allowRetail = false,
    this.retailPerPack = 10,
    this.retailUnit = 'Sachet',
    this.retailPrice = 0,
    this.retailRemainder = 0,
    this.imageAsset,
    this.imageBase64,
    this.isManualItem = false,
  });

  int get profitPerPack => sellPrice - hpp;
  double get marginPercent => sellPrice > 0 ? (profitPerPack / sellPrice) * 100 : 0;

  int get retailHpp => allowRetail && retailPerPack > 0 ? (hpp / retailPerPack).round() : hpp;
  int get retailProfit => allowRetail ? (retailPrice - retailHpp) : 0;

  int get totalRetailUnits =>
      allowRetail && retailPerPack > 0 ? (stock * retailPerPack) + retailRemainder : stock;

  bool get isOutOfStock => !isManualItem && (allowRetail ? totalRetailUnits <= 0 : stock <= 0);
  bool get isCriticalStock => !isManualItem && stock <= minStock;

  String get stockSummary {
    if (allowRetail && retailRemainder > 0) {
      return '$stock ${unit.toLowerCase()} + $retailRemainder ${retailUnit.toLowerCase()}';
    }
    return '$stock ${unit.toLowerCase()}';
  }

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? barcode,
    int? hpp,
    int? sellPrice,
    String? unit,
    int? stock,
    int? minStock,
    bool? allowRetail,
    int? retailPerPack,
    String? retailUnit,
    int? retailPrice,
    int? retailRemainder,
    String? imageAsset,
    String? imageBase64,
    bool clearImageBase64 = false,
    bool? isManualItem,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      barcode: barcode ?? this.barcode,
      hpp: hpp ?? this.hpp,
      sellPrice: sellPrice ?? this.sellPrice,
      unit: unit ?? this.unit,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      allowRetail: allowRetail ?? this.allowRetail,
      retailPerPack: retailPerPack ?? this.retailPerPack,
      retailUnit: retailUnit ?? this.retailUnit,
      retailPrice: retailPrice ?? this.retailPrice,
      retailRemainder: retailRemainder ?? this.retailRemainder,
      imageAsset: imageAsset ?? this.imageAsset,
      imageBase64: clearImageBase64 ? null : (imageBase64 ?? this.imageBase64),
      isManualItem: isManualItem ?? this.isManualItem,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'barcode': barcode,
        'hpp': hpp,
        'sellPrice': sellPrice,
        'unit': unit,
        'stock': stock,
        'minStock': minStock,
        'allowRetail': allowRetail,
        'retailPerPack': retailPerPack,
        'retailUnit': retailUnit,
        'retailPrice': retailPrice,
        'retailRemainder': retailRemainder,
        'imageAsset': imageAsset,
        'imageBase64': imageBase64,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        barcode: json['barcode'] as String? ?? '',
        hpp: (json['hpp'] as num).toInt(),
        sellPrice: (json['sellPrice'] as num).toInt(),
        unit: json['unit'] as String,
        stock: (json['stock'] as num).toInt(),
        minStock: (json['minStock'] as num?)?.toInt() ?? 5,
        allowRetail: json['allowRetail'] as bool? ?? false,
        retailPerPack: (json['retailPerPack'] as num?)?.toInt() ?? 10,
        retailUnit: json['retailUnit'] as String? ?? 'Sachet',
        retailPrice: (json['retailPrice'] as num?)?.toInt() ?? 0,
        retailRemainder: (json['retailRemainder'] as num?)?.toInt() ?? 0,
        imageAsset: json['imageAsset'] as String?,
        imageBase64: json['imageBase64'] as String?,
      );
}

class StockHistoryEntry {
  final String id;
  final String productName;
  final int qtyAdded;
  final String unit;
  final String note;
  final DateTime createdAt;

  const StockHistoryEntry({
    required this.id,
    required this.productName,
    required this.qtyAdded,
    required this.unit,
    required this.note,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'productName': productName,
        'qtyAdded': qtyAdded,
        'unit': unit,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StockHistoryEntry.fromJson(Map<String, dynamic> json) => StockHistoryEntry(
        id: json['id'] as String,
        productName: json['productName'] as String,
        qtyAdded: (json['qtyAdded'] as num).toInt(),
        unit: json['unit'] as String,
        note: json['note'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
