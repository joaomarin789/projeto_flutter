/// Modelo de uma receita vinda da API DummyJSON.
///
/// A conversão do JSON é defensiva: cada campo tem o tipo conferido antes de
/// ser usado, e campos ausentes viram `null` (nunca zero ou texto inventado).
class Receita {
  final int id;
  final String nome;
  final List<String> ingredientes;
  final List<String> instrucoes;
  final String? imagem;
  final int? preparoMinutos;
  final int? cozimentoMinutos;
  final int? porcoes;
  final num? avaliacao;
  final String? dificuldade;
  final String? cozinha;
  final List<String> tiposRefeicao;

  const Receita({
    required this.id,
    required this.nome,
    required this.ingredientes,
    required this.instrucoes,
    this.imagem,
    this.preparoMinutos,
    this.cozimentoMinutos,
    this.porcoes,
    this.avaliacao,
    this.dificuldade,
    this.cozinha,
    this.tiposRefeicao = const [],
  });

  /// Cria a receita a partir do JSON. Lança [FormatException] se não houver
  /// um `id` numérico, porque sem ele não dá para identificar a receita.
  factory Receita.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! num) {
      throw const FormatException('Receita sem id válido');
    }

    final nome = json['name'];
    final imagem = json['image'];

    return Receita(
      id: id.toInt(),
      nome: (nome is String && nome.trim().isNotEmpty)
          ? nome.trim()
          : 'Receita sem nome',
      ingredientes: _listaDeTextos(json['ingredients']),
      instrucoes: _listaDeTextos(json['instructions']),
      imagem: (imagem is String && imagem.isNotEmpty) ? imagem : null,
      preparoMinutos: _inteiroOuNulo(json['prepTimeMinutes']),
      cozimentoMinutos: _inteiroOuNulo(json['cookTimeMinutes']),
      porcoes: _porcoesValidas(json['servings']),
      avaliacao: json['rating'] is num ? json['rating'] as num : null,
      dificuldade: json['difficulty'] is String ? json['difficulty'] : null,
      cozinha: json['cuisine'] is String ? json['cuisine'] : null,
      tiposRefeicao: _listaDeTextos(json['mealType']),
    );
  }

  /// Tempo total só é calculado quando os dois tempos existem.
  /// Se faltar algum, retorna null e a tela mostra "não informado".
  int? get tempoTotal {
    if (preparoMinutos == null || cozimentoMinutos == null) return null;
    return preparoMinutos! + cozimentoMinutos!;
  }

  String get tempoTexto =>
      tempoTotal == null ? 'Tempo não informado' : '$tempoTotal min';

  /// Traduz a dificuldade que vem em inglês da API.
  String? get dificuldadeTexto {
    switch (dificuldade) {
      case 'Easy':
        return 'Fácil';
      case 'Medium':
        return 'Média';
      case 'Hard':
        return 'Difícil';
      default:
        return dificuldade;
    }
  }

  /// Ex.: 4.6 -> "4,6 / 5"
  String? get avaliacaoTexto => avaliacao == null
      ? null
      : '${avaliacao!.toStringAsFixed(1).replaceAll('.', ',')} / 5';

  static List<String> _listaDeTextos(dynamic valor) {
    if (valor is List) {
      return valor
          .whereType<String>()
          .where((t) => t.trim().isNotEmpty)
          .toList();
    }
    if (valor is String && valor.trim().isNotEmpty) return [valor];
    return [];
  }

  static int? _inteiroOuNulo(dynamic valor) =>
      valor is num ? valor.toInt() : null;

  static int? _porcoesValidas(dynamic valor) =>
      (valor is num && valor > 0) ? valor.toInt() : null;
}
