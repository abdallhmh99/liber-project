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

  factory BorrowOrderItem.fromJson(Map<String, dynamic> json) {
    final raw = json['return_date'];
    if (raw is! String || raw.length != 10) {
      throw const FormatException('Expected return_date as yyyy-MM-dd.');
    }
    final date = DateTime.parse(raw);
    if (date.toIso8601String().split('T').first != raw) {
      throw const FormatException('Invalid return_date.');
    }
    return BorrowOrderItem(
      id: json['id'],
      borrowOrderId: json['borrow_order_id'],
      bookId: json['book_id'],
      quantity: json['quantity'],
      returnDate: date,
      book: Book.fromJson(json['book'] as Map<String, dynamic>),
    );
  }
}
