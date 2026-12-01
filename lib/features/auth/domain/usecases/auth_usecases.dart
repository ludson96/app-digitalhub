import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;
  LoginUseCase(this._repository);

  Future<({UserEntity user, String token})> call(String email, String password) {
    if (email.trim().isEmpty || password.isEmpty) {
      throw Exception('E-mail e senha são obrigatórios.');
    }
    return _repository.login(email.trim(), password);
  }
}

class RegisterUseCase {
  final AuthRepository _repository;
  RegisterUseCase(this._repository);

  Future<({UserEntity user, String token})> call(String name, String email, String password) {
    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      throw Exception('Todos os campos são obrigatórios.');
    }
    if (password.length < 6) {
      throw Exception('A senha deve ter no mínimo 6 caracteres.');
    }
    return _repository.register(name.trim(), email.trim(), password);
  }
}

class GetCurrentUserUseCase {
  final AuthRepository _repository;
  GetCurrentUserUseCase(this._repository);

  Future<UserEntity> call() => _repository.getMe();
}

class LogoutUseCase {
  final AuthRepository _repository;
  LogoutUseCase(this._repository);

  Future<void> call() => _repository.logout();
}
