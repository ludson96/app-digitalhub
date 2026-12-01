class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ServerException extends AppException {
  const ServerException(super.message, [super.statusCode]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([String message = 'Sessão expirada. Faça login novamente.']) : super(message, 401);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Sem conexão com a API.']);
}
