import 'dart:convert';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _storageService;

  AuthRepositoryImpl(this._remoteDataSource, this._storageService);

  @override
  Future<({UserEntity user, String token})> login(String email, String password) async {
    final result = await _remoteDataSource.login(email, password);
    await _storageService.saveToken(result.token);
    await _storageService.saveUserData(jsonEncode(result.user.toJson()));
    return result;
  }

  @override
  Future<({UserEntity user, String token})> register(String name, String email, String password) async {
    final result = await _remoteDataSource.register(name, email, password);
    await _storageService.saveToken(result.token);
    await _storageService.saveUserData(jsonEncode(result.user.toJson()));
    return result;
  }

  @override
  Future<UserEntity> getMe() async {
    final user = await _remoteDataSource.getMe();
    await _storageService.saveUserData(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> logout() async {
    await _storageService.clearAll();
  }

  @override
  Future<String?> getSavedToken() async {
    return await _storageService.getToken();
  }
}
