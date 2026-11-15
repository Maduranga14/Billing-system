import '../../models/app_user.dart';
import '../repositories/user_repository.dart';
import 'mock_users.dart';

class InMemoryUserRepository implements UserRepository {
  final List<AppUser> _users = List.from(mockUsers);
  AppUser _currentUser = mockUsers.first;

  @override
  Future<List<AppUser>> getUsers() async {
    return List.unmodifiable(_users);
  }

  @override
  Future<AppUser?> getUserById(String id) async {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<void> setCurrentUser(AppUser user) async {
    _currentUser = user;
  }
}
