import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_providers.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  final String orderId;

  const CheckoutPage({super.key, required this.orderId});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  String _selectedMethod = 'PIX'; // 'PIX' | 'BOLETO' | 'CREDIT_CARD'
  bool _isProcessing = false;
  PaymentInitiationResult? _paymentResult;
  Timer? _statusPollingTimer;
  String? _paymentStatus;

  // Campos para Cartão de Crédito
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();

  @override
  void dispose() {
    _statusPollingTimer?.cancel();
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    super.dispose();
  }

  void _startStatusPolling(String paymentId) {
    _statusPollingTimer?.cancel();
    _statusPollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      try {
        final status = await ref.read(getPaymentStatusUseCaseProvider)(paymentId);
        if (mounted) {
          setState(() {
            _paymentStatus = status;
          });
          if (status == 'APPROVED' || status == 'PAID') {
            timer.cancel();
            _showSuccessDialog();
          }
        }
      } catch (_) {}
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(LucideIcons.checkCircle2, color: AppColors.success, size: 54),
        title: const Text('Pagamento Aprovado!'),
        content: const Text(
          'Seu pagamento foi confirmado com sucesso. O download do seu infoproduto já está liberado!',
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/my-downloads');
            },
            child: const Text('Acessar Meus Downloads'),
          ),
        ],
      ),
    );
  }

  void _handlePay() async {
    setState(() => _isProcessing = true);
    try {
      Map<String, dynamic>? cardData;
      if (_selectedMethod == 'CREDIT_CARD') {
        final rawNumber = _cardNumberController.text.replaceAll(' ', '');
        final last4 = rawNumber.length >= 4
            ? rawNumber.substring(rawNumber.length - 4)
            : rawNumber;
        cardData = {
          'holderName': _cardHolderController.text,
          'numberLast4': last4,
        };
      }

      final result = await ref.read(initiatePaymentUseCaseProvider)(
        orderId: widget.orderId,
        method: _selectedMethod,
        cardData: cardData,
      );

      setState(() {
        _paymentResult = result;
        _paymentStatus = result.status;
      });

      if (result.status == 'APPROVED' || result.status == 'PAID') {
        _showSuccessDialog();
      } else {
        _startStatusPolling(widget.orderId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao processar pagamento: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailsProvider(widget.orderId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagamento Seguro'),
      ),
      body: orderAsync.when(
        data: (order) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Resumo do Pedido
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resumo do Pedido',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ...order.items.map((it) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      it.productName,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.centsToBRL(it.subtotal),
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                  ),
                                ],
                              ),
                            )),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              CurrencyFormatter.centsToBRL(order.totalAmount),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Se o pagamento já foi iniciado
                if (_paymentResult != null) ...[
                  _buildPaymentResultView(_paymentResult!),
                ] else ...[
                  // Seleção de Método de Pagamento
                  const Text(
                    'Forma de Pagamento',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildMethodOption('PIX', 'PIX', LucideIcons.qrCode),
                      const SizedBox(width: 8),
                      _buildMethodOption('BOLETO', 'Boleto', LucideIcons.barcode),
                      const SizedBox(width: 8),
                      _buildMethodOption('CREDIT_CARD', 'Cartão', LucideIcons.creditCard),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Conteúdo do Método Selecionado
                  if (_selectedMethod == 'PIX') ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.infoLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(LucideIcons.zap, color: AppColors.info, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Aprovação imediata com chave ou QR Code dinâmico.',
                              style: TextStyle(color: AppColors.info, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_selectedMethod == 'BOLETO') ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warningLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(LucideIcons.fileText, color: AppColors.warning, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Geração de linha digitável com compensação em até 1 dia útil.',
                              style: TextStyle(color: AppColors.warning, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_selectedMethod == 'CREDIT_CARD') ...[
                    AppTextField(
                      controller: _cardNumberController,
                      label: 'Número do Cartão',
                      hint: '0000 0000 0000 0000',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _cardHolderController,
                      label: 'Nome Impresso no Cartão',
                      hint: 'Ex: JOAO SILVA',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _cardExpiryController,
                            label: 'Validade',
                            hint: 'MM/AA',
                            keyboardType: TextInputType.datetime,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _cardCvvController,
                            label: 'CVV',
                            hint: '123',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 28),
                  AppButton(
                    text: _selectedMethod == 'PIX'
                        ? 'Gerar QR Code PIX'
                        : _selectedMethod == 'BOLETO'
                            ? 'Gerar Boleto Bancário'
                            : 'Pagar com Cartão',
                    isLoading: _isProcessing,
                    onPressed: _handlePay,
                  ),
                ],
              ],
            ),
          );
        },
        loading: () => StateViews.loading(message: 'Carregando detalhes do pedido...'),
        error: (err, _) => StateViews.error(message: 'Falha ao obter pedido: $err'),
      ),
    );
  }

  Widget _buildMethodOption(String id, String label, IconData icon) {
    final isSelected = _selectedMethod == id;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = id),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentResultView(PaymentInitiationResult result) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                ),
                const SizedBox(width: 8),
                Text(
                  'Aguardando Pagamento (${_paymentStatus ?? 'PENDING'})',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // PIX QR Code
            if (result.method == 'PIX' && (result.pixQrCode != null || result.pixKey != null)) ...[
              if (result.pixQrCode != null && result.pixQrCode!.isNotEmpty)
                Center(
                  child: QrImageView(
                    data: result.pixQrCode!,
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                ),
              const SizedBox(height: 16),
              if (result.pixKey != null && result.pixKey!.isNotEmpty) ...[
                const Text(
                  'Ou copie a chave abaixo:',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          result.pixKey!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.copy, size: 18),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: result.pixKey!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Chave PIX copiada!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],

            // Boleto Linha Digitável
            if (result.method == 'BOLETO' && result.boletoBarcode != null) ...[
              const Icon(LucideIcons.barcode, size: 64, color: AppColors.textPrimary),
              const SizedBox(height: 12),
              const Text(
                'Linha Digitável do Boleto:',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        result.boletoBarcode!,
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: result.boletoBarcode!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Código de barras copiado!')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
            if (result.externalId.isNotEmpty) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Simular Aprovação (Sandbox)',
                  icon: LucideIcons.checkCircle2,
                  backgroundColor: AppColors.success,
                  isLoading: _isProcessing,
                  onPressed: () async {
                    setState(() => _isProcessing = true);
                    try {
                      await ref.read(simulatePaymentUseCaseProvider)(result.externalId);
                      _statusPollingTimer?.cancel();
                      if (mounted) {
                        setState(() {
                          _paymentStatus = 'APPROVED';
                          _isProcessing = false;
                        });
                        _showSuccessDialog();
                      }
                    } catch (e) {
                      if (mounted) {
                        setState(() => _isProcessing = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Erro ao simular aprovação: $e'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
