import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_filex/open_filex.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/download_providers.dart';

class MyDownloadsPage extends ConsumerStatefulWidget {
  const MyDownloadsPage({super.key});

  @override
  ConsumerState<MyDownloadsPage> createState() => _MyDownloadsPageState();
}

class _MyDownloadsPageState extends ConsumerState<MyDownloadsPage> {
  final Map<String, double> _downloadProgress = {};
  final Map<String, String> _downloadedFilePaths = {};

  Future<void> _handleDownload(String productId, String productName) async {
    final sanitizedName = '${productName.replaceAll(RegExp(r'[^\w\s-]'), '')}.zip';
    setState(() {
      _downloadProgress[productId] = 0.05;
    });

    try {
      final path = await ref.read(downloadFileUseCaseProvider)(
        productId: productId,
        fileName: sanitizedName,
        onProgress: (received, total) {
          if (total > 0 && mounted) {
            setState(() {
              _downloadProgress[productId] = received / total;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _downloadProgress.remove(productId);
          _downloadedFilePaths[productId] = path;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download concluído: $sanitizedName'),
            action: SnackBarAction(
              label: 'Abrir',
              onPressed: () => OpenFilex.open(path),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _downloadProgress.remove(productId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro no download: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final downloadsAsync = ref.watch(myDownloadsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Downloads'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myDownloadsListProvider),
        child: downloadsAsync.when(
          data: (accessList) {
            if (accessList.isEmpty) {
              return StateViews.empty(
                title: 'Nenhum infoproduto disponível',
                subtitle: 'Seus produtos adquiridos com pagamento aprovado aparecerão aqui para download.',
                icon: LucideIcons.downloadCloud,
                action: ElevatedButton(
                  onPressed: () => context.go('/catalog'),
                  child: const Text('Comprar Infoprodutos'),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: accessList.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final access = accessList[index];
                final product = access.product;
                final isDownloading = _downloadProgress.containsKey(access.productId);
                final downloadedPath = _downloadedFilePaths[access.productId];

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(LucideIcons.fileArchive, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product?.name ?? 'Produto Digital',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Acesso Vitalício Garantido',
                                    style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (isDownloading) ...[
                          LinearProgressIndicator(
                            value: _downloadProgress[access.productId],
                            color: AppColors.primary,
                            backgroundColor: Colors.grey.shade200,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Baixando... ${((_downloadProgress[access.productId] ?? 0) * 100).toInt()}%',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ] else if (downloadedPath != null) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => OpenFilex.open(downloadedPath),
                              icon: const Icon(LucideIcons.folderOpen, size: 18),
                              label: const Text('Abrir Arquivo'),
                            ),
                          ),
                        ] else ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _handleDownload(
                                access.productId,
                                product?.name ?? 'produto_${access.productId}',
                              ),
                              icon: const Icon(LucideIcons.download, size: 18),
                              label: const Text('Baixar Infoproduto'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
          loading: () => StateViews.loading(message: 'Carregando seus produtos...'),
          error: (err, _) => StateViews.error(
            message: 'Falha ao obter produtos: $err',
            onRetry: () => ref.invalidate(myDownloadsListProvider),
          ),
        ),
      ),
    );
  }
}
