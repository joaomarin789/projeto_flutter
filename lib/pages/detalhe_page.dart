import 'package:flutter/material.dart';
import 'package:projeto_flutter/models/receita.dart';
import 'package:projeto_flutter/state/favoritos.dart';
import 'package:projeto_flutter/widgets/imagem_receita.dart';

/// Detalhes da receita (RF04).
///
/// Decisão: reaproveitamos o objeto que já veio na listagem/pesquisa, porque
/// a resposta da API já traz ingredientes e instruções completos. Assim não é
/// preciso uma nova chamada a /recipes/{id}.
class DetalhePage extends StatelessWidget {
  final Receita receita;

  const DetalhePage({super.key, required this.receita});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    final subtitulo = [
      if (receita.cozinha != null) receita.cozinha!,
      if (receita.dificuldadeTexto != null) receita.dificuldadeTexto!,
      if (receita.avaliacaoTexto != null) receita.avaliacaoTexto!,
    ].join(' • ');

    return Scaffold(
      appBar: AppBar(title: const Text('Receita')),
      // SingleChildScrollView garante a leitura de conteúdo longo.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ImagemReceita(
              url: receita.imagem,
              largura: double.infinity,
              altura: 220,
              raio: 20,
            ),
            const SizedBox(height: 16),
            Text(receita.nome,
                style:
                    const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            if (subtitulo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(subtitulo, style: const TextStyle(color: Colors.black54)),
            ],
            if (receita.tiposRefeicao.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tipo in receita.tiposRefeicao)
                    Chip(label: Text(tipo), visualDensity: VisualDensity.compact),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                _info(
                  icone: Icons.timer_outlined,
                  valor: receita.tempoTotal == null
                      ? '—'
                      : '${receita.tempoTotal} min',
                  legenda: receita.tempoTotal == null
                      ? 'tempo não informado'
                      : 'tempo total',
                ),
                // Porções só aparecem quando a API manda um valor utilizável.
                if (receita.porcoes != null)
                  _info(
                    icone: Icons.people_outline,
                    valor: '${receita.porcoes}',
                    legenda: 'porções',
                  ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: Favoritos.instancia,
                    builder: (context, _) {
                      final fav = Favoritos.instancia.contem(receita.id);
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Favoritos.instancia.alternar(receita),
                        child: _caixa(
                          icone: fav ? Icons.favorite : Icons.favorite_border,
                          corIcone: cor.primary,
                          valor: fav ? 'Salva' : 'Salvar',
                          legenda: 'nos favoritos',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            if (receita.preparoMinutos != null ||
                receita.cozimentoMinutos != null) ...[
              const SizedBox(height: 8),
              Text(
                'Preparo: ${_minutos(receita.preparoMinutos)} • '
                'Cozimento: ${_minutos(receita.cozimentoMinutos)}',
                style: const TextStyle(color: Colors.black54),
              ),
            ],
            const SizedBox(height: 24),
            _titulo('Ingredientes'),
            if (receita.ingredientes.isEmpty)
              const Text('Ingredientes não informados.')
            else
              for (final item in receita.ingredientes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.circle, size: 8, color: cor.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
            const SizedBox(height: 24),
            _titulo('Modo de preparo'),
            if (receita.instrucoes.isEmpty)
              const Text('Modo de preparo não informado.')
            else
              // Mantém a ordem original dos passos.
              for (var i = 0; i < receita.instrucoes.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: cor.primary,
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(receita.instrucoes[i])),
                    ],
                  ),
                ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  static String _minutos(int? valor) =>
      valor == null ? 'não informado' : '$valor min';

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(texto,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      );

  Widget _info({
    required IconData icone,
    required String valor,
    required String legenda,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: _caixa(icone: icone, valor: valor, legenda: legenda),
      ),
    );
  }

  Widget _caixa({
    required IconData icone,
    required String valor,
    required String legenda,
    Color? corIcone,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icone, color: corIcone ?? Colors.black54),
          const SizedBox(height: 4),
          Text(valor,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(legenda,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}
