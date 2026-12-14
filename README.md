# Fluxo de Caixa

Aplicativo mobile de gestão financeira pessoal desenvolvido em **Flutter** e **Dart**, com identidade visual inspirada no tema **Vice City** (cores neon e pôr do sol), autenticação e sincronização por usuário com **Firebase**, controle de contas a pagar com notificações locais e simulador de gastos.

---

## Resumo do Projeto

O **Fluxo de Caixa** permite acompanhar a vida financeira pessoal de forma simples e visual: cada usuário cria sua conta, registra suas receitas e despesas na nuvem (com suporte a cache offline do Cloud Firestore), acompanha contas a vencer com lembretes automáticos no aparelho e simula o impacto de novas compras no orçamento antes de gastar.

Todos os cálculos financeiros armazenam os valores em **centavos (`int`)**, evitando erros clássicos de arredondamento de ponto flutuante.

---

## Funcionalidades Principais

- **Autenticação por Usuário (Firebase Auth):**
  - Cadastro com nome, e-mail e senha, login, recuperação de senha por e-mail e logout.
  - Isolamento completo dos dados por usuário (`users/{userId}/transactions` e `users/{userId}/bills` no Cloud Firestore).
- **Dashboard (`Início`):**
  - Saldo total disponível, totais de receitas e despesas do mês selecionado e lista das transações recentes.
- **Receitas e Despesas:**
  - Criação, edição e exclusão de movimentações com descrição, valor, data e categorias predefinidas (5 categorias de receita e 9 de despesa).
- **Histórico (`Histórico`):**
  - Listagem completa com filtros combinados por tipo (receita/despesa), categoria e período de datas.
- **Contas a Pagar e Notificações (`Contas`):**
  - Cadastro de contas com data de vencimento, destaque visual para status (*Em dia*, *Vence Hoje!* e *Vencida!*) e marcação como paga com lançamento automático da despesa no histórico.
  - Agendamento de notificações locais (`No dia do vencimento`, `1 dia antes`, `No dia e 1 dia antes` ou `Não notificar`) às 09:00.
- **Simulador de Gastos (`Simulador`):**
  - Simulação de compras à vista ou parceladas (1x a 12x), saldo resultante após a compra, termômetro de impacto no orçamento mensal e projeção de economia em 3 meses, 6 meses e 1 ano.
- **Relatórios e Gráficos:**
  - Evolução mensal de receitas vs. despesas (gráfico de barras) e distribuição por categoria (gráfico de pizza) com `fl_chart`.
- **Tema Vice City & Configurações (`Ajustes`):**
  - Paleta neon/sunset (Rosa Neon `#F45BB5`, Roxo Elétrico `#8C52D9`, Turquesa Tropical `#25C9C3` e Coral Sunset `#17243A`) com suporte a tema do sistema, claro e escuro.

---

## Tecnologias Utilizadas

- **Flutter & Dart** (`sdk: ^3.13.5`) com **Material 3**
- **Firebase:** `firebase_core`, `firebase_auth`, `cloud_firestore`
- **Gerenciamento de Estado:** `provider` (`ChangeNotifier` e `ChangeNotifierProxyProvider`)
- **Gráficos:** `fl_chart`
- **Notificações Locais:** `flutter_local_notifications` e `timezone`
- **Preferências e Persistência:** `shared_preferences` (tema) e `sqflite`
- **Internacionalização e Formatação:** `intl` e `flutter_localizations` (`pt_BR`)

---

## Estrutura de Pastas

```text
lib/
├── main.dart                          # Inicialização (Firebase, notificações, intl)
├── app.dart                           # Providers, tema Material 3 e rota inicial (AuthWrapper)
├── home_screen.dart                   # Navegação inferior (Início, Histórico, Contas, Simulador, Ajustes)
├── core/
│   ├── constants/                     # Constantes do app
│   ├── database/                      # Helper SQLite
│   ├── services/                      # Serviço de notificações locais
│   ├── theme/                         # Cores e temas Vice City (claro e escuro)
│   └── utils/                         # Formatadores de moeda (centavos) e datas
├── features/
│   ├── auth/                          # Login, cadastro, recuperação de senha e AuthWrapper
│   ├── bills/                         # Contas a pagar, alertas e agendamento de notificações
│   ├── category/                      # Categorias predefinidas de receitas e despesas
│   ├── dashboard/                     # Resumo financeiro e transações recentes
│   ├── history/                       # Histórico com filtros por tipo, categoria e período
│   ├── reports/                       # Relatórios mensais e gráficos por categoria
│   ├── settings/                      # Perfil do usuário, logout e seleção de tema
│   ├── simulator/                     # Simulador de compras e projeção de economia
│   └── transaction/                   # CRUD, regras de negócio e repositório Firestore
└── shared/
    └── widgets/                       # Componentes reutilizáveis (dialogs, estados vazios, tiles)
test/
└── widget_test.dart                   # Testes unitários de formatação e regras financeiras
```

---

## Como Configurar e Executar

Como este repositório é público, os arquivos de configuração do Firebase (`firebase.json`, `lib/firebase_options.dart` e `android/app/google-services.json`) **não estão versionados**. Para executar o projeto localmente:

1. **Instale as dependências:**
   ```bash
   flutter pub get
   ```

2. **Configure seu projeto Firebase:**
   - Crie um projeto no [Firebase Console](https://console.firebase.google.com/).
   - Ative **Authentication** com o método **E-mail/senha**.
   - Crie o banco **Cloud Firestore** e configure as regras para isolar dados por usuário:
     ```javascript
     rules_version = '2';
     service cloud.firestore {
       match /databases/{database}/documents {
         match /users/{userId}/{document=**} {
           allow read, write: if request.auth != null && request.auth.uid == userId;
         }
       }
     }
     ```
   - Gere os arquivos de configuração localmente com o FlutterFire CLI:
     ```bash
     flutterfire configure
     ```

3. **Execute o aplicativo:**
   ```bash
   flutter run
   ```

---

## Verificações de Qualidade

```bash
flutter analyze
flutter test
```
