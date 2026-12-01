import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/download_model.dart';

abstract class DownloadRemoteDataSource {
  Future<List<MyProductAccessModel>> getMyPurchasedProducts();
  Future<String> downloadProductFile({
    required String productId,
    required String fileName,
    void Function(int received, int total)? onProgress,
  });
}

class DownloadRemoteDataSourceImpl implements DownloadRemoteDataSource {
  final Dio _dio;
  DownloadRemoteDataSourceImpl(this._dio);

  @override
  Future<List<MyProductAccessModel>> getMyPurchasedProducts() async {
    final response = await _dio.get(ApiEndpoints.myDownloads);
    if (response.statusCode == 200) {
      final List list = response.data is List ? response.data : (response.data['items'] ?? []);
      return list.map((item) => MyProductAccessModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Falha ao obter lista de produtos comprados');
  }

  @override
  Future<String> downloadProductFile({
    required String productId,
    required String fileName,
    void Function(int received, int total)? onProgress,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final savePath = '${dir.path}/$fileName';

    final response = await _dio.download(
      ApiEndpoints.downloadProduct(productId),
      savePath,
      onReceiveProgress: onProgress,
    );

    if (response.statusCode == 200) {
      return savePath;
    }
    throw Exception('Falha ao baixar o arquivo');
  }
}
