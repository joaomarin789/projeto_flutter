import 'package:flutter/material.dart';
import 'package:projeto_flutter/pages/explorar_page.dart';
import 'package:projeto_flutter/pages/favoritos_page.dart';

/// Estrutura principal com as abas Explorar e Favoritos.
///
/// O IndexedStack mantém as duas abas vivas: ao trocar de aba, a lista
/// já carregada não é perdida nem buscada de novo (RF09).
class PrincipalPage extends StatefulWidget {
  const PrincipalPage({super.key});

  @override
  State<PrincipalPage> createState() => _PrincipalPageState();
}

class _PrincipalPageState extends State<PrincipalPage> {
  int _aba = 0;

  void _irPara(int aba) => setState(() => _aba = aba);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _aba,
          children: [
            const ExplorarPage(),
            FavoritosPage(onExplorar: () => _irPara(0)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: _irPara,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}

/// Cabeçalho com a identidade do app (RF01), usado nas abas.
class CabecalhoSabore extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const CabecalhoSabore({
    super.key,
    required this.titulo,
    required this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.restaurant, color: cor.primary),
            const SizedBox(width: 8),
            Text(
              'Saborê',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: cor.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(titulo,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(subtitulo, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}
