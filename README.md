# 🛍️ DigitalHub — App Mobile & Web

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B.svg?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.10.7-0175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.6.1-00A8E8.svg?style=for-the-badge&logo=riverpod&logoColor=white)](https://riverpod.dev/)
[![Dio](https://img.shields.io/badge/Dio-5.7.0-FF6F00.svg?style=for-the-badge)](https://pub.dev/packages/dio)
[![GoRouter](https://img.shields.io/badge/GoRouter-14.6.2-4CAF50.svg?style=for-the-badge)](https://pub.dev/packages/go_router)

> 🇧🇷 **Português** | 🇺🇸 [**English Version**](README.en.md)

Aplicativo multiplataforma (Mobile e Web) desenvolvido em **Flutter** para a plataforma **DigitalHub**, um e-commerce focado na venda, pagamento via PIX e entrega digital imediata de infoprodutos.

## 📌 Navegação Rápida

- [📝 Sobre o Projeto](#-sobre-o-projeto)
- [🖼️ Preview](#️-preview)
- [🌐 Deploy da Aplicação / Demonstração Online](#-deploy-da-aplicação--demonstração-online)
- [⚡ API Endpoints](#-api-endpoints)
- [✨ Funcionalidades](#-funcionalidades)
- [🛠️ Tecnologias e Ferramentas Utilizadas](#️-tecnologias-e-ferramentas-utilizadas)
- [🏛️ Arquitetura da Solução](#️-arquitetura-da-solução)
- [📁 Estrutura do Repositório](#-estrutura-do-repositório)
- [💡 Decisões Técnicas](#-decisões-técnicas)
- [🚀 Como Executar o Projeto](#-como-executar-o-projeto)

## 📝 Sobre o Projeto

O **DigitalHub App** é a interface cliente (Android, iOS e Web) da plataforma DigitalHub. Ele permite que usuários naveguem por um catálogo de produtos digitais, filtrem por categorias, adicionem itens ao carrinho, realizem checkout com geração de **QR Code PIX** em tempo real e façam o download direto dos arquivos adquiridos para o dispositivo.

O projeto foi estruturado seguindo os princípios de **Clean Architecture** combinada com organização **Feature-First**, garantindo baixo acoplamento, alta testabilidade e facilidade de manutenção.

## 🖼️ Preview

### Versão Mobile

<img src="images/preview-mobile.gif" alt="Demonstração do App Mobile" width="300"/>

### Versão Web

> Repositório da versão Web: [teste-tecnico-juntosefaz](https://github.com/ludson96/teste-tecnico-juntosefaz)

<img src="images/preview-web.gif" alt="Demonstração do App Web" />

## 🌐 Deploy da Aplicação / Demonstração Online

Acesse a aplicação em produção:
👉 **[DigitalHub](https://github.com/ludson96/app-digitalhub)** *(Configure aqui a URL de deploy caso hospedado)*

## ⚡ API Endpoints

O aplicativo consome uma API RESTful (configurada por padrão em `http://localhost:3333/api` para Web/Desktop e `http://10.0.2.2:3333/api` para Emulador Android) através dos seguintes endpoints mapeados em `lib/core/network/api_endpoints.dart`:

| Módulo | Método | Endpoint | Descrição |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/auth/register` | Cadastro de novo usuário |
| **Auth** | `POST` | `/auth/login` | Autenticação e emissão de token JWT |
| **Auth** | `GET` | `/auth/me` | Dados do usuário autenticado |
| **Categorias** | `GET` | `/categories` | Listagem de categorias de produtos |
| **Produtos** | `GET` | `/products` | Listagem do catálogo de produtos digitais |
| **Produtos** | `GET` | `/products/{slug}` | Detalhes de um produto específico |
| **Carrinho** | `GET` | `/cart` | Consulta os itens atuais do carrinho |
| **Carrinho** | `POST` | `/cart/items` | Adiciona um produto ao carrinho |
| **Carrinho** | `DELETE` | `/cart/items/{id}` | Remove um item do carrinho |
| **Pedidos** | `POST` | `/orders/checkout` | Cria um pedido a partir do carrinho |
| **Pedidos** | `GET` | `/orders` | Lista o histórico de pedidos do usuário |
| **Pedidos** | `GET` | `/orders/{id}` | Detalhes de um pedido específico |
| **Pagamentos** | `POST` | `/payments` | Inicia o pagamento (gera dados/QR Code PIX) |
| **Pagamentos** | `GET` | `/payments/order/{orderId}/status` | Verifica o status do pagamento |
| **Downloads** | `GET` | `/downloads/my-products` | Lista os produtos digitais adquiridos |
| **Downloads** | `GET` | `/downloads/{productId}` | Realiza o download do arquivo digital |

## ✨ Funcionalidades

- **Autenticação Segura:** Registro, login e persistência de sessão com token JWT armazenado de forma criptografada via `flutter_secure_storage`.
- **Catálogo & Busca:** Exploração de produtos digitais com filtragem por categorias e visualização detalhada por `slug`.
- **Carrinho de Compras:** Adição, listagem e remoção de itens sincronizados com a API.
- **Checkout & Pagamento PIX:** Finalização de pedidos com geração dinâmica de QR Code PIX (`qr_flutter`) e acompanhamento do status de confirmação.
- **Biblioteca de Downloads:** Acesso aos produtos adquiridos com download local e abertura automática de arquivos (`path_provider` e `open_filex`).
- **Histórico de Pedidos & Admin:** Acompanhamento de pedidos realizados e painel administrativo integrado.
- **Multiplataforma:** Suporte nativo para Mobile (Android/iOS) e Web com layout responsivo.

## 🛠️ Tecnologias e Ferramentas Utilizadas

| Camada / Finalidade | Tecnologia | Descrição |
| :--- | :--- | :--- |
| **Linguagem Principal** | **Dart 3.10.7** | Tipagem forte, null safety e recursos modernos da linguagem |
| **Framework UI** | **Flutter (Material 3)** | Construção de interfaces nativas multiplataforma (Mobile e Web) |
| **Gerenciamento de Estado & DI** | **Flutter Riverpod 2.6.1** | Gerenciamento de estado reativo, seguro e injeção de dependências |
| **Comunicação HTTP** | **Dio 5.7.0** | Cliente HTTP com suporte a interceptors (`AuthInterceptor`) e timeouts |
| **Roteamento** | **GoRouter 14.6.2** | Navegação declarativa com suporte a rotas nomeadas e deep linking |
| **Armazenamento Seguro** | **Flutter Secure Storage 9.2.2** | Armazenamento criptografado de tokens e dados sensíveis |
| **Pagamento PIX** | **QR Flutter 4.1.0** | Renderização de QR Codes PIX diretamente na interface |
| **Arquivos & Downloads** | **Path Provider 2.1.5 & Open Filex 4.7.0** | Gerenciamento de diretórios locais e abertura nativa de arquivos |
| **Formatação & I18n** | **Intl 0.19.0** | Formatação de moeda (BRL) e datas |
| **Ícones** | **Lucide Icons Flutter 4.0.5** | Conjunto de ícones modernos e consistentes |
| **Qualidade & Testes** | **Flutter Test & Flutter Lints 6.0.0** | Testes unitários/widget e análise estática rigorosa |

## 🏛️ Arquitetura da Solução

O aplicativo adota uma arquitetura **Feature-First** aliada à **Clean Architecture**, separando claramente as responsabilidades entre `core` (infraestrutura compartilhada) e `features` (domínios de negócio isolados em camadas `data`, `domain` e `presentation`).

```mermaid
flowchart TB
    subgraph UI["🎨 Presentation Layer (Widgets & Riverpod Providers)"]
        A["Auth / Catalog / Cart"]
        B["Checkout (PIX) / Orders / Downloads / Admin"]
    end

    subgraph DOMAIN["🧠 Domain Layer"]
        C["Entities & Use Cases / Repositories Interfaces"]
    end

    subgraph DATA["💾 Data Layer"]
        D["Repositories Impl & DataSources (Models/DTOs)"]
    end

    subgraph CORE["⚙️ Core Infrastructure"]
        E["GoRouter (Navegação)"]
        F["DioClient + AuthInterceptor"]
        G["SecureStorageService"]
        H["Exceptions & Failures"]
    end

    API[("🌐 DigitalHub REST API\n(localhost:3333 / 10.0.2.2:3333)")]

    UI --> DOMAIN
    UI --> E
    DOMAIN --> DATA
    DATA --> F
    F --> G
    F --> H
    F <-->|"HTTP / JSON + JWT"| API
```

## 📁 Estrutura do Repositório

```text
app-digitalhub/
├── images/                         # GIFs de demonstração (mobile e web)
├── lib/
│   ├── core/                       # Infraestrutura compartilhada
│   │   ├── config/                 # Configurações de ambiente e URL base (AppConfig)
│   │   ├── constants/              # Paleta de cores e constantes globais
│   │   ├── errors/                 # Tratamento de exceções e failures
│   │   ├── network/                # DioClient, AuthInterceptor e ApiEndpoints
│   │   ├── router/                 # Configuração de rotas com GoRouter
│   │   ├── storage/                # Serviço de armazenamento seguro (JWT)
│   │   ├── theme/                  # Tema global Material 3
│   │   ├── utils/                  # Formatadores (ex: CurrencyFormatter)
│   │   └── widgets/                # Componentes reutilizáveis (botões, inputs, logo)
│   ├── features/                   # Módulos de negócio (data, domain, presentation)
│   │   ├── admin/                  # Painel administrativo
│   │   ├── auth/                   # Autenticação (login, registro, sessão)
│   │   ├── cart/                   # Carrinho de compras
│   │   ├── catalog/                # Catálogo e detalhes de produtos
│   │   ├── checkout/               # Checkout e pagamento via PIX
│   │   ├── downloads/              # Biblioteca e download de arquivos digitais
│   │   └── orders/                 # Histórico e detalhes de pedidos
│   ├── app.dart                    # Widget raiz da aplicação
│   └── main.dart                   # Ponto de entrada e ProviderScope
├── test/                           # Testes unitários e de widget
│   ├── unit/                       # Testes unitários (ex: currency_formatter_test.dart)
│   └── widget_test.dart            # Testes de widget
├── pubspec.yaml                    # Dependências e metadados do projeto
└── analysis_options.yaml           # Regras de lint (flutter_lints)
```

## 💡 Decisões Técnicas

- **Feature-First + Clean Architecture:** Organizar o código por funcionalidade (`auth`, `catalog`, `cart`, `checkout`, `downloads`, `orders`, `admin`) em vez de apenas por tipo de arquivo facilita a escalabilidade e o trabalho paralelo em módulos independentes.
- **Riverpod para Estado e DI:** O `flutter_riverpod` foi escolhido por oferecer segurança em tempo de compilação, facilidade para testar provedores isoladamente e gerenciamento automático de ciclo de vida sem depender de `BuildContext`.
- **Dio com `AuthInterceptor`:** Centralizar a injeção do token Bearer JWT e o tratamento de erros HTTP no interceptor evita repetição de código nos DataSources.
- **Detecção Dinâmica de Base URL (`AppConfig`):** A URL da API adapta-se automaticamente entre Web/Desktop (`localhost:3333`) e Emulador Android (`10.0.2.2:3333`), agilizando o desenvolvimento local sem necessidade de alterar código manualmente.

## 🚀 Como Executar o Projeto

### Pré-requisitos

- **Flutter SDK** (compatível com Dart `^3.10.7`)
- **Backend DigitalHub** em execução na porta `3333`
- Emulador Android/iOS, dispositivo físico ou navegador (Chrome) para Web

### Passo a passo

1. **Clone o repositório:**
   ```bash
   git clone https://github.com/ludson96/app-digitalhub.git
   cd app-digitalhub
   ```

2. **Instale as dependências:**
   ```bash
   flutter pub get
   ```

3. **Execute os testes:**
   ```bash
   flutter test
   ```

4. **Inicie a aplicação:**
   - **Mobile (Android/iOS):**
     ```bash
     flutter run
     ```
   - **Web (Chrome):**
     ```bash
     flutter run -d chrome
     ```

<div align="center">
  Desenvolvido por <strong>Ludson Pereira dos Santos</strong> 🚀<br />
  <a href="https://www.linkedin.com/in/ludson96/">LinkedIn</a> • <a href="https://github.com/ludson96">GitHub</a> • <a href="mailto:ludson_ps27@hotmail.com">E-mail</a>
</div>
