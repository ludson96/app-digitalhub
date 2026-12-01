import '../entities/download_entity.dart';
import '../repositories/download_repository.dart';

class GetMyProductsUseCase {
  final DownloadRepository _repository;
  GetMyProductsUseCase(this._repository);

  Future<List<MyProductAccessEntity>> call() => _repository.getMyPurchasedProducts();
}

class DownloadFileUseCase {
  final DownloadRepository _repository;
  DownloadFileUseCase(this._repository);

  Future<String> call({
    required String productId,
    required String fileName,
    void Function(int received, int total)? onProgress,
  }) {
    return _repository.downloadProductFile(
      productId: productId,
      fileName: fileName,
      onProgress: onProgress,
    );
  }
}
