# DigitalHub Mobile — Aplicativo Flutter

Aplicativo mobile oficial da plataforma **DigitalHub**, especializado em venda, checkout multimeios e entrega protegida por download de infoprodutos e ativos digitais (e-books, templates, cursos e códigos).

O aplicativo foi desenvolvido em **Flutter e Dart**, consumindo a API existente do ecossistema Full Stack [DigitalHub Backend NestJS](file:///d:/Code/desafios-tecnicos/Nova%20pasta/teste-tecnico-juntosefaz/apps/api), respeitando integralmente as regras de negócio de infoprodutos, precisão financeira em centavos e a identidade visual original.

---

## 🏛️ Arquitetura e Padrões de Projeto

O projeto adota **Clean Architecture**, **MVVM (Model-View-ViewModel)** e **Repository Pattern** em uma organização **Feature-First**:

```text
lib/
├── core/                       # Núcleo compartilhado da aplicação
│   ├── config/                 # Configurações de ambiente e URLs da API
│   ├── constants/              # Cores, espaçamentos e constantes
│   ├── errors/                 # Failures e Exceptions tipadas
│   ├── network/                # Cliente Dio, interceptor de autenticação JWT e rotas de API
│   ├── router/                 # GoRouter com proteção de rotas e redirects
│   ├── storage/                # Flutter Secure Storage para persistência de tokens
│   ├── theme/                  # Design System fiel ao Tailwind CSS / shadcn/ui original
│   ├── utils/                  # Formatador de centavos/BRL e datas
│   └── widgets/                # Componentes reutilizáveis (botões, inputs, views de estado)
│
├── features/                   # Módulos funcionais (Feature-First)
│   ├── auth/                   # Autenticação (Login, Cadastro, Perfil)
│   ├── catalog/                # Catálogo de produtos, busca, categorias e detalhes
│   ├── cart/                   # Carrinho com validação de produto perpétuo
│   ├── checkout/               # Checkout, geração de PIX, Boleto e Cartão, polling de status
│   ├── orders/                 # Histórico completo de pedidos e quitação
│   ├── downloads/              # Central de downloads protegida com streaming de arquivos
│   └── admin/                  # Dashboard de métricas e cadastro de produtos
│
├── app.dart                    # Configuração global do MaterialApp.router
└── main.dart                   # Ponto de entrada com ProviderScope (Riverpod)
```

### Princípios Arquiteturais Implementados

1. **Domain Layer Isolada**: Nenhuma dependência de Flutter, Dio ou Riverpod na camada de domínio. As entidades e interfaces representam apenas as regras do negócio.
2. **Repository Pattern**: O acesso aos dados é abstraído por contratos de repositórios no domínio e implementado na camada de dados via DataSources.
3. **Injeção de Dependências & Gerenciamento de Estado**: Centralizado via **Riverpod**, utilizando `Provider`, `FutureProvider` e `StateNotifierProvider`.
4. **Precisão Financeira Estrita**: Todos os cálculos e transferências utilizam centavos inteiros (`int`), eliminando arredondamentos imprecisos de ponto flutuante.

---

## ⚡ Tecnologias Utilizadas

| Tecnologia | Finalidade |
|---|---|
| **Flutter 3.38+ / Dart 3.10+** | Framework multiplataforma mobile |
| **Flutter Riverpod 2.6.1** | Gerenciamento de estado previsível e injeção de dependências |
| **Dio 5.7.0** | Cliente HTTP de alta performance com interceptors para JWT |
| **GoRouter 14.8.1** | Roteamento declarativo com Guards de autenticação e papel de usuário |
| **Flutter Secure Storage 9.2.4** | Armazenamento criptografado do token Bearer JWT e credenciais |
| **QR Flutter 4.1.0** | Geração e renderização de QR Code nativo para pagamento via PIX |
| **Path Provider & OpenFilex** | Armazenamento local e abertura de infoprodutos baixados |
| **Lucide Icons Flutter** | Ícones vetoriais modernos compatíveis com o design web |
| **Intl 0.19.0** | Formatação de moeda brasileira (R$) e datas |

---

## 📱 Funcionalidades do Aplicativo

* **Vitrine & Busca Interativa**: Catálogo dinâmico com filtro simultâneo por categorias e pesquisa em tempo real por nome ou descrição.
* **Página de Detalhes do Produto**: Apresentação de benefícios, valor formatado e botão de compra com validações.
* **Carrinho de Compras Perpétuo**: Controle de itens únicos e impedimento de compra de produtos já adquiridos pelo usuário.
* **Checkout Multimeios**:
  * **PIX**: Geração de QR Code dinâmico renderizado na tela e opção de copiar chave.
  * **Boleto Bancário**: Exibição e cópia da linha digitável com compensação bancária.
  * **Cartão de Crédito**: Formulário com validação de titular, número, validade e CVV.
  * **Polling Automático de Confirmação**: Atualização a cada 3 segundos do status do pagamento com redirecionamento automático para a área de downloads.
* **Central de Downloads Segura**: Acesso imediato aos infoprodutos comprados com download autenticado via streaming direto no dispositivo e abertura com um toque.
* **Histórico de Pedidos**: Acompanhamento dos status (`PENDING`, `PAID`, `CANCELLED`, `FAILED`) com atalho para pagamento de compras pendentes.
* **Painel Administrativo**: Área restrita para administradores cadastrarem novos infoprodutos (com conversão de valor em centavos) e acompanharem o volume de catálogo.

---

## 🚀 Como Executar o Projeto

### Pré-requisitos
* Flutter SDK (versão 3.38 ou superior) instalado e configurado no PATH.
* Emulador Android, simulador iOS ou dispositivo físico conectado com depuração USB ativada.
* O backend do DigitalHub em execução na porta `3333`.

### 1. Configurar a URL da API
As configurações de rede estão centralizadas em [lib/core/config/app_config.dart](file:///d:/Code/desafios-tecnicos/Nova%20pasta/app-digitalhub/lib/core/config/app_config.dart):
* **Android Emulator**: utiliza automaticamente `http://10.0.2.2:3333/api`.
* **iOS Simulator / Desktop / Web**: utiliza `http://localhost:3333/api`.
* **Dispositivo Físico**: altere para o IP da sua máquina local na rede (ex: `http://192.168.1.100:3333/api`).

### 2. Instalar as dependências
No diretório `app-digitalhub`:
```bash
flutter pub get
```

### 3. Executar os testes automatizados
```bash
flutter test
```

### 4. Iniciar o aplicativo
```bash
flutter run
```
