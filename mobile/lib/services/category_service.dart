import 'package:mobile/config/api_config.dart';
import 'package:mobile/models/category.dart';
import 'package:mobile/services/local_json.dart';

class CategoryService {
  List<Category> categories = [];

  Future<List<Category>> fetchCategories() async {
    final data = await LocalJson.readList(ApiConfig.categories);

    categories = data
        .map(
          (category) =>
              Category.fromJson(category as Map<String, dynamic>),
        )
        .toList();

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