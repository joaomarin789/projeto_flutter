import 'package:flutter/material.dart';
import 'package:projeto_flutter/models/receita.dart';
import 'package:projeto_flutter/state/favoritos.dart';
import 'package:projeto_flutter/widgets/imagem_receita.dart';

/// Card de receita usado na listagem, na pesquisa e nos favoritos.
class ReceitaCard extends StatelessWidget {
  final Receita receita;
  final VoidCallback onTap;

  const ReceitaCard({super.key, required this.receita, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    final detalhes = [
      receita.tempoTexto,
      if (receita.dificuldadeTexto != null) receita.dificuldadeTexto!,
    ].join(' • ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ImagemReceita(url: receita.imagem, largura: 80, altura: 80),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receita.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(detalhes,
                        style: const TextStyle(color: Colors.black54)),
                    if (receita.avaliacaoTexto != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(receita.avaliacaoTexto!),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Coração: reage à fonte única de favoritos.
              ListenableBuilder(
                listenable: Favoritos.instancia,
                builder: (context, _) {
                  final favorito = Favoritos.instancia.contem(receita.id);
                  return IconButton(
                    tooltip: favorito
                        ? 'Remover dos favoritos'
                        : 'Adicionar aos favoritos',
                    onPressed: () => Favoritos.instancia.alternar(receita),
                    icon: Icon(
                      favorito ? Icons.favorite : Icons.favorite_border,
                      color: cor.primary,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
