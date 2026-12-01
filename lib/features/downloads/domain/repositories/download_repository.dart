import '../entities/download_entity.dart';

abstract class DownloadRepository {
  Future<List<MyProductAccessEntity>> getMyPurchasedProducts();
  Future<String> downloadProductFile({
    required String productId,
    required String fileName,
    void Function(int received, int total)? onProgress,
  });
}
