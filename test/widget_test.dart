import 'package:flutter_test/flutter_test.dart';
import 'package:projeto_flutter/models/receita.dart';

void main() {
  test('converte JSON completo da API', () {
    final r = Receita.fromJson({
      'id': 1,
      'name': 'Classic Margherita Pizza',
      'ingredients': ['Pizza dough', 'Tomato sauce'],
      'instructions': ['Preheat the oven', 'Bake'],
      'prepTimeMinutes': 20,
      'cookTimeMinutes': 15,
      'servings': 4,
      'rating': 4.6,
      'difficulty': 'Easy',
      'mealType': ['Dinner'],
    });
    expect(r.tempoTotal, 35);
    expect(r.dificuldadeTexto, 'Fácil');
    expect(r.avaliacaoTexto, '4,6 / 5');
    expect(r.instrucoes.first, 'Preheat the oven');
  });

  test('campos ausentes não viram zero', () {
    final r = Receita.fromJson({'id': 2, 'rating': 5});
    expect(r.nome, 'Receita sem nome');
    expect(r.tempoTotal, isNull);
    expect(r.porcoes, isNull);
    expect(r.ingredientes, isEmpty);
    expect(r.avaliacaoTexto, '5,0 / 5');
  });

  test('receita sem id é rejeitada', () {
    expect(() => Receita.fromJson({'name': 'X'}), throwsFormatException);
  });
}
