# Brasil News - Agregador de Notícias Mobile 🇧🇷📱

## 📌 Sobre o Projeto

O **Brasil News** é um aplicativo móvel desenvolvido em **Flutter** que agrega notícias em tempo real de grandes portais brasileiros. O projeto foi concebido para demonstrar a aplicação prática de conceitos avançados de desenvolvimento mobile, incluindo **consumo de API REST**, **arquitetura limpa**, **persistência de dados local** e uso de **recursos nativos** do dispositivo.

Este projeto foi desenvolvido como parte da disciplina de **Dispositivos Móveis** na **UNIMONTES**.

| Detalhe | Informação |
| :--- | :--- |
| **Autor** | Talita Gabriela Santos Vieira |
| **Instituição** | Universidade Estadual de Montes Claros |
| **Disciplina** | Desenvolvimento para Dispositivos Móveis |

---

## 🚀 Funcionalidades Principais

O aplicativo oferece um conjunto robusto de funcionalidades para uma experiência completa de leitura de notícias:

*   **Feed de Notícias em Tempo Real:** Consumo de feeds RSS do G1 e Globo Esporte via API Gateway (`rss2json`).
*   **Categorização:** Notícias separadas por temas (Geral, Esportes, Tecnologia, Economia, Política, Mundo).
*   **Persistência de Dados (SQLite):**
    *   **Login/Sessão:** Mantém o usuário logado mesmo após fechar o app.
    *   **Favoritos (Bookmarks):** Salva notícias para ler mais tarde.
    *   **Histórico de Leitura:** Registra automaticamente as matérias acessadas.
    *   **Perfil:** Salva dados do usuário (nome, e-mail) e caminho da foto.
    *   **Configurações:** Salva a preferência de tema (Claro/Escuro).
*   **Autenticação:** Fluxo completo de Cadastro e Login com validação no banco de dados local.
*   **Perfil Personalizável:** Edição de dados e alteração de foto usando a Câmera ou Galeria do celular.
*   **Busca Local:** Filtro instantâneo de notícias na tela inicial.
*   **Leitura Completa:** Integração com o navegador do sistema (`url_launcher`) para ler a matéria na fonte original.
*   **Tema Dinâmico:** Suporte completo a **Dark Mode** e **Light Mode**.

---

## 🛠️ Tecnologias Utilizadas

O projeto foi construído utilizando as seguintes tecnologias e pacotes:

| Categoria | Tecnologia/Pacote |
| :--- | :--- |
| **Linguagem** | Dart |
| **Framework** | Flutter |
| **Banco de Dados** | SQLite (via pacote `sqflite`) |
| **Requisições HTTP** | Pacote `http` |
| **Gerenciamento de Estado** | `ValueNotifier` (Nativo do Flutter) |
| **Recursos Nativos** | `image_picker` (Câmera e Galeria), `url_launcher` (Navegador Externo) |

---

## 📂 Estrutura do Projeto

A arquitetura do projeto segue o princípio de **separação de responsabilidades**, facilitando a manutenção e a escalabilidade.

```
lib/
├── main.dart             # Inicialização e Configuração de Temas
├── theme_controller.dart # Gerenciamento de Estado do Tema
├── models/               # Modelos de Dados (e.g., NewsArticle)
├── services/             # Lógica de Negócio (API e Banco de Dados)
│   ├── news_service.dart
│   └── db_service.dart
└── screens/              # Interface de Usuário (Telas)
    ├── home_screen.dart
    ├── login_screen.dart
    ├── signup_screen.dart
    ├── article_screen.dart
    ├── bookmarks_screen.dart
    ├── history_screen.dart
    ├── profile_sheet.dart
    ├── edit_profile_screen.dart
    └── category_screen.dart
```

---

## 📸 Como Rodar o Projeto

Siga os passos abaixo para configurar e executar o projeto em seu ambiente local.

### Pré-requisitos

Certifique-se de ter o **Flutter SDK** instalado e um dispositivo Android (físico ou emulador) configurado.

### Passos

1.  **Clone o repositório:**
    ```bash
    git clone [https://github.com/SEU_USUARIO/brasil_news_app.git](https://github.com/SEU_USUARIO/brasil_news_app.git)
    ```

2.  **Entre no diretório do projeto:**
    ```bash
    cd brasil_news_app
    ```

3.  **Instale as dependências:**
    ```bash
    flutter pub get
    ```

4.  **Execute o aplicativo:**
    ```bash
    flutter run
    ```

---

## 📝 Decisões Técnicas

Durante o desenvolvimento, algumas decisões técnicas foram tomadas para otimizar o desempenho e a funcionalidade do aplicativo:

*   **API Gateway para Notícias:** Para contornar as limitações de acesso gratuito da NewsAPI no Brasil, optou-se por consumir feeds RSS públicos através de um middleware (`rss2json`). Essa abordagem garante acesso a conteúdo de alta qualidade (Grupo Globo) sem custos e com maior confiabilidade para o contexto acadêmico.

*   **Otimização de Imagens:** Foi implementada a propriedade `cacheWidth` no carregamento de imagens de rede. Essa técnica é crucial para reduzir o consumo de memória RAM e evitar travamentos (ANR - Application Not Responding) em dispositivos com recursos limitados, visto que as imagens originais dos portais costumam ter alta resolução.

*   **SQLite vs. SharedPreferences:** O **SQLite** foi escolhido como solução de persistência de dados. A decisão se baseou na necessidade de armazenar dados estruturados e relacionais (como listas de favoritos e histórico de leitura ordenado), o que seria inviável ou ineficiente com o uso de `SharedPreferences` (que é ideal apenas para dados simples de chave-valor).