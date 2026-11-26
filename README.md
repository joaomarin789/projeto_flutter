# Saborê — Aplicativo de Receitas

Aplicativo mobile em Flutter para descobrir receitas, pesquisar por nome, ler ingredientes e modo de preparo e salvar favoritos. Os dados vêm da API pública [DummyJSON Recipes](https://dummyjson.com/docs/recipes).

Trabalho individual — João Pedro De Souza Marin.

## Funcionalidades

| Requisito | Como foi atendido |
|---|---|
| RF01 Tela principal | Aba **Explorar** com a marca Saborê, campo de busca e botão "Buscar receitas". A lista é carregada uma vez no `initState`. |
| RF02 Listagem | Cards com imagem, nome, tempo, dificuldade e avaliação. Se a imagem faltar ou falhar, aparece um ícone no lugar. Lista rolável (`ListView.builder`). |
| RF03 Pesquisa | Usa o endpoint remoto `/recipes/search?q=`. Remove espaços externos (`trim`), recusa consulta vazia e tem o botão "Limpar pesquisa". |
| RF04 Detalhes | Imagem, nome, cozinha, dificuldade, avaliação, tempo total, porções, tipos de refeição, ingredientes e passos numerados, tudo dentro de `SingleChildScrollView`. |
| RF05 Favoritos | Coração no card e no detalhe. Fonte única de verdade em `Favoritos` (`ChangeNotifier`), indexada por `id`, sem duplicatas. Aba **Favoritos** para consultar. |
| RF06 Carregamento | Indicador "Carregando receitas…". Flag `_carregando` bloqueia cliques repetidos e o botão Pesquisar fica desabilitado. Respostas antigas de pesquisa são descartadas por um contador de requisições. |
| RF07 Erros | Trata falha de rede/timeout, status HTTP diferente de 200 e JSON em formato inesperado, sempre com mensagem clara e botão "Tentar novamente". |
| RF08 Sem resultados | Três estados diferentes: erro (ícone vermelho), pesquisa sem resultado ("Nenhum resultado") e favoritos vazios ("Nenhum favorito"). |
| RF09 Navegação | `Navigator.push` para o detalhe; ao voltar, o termo e os resultados da pesquisa continuam na tela. `IndexedStack` mantém as abas sem recarregar. |

## Decisões de implementação

- **Detalhe:** o app reaproveita o objeto `Receita` que veio na listagem/pesquisa, porque a resposta da API já traz ingredientes e instruções completos. Não é feita uma nova chamada a `/recipes/{id}`.
- **Campos da API:** o modelo confere o tipo de cada campo. Tempo total só é calculado quando preparo e cozimento existem; caso contrário aparece "Tempo não informado" (não vira zero). `rating` é lido como `num`, `mealType` como lista e `servings` só aparece quando é um número maior que zero.
- **Consultas concorrentes:** a lista é carregada no `initState` (e não no `build`), e cada pesquisa recebe um número; só a resposta mais recente atualiza a tela.

## Estrutura

```
lib/
├── main.dart                      # MaterialApp e tema
├── models/receita.dart            # Modelo + conversão segura do JSON
├── services/receita_service.dart  # Chamadas HTTP e tratamento de erros
├── state/favoritos.dart           # Favoritos (fonte única de verdade)
├── pages/
│   ├── principal_page.dart        # Abas Explorar / Favoritos
│   ├── explorar_page.dart         # Tela principal + listagem
│   ├── pesquisa_page.dart         # Pesquisa por nome
│   ├── detalhe_page.dart          # Detalhes da receita
│   └── favoritos_page.dart        # Lista de favoritos
└── widgets/
    ├── receita_card.dart          # Card da receita
    ├── imagem_receita.dart        # Imagem com alternativa visual
    └── estados.dart               # Carregando, erro e mensagens vazias
```

## Dependências

- [Flutter](https://flutter.dev) 3.50.1 (canal stable)
- [`http`](https://pub.dev/packages/http) ^1.2.2 — requisições à API
- `cupertino_icons` ^1.0.8

## Como executar

```bash
git clone https://github.com/joaomarin789/projeto_flutter.git
cd projeto_flutter
flutter pub get
flutter run            # no emulador/celular Android
flutter run -d chrome  # ou no navegador
```

Testes do modelo:

```bash
flutter test
```
