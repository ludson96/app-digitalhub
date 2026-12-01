import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/download_remote_datasource.dart';
import '../../data/repositories/download_repository_impl.dart';
import '../../domain/entities/download_entity.dart';
import '../../domain/repositories/download_repository.dart';
import '../../domain/usecases/download_usecases.dart';

final downloadRemoteDataSourceProvider = Provider<DownloadRemoteDataSource>((ref) {
  return DownloadRemoteDataSourceImpl(ref.watch(dioProvider));
});

final downloadRepositoryProvider = Provider<DownloadRepository>((ref) {
  return DownloadRepositoryImpl(ref.watch(downloadRemoteDataSourceProvider));
});

final getMyProductsUseCaseProvider = Provider<GetMyProductsUseCase>((ref) {
  return GetMyProductsUseCase(ref.watch(downloadRepositoryProvider));
});

final downloadFileUseCaseProvider = Provider<DownloadFileUseCase>((ref) {
  return DownloadFileUseCase(ref.watch(downloadRepositoryProvider));
});

final myDownloadsListProvider = FutureProvider<List<MyProductAccessEntity>>((ref) async {
  return ref.watch(getMyProductsUseCaseProvider)();
});
