enum UserRole { pemilik, pegawai }

enum AccountStatus { aktif, menunggu, nonaktif }

class Employee {
  final String id;
  final String name;
  final String username;
  final String roleLabel;
  final AccountStatus status;
  final String phone;
  final String password;
  final String? avatarBase64;
  final DateTime? joinedAt;

  const Employee({
    required this.id,
    required this.name,
    required this.username,
    required this.roleLabel,
    required this.status,
    required this.phone,
    this.password = 'warungku123',
    this.avatarBase64,
    this.joinedAt,
  });

  Employee copyWith({
    AccountStatus? status,
    String? roleLabel,
    String? name,
    String? username,
    String? phone,
    String? password,
    String? avatarBase64,
    bool clearAvatar = false,
  }) =>
      Employee(
        id: id,
        name: name ?? this.name,
        username: username ?? this.username,
        roleLabel: roleLabel ?? this.roleLabel,
        status: status ?? this.status,
        phone: phone ?? this.phone,
        password: password ?? this.password,
        avatarBase64: clearAvatar ? null : (avatarBase64 ?? this.avatarBase64),
        joinedAt: joinedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'roleLabel': roleLabel,
        'status': status.name,
        'phone': phone,
        'password': password,
        'avatarBase64': avatarBase64,
        'joinedAt': joinedAt?.toIso8601String(),
      };

  factory Employee.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'menunggu';
    final status = AccountStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => AccountStatus.menunggu,
    );
    return Employee(
      id: json['id'] as String,
      name: json['name'] as String,
      username: json['username'] as String,
      roleLabel: json['roleLabel'] as String? ?? 'Kasir',
      status: status,
      phone: json['phone'] as String? ?? '-',
      password: json['password'] as String? ?? 'warungku123',
      avatarBase64: json['avatarBase64'] as String?,
      joinedAt: json['joinedAt'] != null ? DateTime.tryParse(json['joinedAt'] as String) : null,
    );
  }
}

class StoreInfo {
  final String name;
  final String address;
  final String phone;
  final String qrisMerchantId;
  final String receiptFooter;

  const StoreInfo({
    required this.name,
    required this.address,
    required this.phone,
    required this.qrisMerchantId,
    required this.receiptFooter,
  });

  StoreInfo copyWith({
    String? name,
    String? address,
    String? phone,
    String? qrisMerchantId,
    String? receiptFooter,
  }) =>
      StoreInfo(
        name: name ?? this.name,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        qrisMerchantId: qrisMerchantId ?? this.qrisMerchantId,
        receiptFooter: receiptFooter ?? this.receiptFooter,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'phone': phone,
        'qrisMerchantId': qrisMerchantId,
        'receiptFooter': receiptFooter,
      };

  factory StoreInfo.fromJson(Map<String, dynamic> json) => StoreInfo(
        name: json['name'] as String? ?? 'Warung Berkah',
        address: json['address'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        qrisMerchantId: json['qrisMerchantId'] as String? ?? '',
        receiptFooter: json['receiptFooter'] as String? ?? 'Terima kasih telah berbelanja!',
      );
}
