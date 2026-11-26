import 'package:flutter/material.dart';

/// RF06: feedback de carregamento.
class Carregando extends StatelessWidget {
  final String mensagem;
  const Carregando({super.key, this.mensagem = 'Carregando receitas…'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(mensagem, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

/// Tela de estado genérica, usada para erro (RF07), busca sem resultado e
/// favoritos vazios (RF08). Cada caso tem ícone, título e ações próprios,
/// para o usuário distinguir uma situação da outra.
class MensagemEstado extends StatelessWidget {
  final IconData icone;
  final Color? corIcone;
  final String titulo;
  final String texto;
  final List<Widget> acoes;

  const MensagemEstado({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.corIcone,
    this.acoes = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone,
                size: 64,
                color: corIcone ?? Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(texto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 24),
            for (final acao in acoes)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(width: double.infinity, child: acao),
              ),
          ],
        ),
      ),
    );
  }
}

/// RF07: erro com linguagem simples e botão de nova tentativa.
class ErroCarregamento extends StatelessWidget {
  final String mensagem;
  final VoidCallback onTentarNovamente;

  const ErroCarregamento({
    super.key,
    required this.mensagem,
    required this.onTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return MensagemEstado(
      icone: Icons.error_outline,
      corIcone: Colors.red,
      titulo: 'Não foi possível carregar as receitas.',
      texto: mensagem,
      acoes: [
        FilledButton.icon(
          onPressed: onTentarNovamente,
          icon: const Icon(Icons.refresh),
          label: const Text('Tentar novamente'),
        ),
      ],
    );
  }
}
