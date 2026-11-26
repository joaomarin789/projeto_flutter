import 'package:flutter/material.dart';
import 'package:projeto_flutter/pages/detalhe_page.dart';
import 'package:projeto_flutter/pages/principal_page.dart';
import 'package:projeto_flutter/state/favoritos.dart';
import 'package:projeto_flutter/widgets/estados.dart';
import 'package:projeto_flutter/widgets/receita_card.dart';

/// Lista de favoritos da sessão (RF05).
class FavoritosPage extends StatelessWidget {
  final VoidCallback onExplorar;

  const FavoritosPage({super.key, required this.onExplorar});

  @override
  Widget build(BuildContext context) {
    // Redesenha sempre que um favorito é adicionado/removido em qualquer tela.
    return ListenableBuilder(
      listenable: Favoritos.instancia,
      builder: (context, _) {
        final itens = Favoritos.instancia.itens;

        // RF08: favoritos vazios têm mensagem própria.
        if (itens.isEmpty) {
          return MensagemEstado(
            icone: Icons.favorite_border,
            titulo: 'Nenhum favorito',
            texto: 'Marque uma receita como favorita para encontrá-la aqui.',
            acoes: [
              FilledButton(
                onPressed: onExplorar,
                child: const Text('Explorar receitas'),
              ),
            ],
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CabecalhoSabore(
                titulo: 'Favoritos',
                subtitulo: 'Receitas salvas nesta sessão.',
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: itens.length,
                  itemBuilder: (context, i) => ReceitaCard(
                    receita: itens[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalhePage(receita: itens[i]),
                      ),
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Toque no coração para remover.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54)),
              ),
            ],
          ),
        );
      },
    );
  }
}
