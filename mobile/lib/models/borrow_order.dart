import 'package:mobile/models/borrow_order_item.dart';

class BorrowOrder {
  final int id;
  final int userId;
  final String borrowerHomeAddress;
  final String paymentInfo;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<BorrowOrderItem> items;

  const BorrowOrder({
    required this.id,
    required this.userId,
    required this.borrowerHomeAddress,
    required this.paymentInfo,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
  });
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
