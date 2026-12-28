import 'product.dart';

class CartItem {
  final Product product;
  final bool isRetail;
  final int quantity;

  const CartItem({
    required this.product,
    required this.isRetail,
    required this.quantity,
  });

  String get key => '${product.id}_${isRetail ? 'ecer' : 'utama'}';
  int get unitPrice => isRetail ? product.retailPrice : product.sellPrice;
  int get unitHpp => isRetail ? product.retailHpp : product.hpp;
  String get unitLabel => isRetail ? product.retailUnit : product.unit;
  String get displayName => isRetail ? '${product.name} (${product.retailUnit})' : product.name;

  int get subtotalPrice => unitPrice * quantity;
  int get subtotalHpp => unitHpp * quantity;
  int get subtotalProfit => subtotalPrice - subtotalHpp;

  CartItem copyWith({int? quantity}) => CartItem(
        product: product,
        isRetail: isRetail,
        quantity: quantity ?? this.quantity,
      );
}

class TransactionItemSnapshot {
  final String name;
  final String unit;
  final int qty;
  final int unitPrice;
  final int unitHpp;

  const TransactionItemSnapshot({
    required this.name,
    required this.unit,
    required this.qty,
    required this.unitPrice,
    required this.unitHpp,
  });

  int get totalPrice => unitPrice * qty;
  int get totalHpp => unitHpp * qty;
  int get totalProfit => totalPrice - totalHpp;

  Map<String, dynamic> toJson() => {
        'name': name,
        'unit': unit,
        'qty': qty,
        'unitPrice': unitPrice,
        'unitHpp': unitHpp,
      };

  factory TransactionItemSnapshot.fromJson(Map<String, dynamic> json) => TransactionItemSnapshot(
        name: json['name'] as String,
        unit: json['unit'] as String,
        qty: (json['qty'] as num).toInt(),
        unitPrice: (json['unitPrice'] as num).toInt(),
        unitHpp: (json['unitHpp'] as num).toInt(),
      );
}

enum PaymentMethod { cash, qris }

class TransactionRecord {
  final String code;
  final DateTime createdAt;
  final PaymentMethod method;
  final String cashierName;
  final List<TransactionItemSnapshot> items;
  final int cashReceived;
  final bool pendingSync;

  const TransactionRecord({
    required this.code,
    required this.createdAt,
    required this.method,
    required this.cashReceived,
    required this.items,
    this.cashierName = 'Uung Suhanan',
    this.pendingSync = false,
  });

  int get totalOmzet => items.fold(0, (sum, i) => sum + i.totalPrice);
  int get totalHpp => items.fold(0, (sum, i) => sum + i.totalHpp);
  int get totalLaba => totalOmzet - totalHpp;
  int get change => method == PaymentMethod.cash ? (cashReceived - totalOmzet).clamp(0, 100000000) : 0;

  TransactionRecord copyWith({bool? pendingSync}) => TransactionRecord(
        code: code,
        createdAt: createdAt,
        method: method,
        cashierName: cashierName,
        items: items,
        cashReceived: cashReceived,
        pendingSync: pendingSync ?? this.pendingSync,
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'createdAt': createdAt.toIso8601String(),
        'method': method.name,
        'cashierName': cashierName,
        'items': items.map((e) => e.toJson()).toList(),
        'cashReceived': cashReceived,
        'pendingSync': pendingSync,
      };

  factory TransactionRecord.fromJson(Map<String, dynamic> json) => TransactionRecord(
        code: json['code'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        method: json['method'] == 'qris' ? PaymentMethod.qris : PaymentMethod.cash,
        cashierName: json['cashierName'] as String? ?? 'Uung Suhanan',
        items: (json['items'] as List<dynamic>)
            .map((e) => TransactionItemSnapshot.fromJson(e as Map<String, dynamic>))
            .toList(),
        cashReceived: (json['cashReceived'] as num).toInt(),
        pendingSync: json['pendingSync'] as bool? ?? false,
      );
}
