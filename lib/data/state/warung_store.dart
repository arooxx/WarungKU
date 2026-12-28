import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_colors.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../models/user_employee.dart';

class WarungStore extends ChangeNotifier {
  static const _kProductsKey = 'wk_products_v1';
  static const _kTxKey = 'wk_transactions_v1';
  static const _kDarkKey = 'wk_dark_mode_v1';
  static const _kPresetKey = 'wk_theme_preset_v1';
  static const _kCustomColorsKey = 'wk_custom_colors_v1';
  static const _kCategoriesKey = 'wk_categories_v1';
  static const _kEmployeesKey = 'wk_employees_v1';
  static const _kStockHistoryKey = 'wk_stock_history_v1';
  static const _kStoreInfoKey = 'wk_store_info_v1';
  static const _kOfflineKey = 'wk_offline_mode_v1';
  static const _kOwnerPasswordKey = 'wk_owner_password_v1';
  static const _kOwnerAvatarKey = 'wk_owner_avatar_v1';

  bool _isDark = false;
  String _selectedPresetId = 'cobalt';
  Color _customPrimary = AppColors.cobalt;
  Color _customDark = AppColors.navy;
  Color _customSoft = AppColors.cobaltSoft;

  UserRole _currentRole = UserRole.pemilik;
  String _currentUserName = 'Uung Suhanan';
  String _currentUsername = 'uung';
  String _ownerPassword = 'warungku123';
  String? _ownerAvatarBase64;
  bool _isOffline = false;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  PaymentMethod _checkoutMethod = PaymentMethod.cash;

  StoreInfo _storeInfo = const StoreInfo(
    name: 'Warung Berkah',
    address: 'Jl. Siliwangi No. 48, Kuningan, Jawa Barat',
    phone: '0812-3456-7890',
    qrisMerchantId: 'ID1025425254527',
    receiptFooter: 'Terima kasih telah berbelanja di Warung Berkah!',
  );

  List<String> _categories = ['Minuman', 'Makanan', 'Sembako', 'Obat', 'Rokok'];
  late List<Product> _products;
  final Map<String, CartItem> _cart = {};
  late List<TransactionRecord> _transactions;
  late List<Employee> _employees;
  late List<StockHistoryEntry> _stockHistory;

  WarungStore() {
    _seedInitialData();
  }

  // Getters
  bool get isDark => _isDark;
  String get selectedPresetId => _selectedPresetId;
  Color get primaryColor => _customPrimary;
  Color get darkColor => _customDark;
  Color get softColor => _customSoft;

  UserRole get currentRole => _currentRole;
  bool get isOwner => _currentRole == UserRole.pemilik;
  String get currentUserName => _currentUserName;
  String get currentUsername => _currentUsername;
  String get ownerPassword => _ownerPassword;
  String? get currentUserAvatarBase64 {
    if (isOwner) return _ownerAvatarBase64;
    return findEmployeeByUsername(_currentUsername)?.avatarBase64;
  }

  bool get isOffline => _isOffline;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  PaymentMethod get checkoutMethod => _checkoutMethod;
  StoreInfo get storeInfo => _storeInfo;

  List<String> get categories => List.unmodifiable(_categories);
  List<Product> get products => List.unmodifiable(_products);
  List<CartItem> get cartItems => _cart.values.toList();
  List<TransactionRecord> get transactions => List.unmodifiable(_transactions);
  List<Employee> get employees => List.unmodifiable(_employees);
  List<StockHistoryEntry> get stockHistory => List.unmodifiable(_stockHistory);

  int get cartItemCount => _cart.values.fold(0, (s, c) => s + c.quantity);
  int get cartTotal => _cart.values.fold(0, (s, c) => s + c.subtotalPrice);
  int get pendingSyncCount => _transactions.where((t) => t.pendingSync).length;
  int get pendingSyncTotal => _transactions.where((t) => t.pendingSync).fold(0, (s, t) => s + t.totalOmzet);

