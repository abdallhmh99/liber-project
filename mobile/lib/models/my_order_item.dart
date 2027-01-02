import 'package:mobile/models/book.dart';

class MyOrderItem {
  final int id;
  final int borrowOrderId;
  final int bookId;
  final int quantity;
  final DateTime returnDate;
  final Book book;

  const MyOrderItem({
    required this.id,
    required this.borrowOrderId,
    required this.bookId,
    required this.quantity,
    required this.returnDate,
    required this.book,
  });

  factory MyOrderItem.fromJson(Map<String, dynamic> json) {
    final rawDate = json['return_date'];

    if (rawDate is! String || rawDate.length != 10) {
      throw const FormatException('Invalid return date');
    }

    final parsedDate = DateTime.parse(rawDate);

    if (parsedDate.toIso8601String().substring(0, 10) != rawDate) {
      throw const FormatException('Invalid return date');
    }

    return MyOrderItem(
      id: json['id'] as int,
      borrowOrderId: json['borrow_order_id'] as int,
      bookId: json['book_id'] as int,
      quantity: json['quantity'] as int,
      returnDate: parsedDate,
      book: Book.fromJson(json['book'] as Map<String, dynamic>),
    );
  }
}