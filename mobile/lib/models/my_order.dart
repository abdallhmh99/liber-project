import 'package:mobile/models/my_order_item.dart';

class MyOrder {
  final int id;
  final int userId;
  final String borrowerHomeAddress;
  final String paymentInfo;
  final String status;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<MyOrderItem> items;

  const MyOrder({
    required this.id,
    required this.userId,
    required this.borrowerHomeAddress,
    required this.paymentInfo,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    this.updatedAt,
    required this.items,
  });

  factory MyOrder.fromJson(Map<String, dynamic> json) {
    return MyOrder(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      borrowerHomeAddress: json['borrower_home_address'] as String,
      paymentInfo: json['payment_info'] as String,
      status: json['status'] as String,
      paymentStatus: json['payment_status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      items: (json['items'] as List)
          .map((item) => MyOrderItem.fromJson(
        item as Map<String, dynamic>,
      ))
          .toList(),
    );
  }

  MyOrder copyWith({
    String? status,
    DateTime? updatedAt,
  }) {
    return MyOrder(
      id: id,
      userId: userId,
      borrowerHomeAddress: borrowerHomeAddress,
      paymentInfo: paymentInfo,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items,
    );
  }
}