  List<Product> get filteredProducts {
    return _products.where((p) {
      final matchesCat = _selectedCategory == 'Semua' || p.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty || p.name.toLowerCase().contains(q) || p.barcode.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  List<Product> get criticalProducts => _products.where((p) => p.isCriticalStock).toList();
  List<Product> get retailProducts => _products.where((p) => p.allowRetail).toList();

  Product? findProductByBarcode(String barcode) {
    final clean = barcode.trim().toLowerCase();
    if (clean.isEmpty) return null;
    for (final p in _products) {
      if (p.barcode.trim().toLowerCase() == clean) return p;
    }
    return null;
  }

  Future<void> loadPersisted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDark = prefs.getBool(_kDarkKey) ?? false;
      _isOffline = prefs.getBool(_kOfflineKey) ?? false;
      if (_isOffline) _checkoutMethod = PaymentMethod.cash;
      _ownerPassword = prefs.getString(_kOwnerPasswordKey) ?? _ownerPassword;
      _ownerAvatarBase64 = prefs.getString(_kOwnerAvatarKey);

      final presetId = prefs.getString(_kPresetKey);
      if (presetId != null) {
        if (presetId == 'custom') {
          final rawColors = prefs.getString(_kCustomColorsKey);
          if (rawColors != null) {
            final map = jsonDecode(rawColors) as Map<String, dynamic>;
            _selectedPresetId = 'custom';
            _customPrimary = Color((map['primary'] as num).toInt());
            _customDark = Color((map['dark'] as num).toInt());
            _customSoft = Color((map['soft'] as num).toInt());
          }
        } else {
          applyPreset(presetId, persist: false);
        }
      }

      final rawCats = prefs.getStringList(_kCategoriesKey);
      if (rawCats != null && rawCats.isNotEmpty) {
        _categories = rawCats;
      }

      final rawProds = prefs.getString(_kProductsKey);
      if (rawProds != null) {
        final decoded = jsonDecode(rawProds) as List<dynamic>;
        _products = decoded.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      }

      final rawTx = prefs.getString(_kTxKey);
      if (rawTx != null) {
        final decoded = jsonDecode(rawTx) as List<dynamic>;
        _transactions = decoded.map((e) => TransactionRecord.fromJson(e as Map<String, dynamic>)).toList();
      }

      final rawEmps = prefs.getString(_kEmployeesKey);
      if (rawEmps != null) {
        final decoded = jsonDecode(rawEmps) as List<dynamic>;
        _employees = decoded.map((e) => Employee.fromJson(e as Map<String, dynamic>)).toList();
      }

      final rawHistory = prefs.getString(_kStockHistoryKey);
      if (rawHistory != null) {
        final decoded = jsonDecode(rawHistory) as List<dynamic>;
        _stockHistory = decoded.map((e) => StockHistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
      }

      final rawStoreInfo = prefs.getString(_kStoreInfoKey);
      if (rawStoreInfo != null) {
        _storeInfo = StoreInfo.fromJson(jsonDecode(rawStoreInfo) as Map<String, dynamic>);
      }

      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kDarkKey, _isDark);
      await prefs.setBool(_kOfflineKey, _isOffline);
      await prefs.setString(_kOwnerPasswordKey, _ownerPassword);
      if (_ownerAvatarBase64 != null) {
        await prefs.setString(_kOwnerAvatarKey, _ownerAvatarBase64!);
      } else {
        await prefs.remove(_kOwnerAvatarKey);
      }
      await prefs.setString(_kPresetKey, _selectedPresetId);
      if (_selectedPresetId == 'custom') {
        await prefs.setString(
          _kCustomColorsKey,
          jsonEncode({
            'primary': _customPrimary.toARGB32(),
            'dark': _customDark.toARGB32(),
            'soft': _customSoft.toARGB32(),
          }),
        );
      }
      await prefs.setStringList(_kCategoriesKey, _categories);
      await prefs.setString(_kProductsKey, jsonEncode(_products.map((p) => p.toJson()).toList()));
      await prefs.setString(_kTxKey, jsonEncode(_transactions.map((t) => t.toJson()).toList()));
      await prefs.setString(_kEmployeesKey, jsonEncode(_employees.map((e) => e.toJson()).toList()));
      await prefs.setString(_kStockHistoryKey, jsonEncode(_stockHistory.map((s) => s.toJson()).toList()));
      await prefs.setString(_kStoreInfoKey, jsonEncode(_storeInfo.toJson()));
    } catch (_) {}
  }

  void _seedInitialData() {
    _products = [
      Product(
        id: 'p1',
        name: 'Aqua Botol 1.5L',
        category: 'Minuman',
        barcode: '8992775101012',
        hpp: 4500,
        sellPrice: 6000,
        unit: 'Botol',
        stock: 24,
        minStock: 8,
        imageAsset: 'assets/images/products/aqua1500.jpg',
      ),
      Product(
        id: 'p2',
        name: 'Indomie Goreng',
        category: 'Makanan',
        barcode: '8998866200011',
        hpp: 2800,
        sellPrice: 3500,
        unit: 'Pcs',
        stock: 48,
        minStock: 10,
        imageAsset: 'assets/images/products/indomie.jpg',
      ),
      Product(
        id: 'p3',
        name: 'Minyak Goreng 1L',
        category: 'Sembako',
        barcode: '8991102112203',
        hpp: 15500,
        sellPrice: 18000,
        unit: 'Botol',
        stock: 3,
        minStock: 5,
        imageAsset: 'assets/images/products/minyak1l.jpg',
      ),
      Product(
        id: 'p4',
        name: 'Good Day 3in1',
        category: 'Minuman',
        barcode: '8992761136024',
        hpp: 14500,
        sellPrice: 18500,
        unit: 'Renceng',
        stock: 24,
        minStock: 5,
        allowRetail: true,
        retailPerPack: 10,
        retailUnit: 'Sachet',
        retailPrice: 2000,
        imageAsset: 'assets/images/products/goodday.jpg',
      ),
      Product(
        id: 'p5',
        name: 'Coca-Cola 390ml',
        category: 'Minuman',
        barcode: '8992741900115',
        hpp: 4800,
        sellPrice: 6500,
        unit: 'Botol',
        stock: 18,
        minStock: 6,
        imageAsset: 'assets/images/products/cocacola.jpg',
      ),
      Product(
        id: 'p6',
        name: 'Antangin JRG',
        category: 'Obat',
        barcode: '8998899110205',
        hpp: 42000,
        sellPrice: 50000,
        unit: 'Kotak',
        stock: 2,
        minStock: 5,
        allowRetail: true,
        retailPerPack: 12,
        retailUnit: 'Sachet',
        retailPrice: 4500,
        imageAsset: 'assets/images/products/antangin.jpg',
      ),
      Product(
        id: 'p7',
        name: 'Aqua Botol 600ml',
        category: 'Minuman',
        barcode: '8992775101029',
        hpp: 2800,
        sellPrice: 4000,
        unit: 'Botol',
        stock: 36,
        minStock: 10,
        imageAsset: 'assets/images/products/aqua600.jpg',
      ),
      Product(
        id: 'p8',
        name: 'Teh Pucuk Harum',
        category: 'Minuman',
        barcode: '8996001600269',
        hpp: 3000,
        sellPrice: 4000,
        unit: 'Botol',
        stock: 30,
        minStock: 8,
        imageAsset: 'assets/images/products/tehpucuk.jpg',
      ),
      Product(
        id: 'p9',
        name: 'Kapal Api 6g',
        category: 'Minuman',
        barcode: '8991002104557',
        hpp: 11500,
        sellPrice: 14000,
        unit: 'Renceng',
        stock: 16,
        minStock: 5,
        allowRetail: true,
        retailPerPack: 10,
        retailUnit: 'Sachet',
        retailPrice: 1500,
        imageAsset: 'assets/images/products/kapalapi.jpg',
      ),
      Product(
        id: 'p10',
        name: 'Beras Pandan 5kg',
        category: 'Sembako',
        barcode: '8993001880012',
        hpp: 64000,
        sellPrice: 72000,
        unit: 'Karung',
        stock: 4,
        minStock: 5,
        imageAsset: 'assets/images/products/beras5kg.jpg',
      ),
      Product(
        id: 'p11',
        name: 'Gula Pasir 1kg',
        category: 'Sembako',
        barcode: '8993001880043',
        hpp: 15000,
        sellPrice: 17500,
        unit: 'Kg',
        stock: 10,
        minStock: 5,
        imageAsset: 'assets/images/products/gula1kg.jpg',
      ),
      Product(
        id: 'p12',
        name: 'Surya Pro 16',
        category: 'Rokok',
        barcode: '8998989100161',
        hpp: 28500,
        sellPrice: 32000,
        unit: 'Bungkus',
        stock: 2,
        minStock: 6,
        allowRetail: true,
        retailPerPack: 16,
        retailUnit: 'Batang',
        retailPrice: 2500,
        imageAsset: 'assets/images/products/suryapro.jpg',
      ),
    ];

    // Seed initial cart matching prototype (Rp 24.500 -> 6 item)
    _cart['p1_utama'] = CartItem(product: _products[0], isRetail: false, quantity: 2);
    _cart['p2_utama'] = CartItem(product: _products[1], isRetail: false, quantity: 3);
    _cart['p4_ecer'] = CartItem(product: _products[3], isRetail: true, quantity: 1);

    final now = DateTime.now();
    _transactions = [
      TransactionRecord(
        code: '#240064',
        createdAt: DateTime(now.year, now.month, now.day, 9, 40),
        method: PaymentMethod.cash,
        cashReceived: 30000,
        items: const [
          TransactionItemSnapshot(name: 'Aqua Botol 1.5L', unit: 'Botol', qty: 2, unitPrice: 6000, unitHpp: 4500),
          TransactionItemSnapshot(name: 'Indomie Goreng', unit: 'Pcs', qty: 3, unitPrice: 3500, unitHpp: 2800),
          TransactionItemSnapshot(name: 'Good Day 3in1 (Sachet)', unit: 'Sachet', qty: 1, unitPrice: 2000, unitHpp: 1450),
        ],
      ),
      TransactionRecord(
        code: '#240063',
        createdAt: DateTime(now.year, now.month, now.day, 8, 55),
        method: PaymentMethod.qris,
        cashReceived: 36000,
        items: const [
          TransactionItemSnapshot(name: 'Minyak Goreng 1L', unit: 'Botol', qty: 2, unitPrice: 18000, unitHpp: 15500),
        ],
      ),
      TransactionRecord(
        code: '#240062',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        method: PaymentMethod.cash,
        cashReceived: 80000,
        items: const [
          TransactionItemSnapshot(name: 'Beras Pandan 5kg', unit: 'Karung', qty: 1, unitPrice: 72000, unitHpp: 64000),
          TransactionItemSnapshot(name: 'Teh Pucuk Harum', unit: 'Botol', qty: 1, unitPrice: 4000, unitHpp: 3000),
        ],
      ),
      TransactionRecord(
        code: '#240061',
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        method: PaymentMethod.qris,
        cashReceived: 78500,
        items: const [
          TransactionItemSnapshot(name: 'Surya Pro 16', unit: 'Bungkus', qty: 2, unitPrice: 32000, unitHpp: 28500),
          TransactionItemSnapshot(name: 'Good Day 3in1 (Sachet)', unit: 'Sachet', qty: 2, unitPrice: 2000, unitHpp: 1450),
          TransactionItemSnapshot(name: 'Indomie Goreng', unit: 'Pcs', qty: 3, unitPrice: 3500, unitHpp: 2800),
        ],
      ),
      TransactionRecord(
        code: '#240060',
        createdAt: now.subtract(const Duration(days: 3, hours: 1)),
        method: PaymentMethod.cash,
        cashReceived: 50000,
        items: const [
          TransactionItemSnapshot(name: 'Gula Pasir 1kg', unit: 'Kg', qty: 1, unitPrice: 17500, unitHpp: 15000),
          TransactionItemSnapshot(name: 'Coca-Cola 390ml', unit: 'Botol', qty: 2, unitPrice: 6500, unitHpp: 4800),
        ],
      ),
    ];

    _employees = [
      Employee(
        id: 'e1',
        name: 'Rizky Pratama',
        username: '@rizky_kasir',
        roleLabel: 'Kasir',
        status: AccountStatus.menunggu,
        phone: '0852-9100-4411',
        joinedAt: now.subtract(const Duration(hours: 5)),
      ),
      Employee(
        id: 'e2',
        name: 'Muslim',
        username: '@muslim',
        roleLabel: 'Kasir',
        status: AccountStatus.aktif,
        phone: '0813-2201-8899',
        joinedAt: now.subtract(const Duration(days: 45)),
      ),
      Employee(
        id: 'e3',
        name: 'Siti Aminah',
        username: '@siti_kasir',
        roleLabel: 'Kasir',
        status: AccountStatus.aktif,
        phone: '0877-3112-5540',
        joinedAt: now.subtract(const Duration(days: 20)),
      ),
    ];

    _stockHistory = [
      StockHistoryEntry(
        id: 'sh1',
        productName: 'Gula Pasir 1kg',
        qtyAdded: 20,
        unit: 'Kg',
        note: 'Kulakan agen sembako pagi',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      StockHistoryEntry(
        id: 'sh2',
        productName: 'Aqua Botol 1.5L',
        qtyAdded: 24,
        unit: 'Botol',
        note: 'Restok distributor mingguan',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      StockHistoryEntry(
        id: 'sh3',
        productName: 'Indomie Goreng',
        qtyAdded: 40,
        unit: 'Pcs',
        note: 'Tambah 1 dus',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  // Auth & Mode actions
  void loginAs({required UserRole role, String? name, String? username}) {
    _currentRole = role;
    if (name != null) _currentUserName = name;
    if (username != null) _currentUsername = username;
    notifyListeners();
  }

  void setOwnerPassword(String password) {
    _ownerPassword = password;
    _saveState();
    notifyListeners();
  }

  bool verifyCurrentUserPassword(String password) {
    if (isOwner) return password == _ownerPassword;
    final emp = findEmployeeByUsername(_currentUsername);
    return password == (emp?.password ?? 'warungku123');
  }

  bool changePassword({required String oldPassword, required String newPassword}) {
    if (!verifyCurrentUserPassword(oldPassword) || newPassword.length < 4) {
      return false;
    }
    if (isOwner) {
      _ownerPassword = newPassword;
    } else {
      final clean = _currentUsername.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
      _employees = _employees.map((e) {
        final empClean = e.username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
        return empClean == clean ? e.copyWith(password: newPassword) : e;
      }).toList();
    }
    _saveState();
    notifyListeners();
    return true;
  }

  void updateAvatarBase64(String? base64) {
    if (isOwner) {
      _ownerAvatarBase64 = base64;
    } else {
      final clean = _currentUsername.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
      _employees = _employees.map((e) {
        final empClean = e.username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
        if (empClean != clean) return e;
        return base64 == null ? e.copyWith(clearAvatar: true) : e.copyWith(avatarBase64: base64);
      }).toList();
    }
    _saveState();
    notifyListeners();
  }

  Employee? findEmployeeByUsername(String username) {
    final clean = username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
    if (clean.isEmpty) return null;
    for (final emp in _employees) {
      final empClean = emp.username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
      if (empClean == clean) return emp;
    }
    return null;
  }

  int transactionCountForCashier(String cashierName) {
    final clean = cashierName.trim().toLowerCase();
    return _transactions.where((t) => t.cashierName.trim().toLowerCase() == clean).length;
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleOffline() {
    _isOffline = !_isOffline;
    if (_isOffline) _checkoutMethod = PaymentMethod.cash;
    _saveState();
    notifyListeners();
  }

  void setCheckoutMethod(PaymentMethod method) {
    _checkoutMethod = method;
    notifyListeners();
  }

  int _reservedUnitsInCart(Product product) {
    if (product.isManualItem) return 0;
    final packFactor = (product.allowRetail && product.retailPerPack > 0) ? product.retailPerPack : 1;
    int reserved = 0;
    for (final item in _cart.values) {
      if (item.product.id == product.id) {
        reserved += item.isRetail ? item.quantity : item.quantity * packFactor;
      }
    }
    return reserved;
  }

  /// Returns how many additional units (pack or retail) of [product] can be added to cart.
  int availableToAdd(Product product, {required bool isRetail}) {
    if (product.isManualItem) return 9999;
    final live = _products.firstWhere((p) => p.id == product.id, orElse: () => product);
    final total = live.totalRetailUnits;
    final remainingUnits = (total - _reservedUnitsInCart(live)).clamp(0, 999999);
    if (isRetail || !live.allowRetail || live.retailPerPack <= 0) {
      return remainingUnits;
    }
    return remainingUnits ~/ live.retailPerPack;
  }

  // Cart actions
  bool addToCart(Product product, {bool isRetail = false, int qty = 1}) {
    if (qty <= 0) return false;
    final live = product.isManualItem
        ? product
        : _products.firstWhere((p) => p.id == product.id, orElse: () => product);
    final effectiveRetail = isRetail && live.allowRetail;
    final maxAdd = availableToAdd(live, isRetail: effectiveRetail);
    if (qty > maxAdd) return false;

    final key = '${live.id}_${effectiveRetail ? 'ecer' : 'utama'}';
    final existing = _cart[key];
    if (existing != null) {
      _cart[key] = existing.copyWith(quantity: existing.quantity + qty);
    } else {
      _cart[key] = CartItem(product: live, isRetail: effectiveRetail, quantity: qty);
    }
    notifyListeners();
    return true;
  }

  bool addManualCustomToCart({
    required String name,
    required int unitPrice,
    required int qty,
    String unit = 'Pcs',
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty || unitPrice <= 0 || qty <= 0) return false;
    final manualProd = Product(
      id: 'manual_${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      category: 'Manual',
      barcode: '',
      hpp: 0,
      sellPrice: unitPrice,
      unit: unit.trim().isEmpty ? 'Pcs' : unit.trim(),
      stock: 9999,
      isManualItem: true,
    );
    _cart['${manualProd.id}_utama'] = CartItem(product: manualProd, isRetail: false, quantity: qty);
    notifyListeners();
    return true;
  }

  bool updateCartQty(String key, int delta) {
    final existing = _cart[key];
    if (existing == null) return false;
    return setCartQty(key, existing.quantity + delta);
  }

  bool setCartQty(String key, int nextQty) {
    final existing = _cart[key];
    if (existing == null) return false;
    if (nextQty <= 0) {
      _cart.remove(key);
      notifyListeners();
      return true;
    }
    final delta = nextQty - existing.quantity;
    if (delta > 0) {
      final maxAdd = availableToAdd(existing.product, isRetail: existing.isRetail);
      if (delta > maxAdd) return false;
    }
    _cart[key] = existing.copyWith(quantity: nextQty);
    notifyListeners();
    return true;
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  int _nextTransactionNumber() {
    int maxCode = 240064;
    for (final tx in _transactions) {
      final parsed = int.tryParse(tx.code.replaceAll(RegExp(r'[^0-9]'), ''));
      if (parsed != null && parsed > maxCode) {
        maxCode = parsed;
      }
    }
    return maxCode + 1;
  }

  TransactionRecord completeCheckout({required PaymentMethod method, int cashReceived = 0}) {
    if (_cart.isEmpty) {
      throw StateError('Keranjang masih kosong');
    }
    final codeNum = _nextTransactionNumber();
    final total = cartTotal;
    final items = _cart.values
        .map(
          (c) => TransactionItemSnapshot(
            name: c.displayName,
            unit: c.unitLabel,
            qty: c.quantity,
            unitPrice: c.unitPrice,
            unitHpp: c.unitHpp,
          ),
        )
        .toList();

    final tx = TransactionRecord(
      code: '#$codeNum',
      createdAt: DateTime.now(),
      method: method,
      cashierName: _currentUserName,
      items: items,
      cashReceived: method == PaymentMethod.cash ? (cashReceived < total ? total : cashReceived) : total,
      pendingSync: _isOffline,
    );

    // Deduct stock accurately for both whole packs and retail units (skip manual custom items)
    for (final c in _cart.values) {
      if (c.product.isManualItem) continue;
      final idx = _products.indexWhere((p) => p.id == c.product.id);
      if (idx != -1) {
        final cur = _products[idx];
        if (cur.allowRetail && cur.retailPerPack > 0) {
          final deductUnits = c.isRetail ? c.quantity : c.quantity * cur.retailPerPack;
          final remaining = (cur.totalRetailUnits - deductUnits).clamp(0, 9999999);
          _products[idx] = cur.copyWith(
            stock: remaining ~/ cur.retailPerPack,
            retailRemainder: remaining % cur.retailPerPack,
          );
        } else {
          _products[idx] = cur.copyWith(stock: (cur.stock - c.quantity).clamp(0, 999999));
        }
      }
    }

    _transactions = [tx, ..._transactions];
    _cart.clear();
    _saveState();
    notifyListeners();
    return tx;
  }

  void syncOfflineTransactions() {
    _isOffline = false;
    _transactions = _transactions.map((t) => t.copyWith(pendingSync: false)).toList();
    _saveState();
    notifyListeners();
  }

  // Inventory actions
  void saveProduct(Product product) {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      _products[idx] = product;
    } else {
      _products = [product, ..._products];
    }
    _saveState();
    notifyListeners();
  }

  void addStock({required String productId, required int qtyAdded, required String note}) {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1 || qtyAdded <= 0) return;
    final prod = _products[idx];
    _products[idx] = prod.copyWith(stock: prod.stock + qtyAdded);
    _stockHistory = [
      StockHistoryEntry(
        id: 'sh_${DateTime.now().millisecondsSinceEpoch}',
        productName: prod.name,
        qtyAdded: qtyAdded,
        unit: prod.unit,
        note: note.trim().isEmpty ? 'Restok manual' : note.trim(),
        createdAt: DateTime.now(),
      ),
      ..._stockHistory,
    ];
    _saveState();
    notifyListeners();
  }

  bool addCategory(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return false;
    final exists = _categories.any((c) => c.toLowerCase() == clean.toLowerCase());
    if (exists) return false;
    _categories = [..._categories, clean];
    _saveState();
    notifyListeners();
    return true;
  }

  bool renameCategory(int index, String newName) {
    final clean = newName.trim();
    if (clean.isEmpty || index < 0 || index >= _categories.length) return false;
    final exists = _categories.asMap().entries.any(
          (e) => e.key != index && e.value.toLowerCase() == clean.toLowerCase(),
        );
    if (exists) return false;
    final oldName = _categories[index];
    _categories = List.of(_categories)..[index] = clean;
    if (_selectedCategory == oldName) _selectedCategory = clean;
    _products = _products.map((p) => p.category == oldName ? p.copyWith(category: clean) : p).toList();
    _saveState();
    notifyListeners();
    return true;
  }

  bool deleteCategory(int index) {
    if (_categories.length <= 1 || index < 0 || index >= _categories.length) return false;
    final target = _categories[index];
    final hasProducts = _products.any((p) => p.category == target);
    if (hasProducts) return false;
    _categories = List.of(_categories)..removeAt(index);
    if (_selectedCategory == target) _selectedCategory = 'Semua';
    _saveState();
    notifyListeners();
    return true;
  }

  // Employees & Store settings
  void updateEmployeeStatus(String id, AccountStatus status) {
    _employees = _employees.map((e) => e.id == id ? e.copyWith(status: status) : e).toList();
    _saveState();
    notifyListeners();
  }

  void removeEmployee(String id) {
    _employees = _employees.where((e) => e.id != id).toList();
    _saveState();
    notifyListeners();
  }

  void resetEmployeePassword(String id, String newPassword) {
    _employees = _employees.map((e) => e.id == id ? e.copyWith(password: newPassword) : e).toList();
    _saveState();
    notifyListeners();
  }

  void addPendingEmployee({
    required String name,
    required String username,
    String phone = '0812-0000-0000',
    String password = 'warungku123',
  }) {
    final cleanUser = username.trim().replaceFirst(RegExp(r'^@'), '');
    _employees = [
      Employee(
        id: 'e_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        username: '@$cleanUser',
        roleLabel: 'Kasir',
        status: AccountStatus.menunggu,
        phone: phone.trim().isEmpty ? '-' : phone.trim(),
        password: password,
        joinedAt: DateTime.now(),
      ),
      ..._employees,
    ];
    _saveState();
    notifyListeners();
  }

  void addEmployeeDirect({
    required String name,
    required String username,
    String phone = '0812-0000-0000',
    String password = 'warungku123',
  }) {
    final cleanUser = username.trim().replaceFirst(RegExp(r'^@'), '');
    _employees = [
      Employee(
        id: 'e_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        username: '@$cleanUser',
        roleLabel: 'Kasir',
        status: AccountStatus.aktif,
        phone: phone.trim().isEmpty ? '-' : phone.trim(),
        password: password,
        joinedAt: DateTime.now(),
      ),
      ..._employees,
    ];
    _saveState();
    notifyListeners();
  }

  void updateStoreInfo(StoreInfo info) {
    _storeInfo = info;
    _saveState();
    notifyListeners();
  }

  void updateProfile({required String name, required String username}) {
    final cleanUser = username.trim().replaceFirst(RegExp(r'^@'), '');
    final oldClean = _currentUsername.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
    _currentUserName = name.trim();
    _currentUsername = cleanUser;
    if (!isOwner) {
      _employees = _employees.map((e) {
        final empClean = e.username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
        return empClean == oldClean
            ? e.copyWith(name: _currentUserName, username: '@$cleanUser')
            : e;
      }).toList();
      _saveState();
    }
    notifyListeners();
  }

  // Theme & Dark Mode actions
  void setDarkMode(bool dark) {
    _isDark = dark;
    _saveState();
    notifyListeners();
  }

  void applyPreset(String presetId, {bool persist = true}) {
    final preset = AppColors.presets.firstWhere(
      (p) => p.id == presetId,
      orElse: () => AppColors.presets.first,
    );
    _selectedPresetId = preset.id;
    _customPrimary = preset.primary;
    _customDark = preset.dark;
    _customSoft = preset.soft;
    if (persist) _saveState();
    notifyListeners();
  }

  void setCustomColors({Color? primary, Color? dark, Color? soft}) {
    _selectedPresetId = 'custom';
    if (primary != null) _customPrimary = primary;
    if (dark != null) _customDark = dark;
    if (soft != null) _customSoft = soft;
    _saveState();
    notifyListeners();
  }
}
