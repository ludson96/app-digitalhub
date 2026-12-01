import '../../domain/entities/download_entity.dart';
import '../../domain/repositories/download_repository.dart';
import '../datasources/download_remote_datasource.dart';

class DownloadRepositoryImpl implements DownloadRepository {
  final DownloadRemoteDataSource _remoteDataSource;
  DownloadRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<MyProductAccessEntity>> getMyPurchasedProducts() =>
      _remoteDataSource.getMyPurchasedProducts();

  @override
  Future<String> downloadProductFile({
    required String productId,
    required String fileName,
    void Function(int received, int total)? onProgress,
  }) =>
      _remoteDataSource.downloadProductFile(
        productId: productId,
        fileName: fileName,
        onProgress: onProgress,
      );
}
