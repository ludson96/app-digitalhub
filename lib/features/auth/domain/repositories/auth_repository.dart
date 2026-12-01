import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<({UserEntity user, String token})> login(String email, String password);
  Future<({UserEntity user, String token})> register(String name, String email, String password);
  Future<UserEntity> getMe();
  Future<void> logout();
  Future<String?> getSavedToken();
}
