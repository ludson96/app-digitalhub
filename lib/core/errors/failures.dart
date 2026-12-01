abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Falha na conexão com a internet. Verifique sua rede.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Falha ao acessar armazenamento local.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
