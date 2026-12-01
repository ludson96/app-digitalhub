import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';

class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  final _fileKeyController = TextEditingController();
  String? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _fileKeyController.dispose();
    super.dispose();
  }

  void _handleCreateProduct() async {
    if ((_formKey.currentState?.validate() ?? false) && _selectedCategoryId != null) {
      setState(() => _isLoading = true);
      try {
        final priceInCents = CurrencyFormatter.brlToCents(_priceController.text);

        await ref.read(createProductUseCaseProvider)(
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          price: priceInCents,
          imageUrl: _imageController.text.trim(),
          categoryId: _selectedCategoryId!,
          fileKey: _fileKeyController.text.trim().isNotEmpty
              ? _fileKeyController.text.trim()
              : 'default-product.zip',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produto cadastrado com sucesso!'),
              backgroundColor: AppColors.success,
            ),
          );
          _nameController.clear();
          _descController.clear();
          _priceController.clear();
          _imageController.clear();
          _fileKeyController.clear();
          ref.invalidate(productsListProvider);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao criar produto: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else if (_selectedCategoryId == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma categoria')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel Administrativo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indicadores Rápidos
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(LucideIcons.package, color: AppColors.primary),
                          const SizedBox(height: 8),
                          productsAsync.when(
                            data: (items) => Text(
                              '${items.length}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            loading: () => const Text('...'),
                            error: (_, _) => const Text('0'),
                          ),
                          const Text('Produtos', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(LucideIcons.tags, color: AppColors.primary),
                          const SizedBox(height: 8),
                          categoriesAsync.when(
                            data: (items) => Text(
                              '${items.length}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            loading: () => const Text('...'),
                            error: (_, _) => const Text('0'),
                          ),
                          const Text('Categorias', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Formulário de Cadastro de Novo Produto
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Cadastrar Novo Infoproduto',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _nameController,
                        label: 'Nome do Produto',
                        hint: 'Ex: Curso Completo de Flutter',
                        validator: (v) => v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _descController,
                        label: 'Descrição Detalhada',
                        hint: 'Descreva os benefícios e o conteúdo',
                        validator: (v) => v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _priceController,
                        label: 'Preço em Reais (ex: 49,90)',
                        hint: '49,90',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _imageController,
                        label: 'URL da Imagem de Capa',
                        hint: 'https://...',
                        validator: (v) => v == null || v.trim().isEmpty ? 'Campo obrigatório' : null,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _fileKeyController,
                        label: 'Identificador do Arquivo (fileKey)',
                        hint: 'ex: flutter-course.zip',
                      ),
                      const SizedBox(height: 14),
                      // Dropdown Categorias
                      const Text(
                        'Categoria',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 6),
                      categoriesAsync.when(
                        data: (cats) {
                          return DropdownButtonFormField<String>(
                            initialValue: _selectedCategoryId,
                            items: cats
                                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                                .toList(),
                            onChanged: (val) => setState(() => _selectedCategoryId = val),
                            decoration: const InputDecoration(
                              hintText: 'Selecione uma categoria',
                            ),
                          );
                        },
                        loading: () => const Text('Carregando categorias...'),
                        error: (_, _) => const Text('Erro ao carregar categorias'),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        text: 'Salvar Infoproduto',
                        icon: LucideIcons.plusCircle,
                        isLoading: _isLoading,
                        onPressed: _handleCreateProduct,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
