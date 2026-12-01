import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/catalog_providers.dart';

class ProductDetailPage extends ConsumerWidget {
  final String slug;

  const ProductDetailPage({super.key, required this.slug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(slug));
    final cartState = ref.watch(cartNotifierProvider);
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Produto'),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(LucideIcons.shoppingCart),
                onPressed: () {
                  if (authState.isAuthenticated) {
                    context.push('/cart');
                  } else {
                    context.push('/login');
                  }
                },
              ),
              if ((cartState.cart?.itemCount ?? 0) > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFBBF24),
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${cartState.cart!.itemCount}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: productAsync.when(
        data: (product) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner / Imagem
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: product.imageUrl.isNotEmpty
                      ? Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(LucideIcons.fileQuestion, size: 48, color: AppColors.textMuted),
                          ),
                        )
                      : const Center(
                          child: Icon(LucideIcons.fileCode, size: 48, color: AppColors.textMuted),
                        ),
                ),
                const SizedBox(height: 20),

                // Categoria e Preço
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (product.category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.category!.name,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Text(
                      CurrencyFormatter.centsToBRL(product.price),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Título
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),

                // Benefícios do DigitalHub
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: const [
                      _BenefitItem(
                        icon: LucideIcons.checkCircle2,
                        title: 'Acesso Vitalício',
                        subtitle: 'Produto perpétuo para sempre em sua conta',
                      ),
                      SizedBox(height: 10),
                      _BenefitItem(
                        icon: LucideIcons.downloadCloud,
                        title: 'Download Imediato',
                        subtitle: 'Arquivo disponível assim que o pagamento compensar',
                      ),
                      SizedBox(height: 10),
                      _BenefitItem(
                        icon: LucideIcons.shieldCheck,
                        title: 'Entrega Protegida',
                        subtitle: 'Download autenticado e seguro direto da plataforma',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Descrição
                const Text(
                  'Sobre este produto',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
        loading: () => StateViews.loading(message: 'Carregando detalhes...'),
        error: (err, _) => StateViews.error(
          message: 'Falha ao carregar produto: $err',
          onRetry: () => ref.invalidate(productDetailProvider(slug)),
        ),
      ),
      bottomNavigationBar: productAsync.whenOrNull(
        data: (product) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: const Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: AppButton(
              text: 'Adicionar ao Carrinho',
              icon: LucideIcons.shoppingBag,
              isLoading: cartState.isLoading,
              onPressed: () async {
                if (!authState.isAuthenticated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Faça login para adicionar ao carrinho.')),
                  );
                  context.push('/login');
                  return;
                }

                final success = await ref
                    .read(cartNotifierProvider.notifier)
                    .addToCart(product.id);

                if (context.mounted) {
                  if (success) {
                    final router = GoRouter.of(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} adicionado ao carrinho!'),
                        action: SnackBarAction(
                          label: 'Ver Carrinho',
                          onPressed: () => router.push('/cart'),
                        ),
                      ),
                    );
                  } else if (cartState.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(cartState.errorMessage!),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _BenefitItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
