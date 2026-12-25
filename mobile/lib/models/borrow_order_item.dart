import 'package:mobile/models/book.dart';

class BorrowOrderItem {
  final int id;
  final int borrowOrderId;
  final int bookId;
  final int quantity;
  DateTime returnDate;
  final Book book;

  BorrowOrderItem({
    required this.id,
    required this.borrowOrderId,
    required this.bookId,
    required this.quantity,
    required this.book,
    DateTime? returnDate,
  }) : returnDate = returnDate ?? DateTime.now().add(const Duration(days: 7));
}
