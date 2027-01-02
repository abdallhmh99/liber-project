import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/services/category_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CategoryService service;

  setUp(() {
    service = CategoryService();
  });

  test('fetches all catalog categories', () async {
    final categories = await service.fetchCategories();

    expect(categories, hasLength(4));
    expect(categories.first.nameAr, isNotEmpty);
  });

  test('fetches a category by id and returns null for an unknown id', () async {
    expect((await service.fetchCategoryById(1))?.id, 1);
    expect(await service.fetchCategoryById(-1), isNull);
  });
}
