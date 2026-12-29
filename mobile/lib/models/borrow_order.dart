import 'package:intl/intl.dart';
import 'package:mobile/models/borrow_order_item.dart';

class BorrowOrder {
  final int id;
  final int userId;
  final String borrowerHomeAddress;
  final String paymentInfo;
  final String status;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<BorrowOrderItem> items;

  const BorrowOrder({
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

  factory BorrowOrder.fromJson(Map<String, dynamic> json) {
    return BorrowOrder(
      id: json['id'],
      userId: json['user_id'],
      borrowerHomeAddress: json['borrower_home_address'],
      paymentInfo: json['payment_info'],
      status: json['status'],
      paymentStatus: json['payment_status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at']),
      items: (json['items'] as List)
          .map((item) => BorrowOrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'borrower_home_address': borrowerHomeAddress,
      'payment_info': paymentInfo,
      'status': status,
      'payment_status': paymentStatus,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'items': items
          .map(
            (item) => {
              'book_id': item.bookId,
              'quantity': item.quantity,
              'return_date': DateFormat('yyyy-MM-dd').format(item.returnDate),
            },
          )
          .toList(),
    };
  }
}

/*        
BorrowOrder
├── id
├── status
├── paymentStatus
└── items
    ├── BorrowOrderItem
    │   └── Book
    └── BorrowOrderItem
        └── Book
*/
