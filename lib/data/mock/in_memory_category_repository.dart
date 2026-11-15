import '../../models/category.dart';
import '../repositories/category_repository.dart';
import 'mock_categories.dart';

class InMemoryCategoryRepository implements CategoryRepository {
  final List<Category> _categories = List.from(mockCategories);

  @override
  Future<List<Category>> getCategories() async {
    return List.unmodifiable(_categories);
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
