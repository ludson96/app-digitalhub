import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<({UserModel user, String token})> login(String email, String password);
  Future<({UserModel user, String token})> register(String name, String email, String password);
  Future<UserModel> getMe();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<({UserModel user, String token})> login(String email, String password) async {
    final response = await _dio.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      final token = data['accessToken'] as String;
      return (user: user, token: token);
    } else {
      final message = response.data?['message'] ?? 'Falha ao autenticar';
      throw Exception(message is List ? message.join(', ') : message);
    }
  }

  @override
  Future<({UserModel user, String token})> register(String name, String email, String password) async {
    final response = await _dio.post(
      ApiEndpoints.register,
      data: {'name': name, 'email': email, 'password': password},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      final token = data['accessToken'] as String;
      return (user: user, token: token);
    } else {
      final message = response.data?['message'] ?? 'Falha ao criar conta';
      throw Exception(message is List ? message.join(', ') : message);
    }
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _dio.get(ApiEndpoints.me);

    if (response.statusCode == 200) {
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } else {
      throw Exception('Não foi possível carregar os dados do usuário logado.');
    }
  }
}
