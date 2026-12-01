import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/digitalhub_logo.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../providers/catalog_providers.dart';

class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final productsAsync = ref.watch(productsListProvider);
    final filterState = ref.watch(catalogFilterProvider);
    final cartState = ref.watch(cartNotifierProvider);
    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const DigitalHubLogo(size: 32, onBlueBackground: true),
        actions: [
          // Botão Carrinho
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
          // Botão Perfil / Menu
          IconButton(
            icon: const Icon(LucideIcons.user),
            onPressed: () => _showUserMenu(context, ref, authState),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productsListProvider);
          ref.invalidate(categoriesProvider);
        },
        child: CustomScrollView(
          slivers: [
            // Banner Principal Azul (Idêntico à identidade da versão Web)
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                      Color(0xFF4338CA),
                    ],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.sparkles, color: Colors.white, size: 12),
                          SizedBox(width: 6),
                          Text(
                            'O MAIOR MARKETPLACE DE PRODUTOS DIGITAIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Acelere sua carreira com recursos digitais de ponta',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'E-books, templates e cursos completos com download imediato.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Barra de Busca
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar infoprodutos, cursos...',
                    prefixIcon: const Icon(LucideIcons.search, size: 20),
                    suffixIcon: filterState.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(LucideIcons.x, size: 18),
                            onPressed: () {
                              ref.read(catalogFilterProvider.notifier).setSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (text) {
                    ref.read(catalogFilterProvider.notifier).setSearchQuery(text);
                  },
                ),
              ),
            ),

            // Filtro por Categorias Horizontal
            SliverToBoxAdapter(
              child: categoriesAsync.when(
                data: (categories) {
                  return SizedBox(
                    height: 48,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          final isSelected = filterState.selectedCategoryId == null;
                          return ChoiceChip(
                            label: const Text('Todos'),
                            selected: isSelected,
                            onSelected: (_) {
                              ref.read(catalogFilterProvider.notifier).setCategory(null);
                            },
                          );
                        }
                        final cat = categories[index - 1];
                        final isSelected = filterState.selectedCategoryId == cat.slug;
                        return ChoiceChip(
                          label: Text(cat.name),
                          selected: isSelected,
                          onSelected: (_) {
                            ref.read(catalogFilterProvider.notifier).setCategory(cat.slug);
                          },
                        );
                      },
                    ),
                  );
                },
                loading: () => const SizedBox(height: 48),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            // Grade de Produtos
            productsAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: StateViews.empty(
                      title: 'Nenhum produto encontrado',
                      subtitle: 'Tente refinar sua busca ou selecione outra categoria.',
                      icon: LucideIcons.searchX,
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = products[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push('/products/${product.slug}'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Imagem do Produto
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    color: Colors.grey.shade100,
                                    child: product.imageUrl.isNotEmpty
                                        ? Image.network(
                                            product.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => const Center(
                                              child: Icon(LucideIcons.fileQuestion, size: 36, color: AppColors.textMuted),
                                            ),
                                          )
                                        : const Center(
                                            child: Icon(LucideIcons.fileCode, size: 36, color: AppColors.textMuted),
                                          ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (product.category != null)
                                        Text(
                                          product.category!.name.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        product.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        CurrencyFormatter.centsToBRL(product.price),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: products.length,
                    ),
                  ),
                );
              },
              loading: () => SliverFillRemaining(
                child: StateViews.loading(message: 'Carregando catálogo...'),
              ),
              error: (err, _) => SliverFillRemaining(
                child: StateViews.error(
                  message: 'Falha ao carregar catálogo: $err',
                  onRetry: () => ref.invalidate(productsListProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUserMenu(BuildContext context, WidgetRef ref, AuthState authState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        if (!authState.isAuthenticated) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Sua Conta DigitalHub',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Faça login para ver seus pedidos e acessar seus downloads.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/login');
                    },
                    child: const Text('Entrar'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.push('/register');
                    },
                    child: const Text('Cadastre-se'),
                  ),
                ],
              ),
            ),
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: AppColors.primary),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(LucideIcons.user, color: AppColors.primary),
                ),
                accountName: Text(authState.user?.name ?? 'Usuário'),
                accountEmail: Text(authState.user?.email ?? ''),
              ),
              ListTile(
                leading: const Icon(LucideIcons.download),
                title: const Text('Meus Downloads'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/my-downloads');
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.receipt),
                title: const Text('Meus Pedidos'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/orders');
                },
              ),
              if (authState.user?.isAdmin == true)
                ListTile(
                  leading: const Icon(LucideIcons.shieldAlert, color: AppColors.primary),
                  title: const Text('Painel Admin'),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/admin');
                  },
                ),
              const Divider(),
              ListTile(
                leading: const Icon(LucideIcons.logOut, color: AppColors.error),
                title: const Text('Sair da Conta', style: TextStyle(color: AppColors.error)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await ref.read(authNotifierProvider.notifier).logout();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
