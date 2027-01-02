import 'package:mobile/models/book.dart';
import 'package:mobile/models/category.dart';
import 'package:mobile/services/book_service.dart';

class CategoryService {
  List<Category> categories = [];

  Future<List<Category>> fetchCategories({List<Book>? books}) async {
    final catalog = books ?? await BookService().fetchBooks();
    final categoriesById = <int, Category>{
      for (final book in catalog) book.category.id: book.category,
    };

    categories = categoriesById.values.toList();

    return categories;
  }

  Future<Category?> fetchCategoryById(int id) async {
    if (categories.isEmpty) {
      await fetchCategories();
    }

    for (final category in categories) {
      if (category.id == id) {
        return category;
      }
    }

    return null;
  }
}
