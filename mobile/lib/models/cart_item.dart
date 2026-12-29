import 'package:intl/intl.dart';
import 'package:mobile/models/book.dart';

class CartItem {
  final Book book;
  final int quantity;
  DateTime returnDate;

  CartItem({required this.book, required this.quantity, DateTime? returnDate})
    : returnDate = returnDate ?? DateTime.now().add(const Duration(days: 7));

  void protection() {
    if (quantity > book.quantity || quantity <= 0) {
      throw Exception('quantity of ${book.id} / ${book.title} not enough');
    }
    final now = DateTime.now();
    if (returnDate.isBefore(now)) {
      throw Exception('date is invalid');
    }
  }

  Map<String, dynamic> toJson() {
    protection();

    return {
      'book_id': book.id,
      'quantity': quantity,
      'return_date': DateFormat('yyyy-MM-dd').format(returnDate),
    };
  }
}
