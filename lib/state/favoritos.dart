import 'package:flutter/foundation.dart';
import 'package:projeto_flutter/models/receita.dart';

/// Fonte única de verdade dos favoritos (RF05).
///
/// Fica só na memória durante a sessão. Todas as telas usam a mesma
/// instância ([Favoritos.instancia]) e se redesenham quando ela muda.
/// O Map usa o `id` da receita como chave, então não há duplicatas.
class Favoritos extends ChangeNotifier {
  Favoritos._();
  static final Favoritos instancia = Favoritos._();

  final Map<int, Receita> _itens = {};

  List<Receita> get itens => List.unmodifiable(_itens.values);

  bool contem(int id) => _itens.containsKey(id);

  void alternar(Receita receita) {
    if (_itens.containsKey(receita.id)) {
      _itens.remove(receita.id);
    } else {
      _itens[receita.id] = receita;
    }
    notifyListeners();
  }
}
