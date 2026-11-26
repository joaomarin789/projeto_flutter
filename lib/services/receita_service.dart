import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:projeto_flutter/models/receita.dart';

/// Erro com mensagem já pronta para mostrar ao usuário.
class ReceitaException implements Exception {
  final String mensagem;
  const ReceitaException(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Acesso à API DummyJSON Recipes (https://dummyjson.com/docs/recipes).
class ReceitaService {
  static const _base = 'https://dummyjson.com/recipes';
  static const _tempoLimite = Duration(seconds: 15);

  /// RF01/RF02: lista de receitas.
  Future<List<Receita>> listar() {
    return _buscar(Uri.parse('$_base?limit=50'));
  }

  /// RF03: pesquisa por nome no endpoint remoto.
  Future<List<Receita>> pesquisar(String termo) {
    final consulta = termo.trim();
    if (consulta.isEmpty) {
      throw const ReceitaException('Digite um nome para pesquisar.');
    }
    return _buscar(Uri.parse('$_base/search')
        .replace(queryParameters: {'q': consulta}));
  }

  Future<List<Receita>> _buscar(Uri url) async {
    final http.Response resposta;

    // 1. Falha de rede
    try {
      resposta = await http.get(url).timeout(_tempoLimite);
    } on TimeoutException {
      throw const ReceitaException(
          'O servidor demorou para responder. Tente novamente.');
    } catch (_) {
      throw const ReceitaException(
          'Não foi possível carregar as receitas. '
          'Verifique sua conexão e tente novamente.');
    }

    // 2. Status de erro
    if (resposta.statusCode != 200) {
      throw ReceitaException(
          'O servidor respondeu com erro (código ${resposta.statusCode}). '
          'Tente novamente.');
    }

    // 3. Corpo incompatível
    try {
      final corpo = jsonDecode(utf8.decode(resposta.bodyBytes));
      if (corpo is! Map<String, dynamic> || corpo['recipes'] is! List) {
        throw const FormatException('Formato inesperado');
      }

      final receitas = <Receita>[];
      for (final item in corpo['recipes'] as List) {
        if (item is Map<String, dynamic>) {
          try {
            receitas.add(Receita.fromJson(item));
          } on FormatException {
            // Ignora só o item inválido, sem derrubar a lista toda.
          }
        }
      }
      return receitas;
    } on FormatException {
      throw const ReceitaException(
          'Recebemos dados num formato inesperado. Tente novamente.');
    }
  }
}
