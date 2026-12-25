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
  });

  final int id;
  final String name;
  final String phone;
  final String role;
  final String? locale;
  final String? borrowerHomeAddress;
  final String paymentInfo;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      role: json['role'],
      locale: json['local'],
      borrowerHomeAddress: json['borrowerHomeAddress'],
      paymentInfo: json['paymentInfo'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
