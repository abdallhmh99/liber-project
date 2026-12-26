class User {
  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.locale,
    required this.borrowerHomeAddress,
    required this.paymentInfo,
    required this.createdAt,
    required this.updatedAt,
    required this.emailAddress,
  });

  final int id;
  final String name;
  final String phone;
  final String? emailAddress;
  final String role;
  final String? locale;
  final String? borrowerHomeAddress;
  final String paymentInfo;
  final DateTime createdAt;
  final DateTime? updatedAt;


  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      emailAddress: json['email_address'] as String?,
      role: json['role'],
      locale: json['locale'],
      borrowerHomeAddress: json['borrower_home_address'],
      paymentInfo: json['payment_info'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email_address': emailAddress,
      'role': role,
      'locale': locale,
      'borrower_home_address': borrowerHomeAddress,
      'payment_info': paymentInfo,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
