import 'package:flutter/material.dart';
import 'package:projeto_flutter/models/receita.dart';
import 'package:projeto_flutter/pages/detalhe_page.dart';
import 'package:projeto_flutter/pages/pesquisa_page.dart';
import 'package:projeto_flutter/pages/principal_page.dart';
import 'package:projeto_flutter/services/receita_service.dart';
import 'package:projeto_flutter/widgets/estados.dart';
import 'package:projeto_flutter/widgets/receita_card.dart';

/// Tela principal (RF01) com a listagem de receitas (RF02).
class ExplorarPage extends StatefulWidget {
  const ExplorarPage({super.key});

  @override
  State<ExplorarPage> createState() => _ExplorarPageState();
}

class _ExplorarPageState extends State<ExplorarPage> {
  final _service = ReceitaService();
  final _campoBusca = TextEditingController();

  List<Receita> _receitas = [];
  bool _carregando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    // Carrega UMA vez, na primeira abertura. Não fica no build(), então
    // reconstruir a tela não dispara uma nova requisição.
    _carregar();
  }

  @override
  void dispose() {
    _campoBusca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    // RF06: se já está carregando, ignora o clique repetido.
    if (_carregando) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final receitas = await _service.listar();
      if (!mounted) return;
      setState(() => _receitas = receitas);
    } on ReceitaException catch (e) {
      if (!mounted) return;
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _abrirPesquisa() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PesquisaPage(termoInicial: _campoBusca.text.trim()),
      ),
    );
  }

  void _abrirDetalhe(Receita receita) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalhePage(receita: receita)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CabecalhoSabore(
            titulo: 'Receitas',
            subtitulo: 'Pesquise uma receita pelo nome.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _campoBusca,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _abrirPesquisa(),
            decoration: InputDecoration(
              hintText: 'Buscar pelo nome',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _abrirPesquisa,
            icon: const Icon(Icons.search),
            label: const Text('Buscar receitas'),
          ),
          const SizedBox(height: 20),
          const Text('Receitas disponíveis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text('Selecione uma receita para ver o preparo.',
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 8),
          Expanded(child: _conteudo()),
        ],
      ),
    );
  }

  Widget _conteudo() {
    if (_carregando) return const Carregando();

    if (_erro != null) {
      return ErroCarregamento(mensagem: _erro!, onTentarNovamente: _carregar);
    }

    if (_receitas.isEmpty) {
      return MensagemEstado(
        icone: Icons.no_meals_outlined,
        titulo: 'Nenhuma receita disponível',
        texto: 'A API não retornou receitas agora.',
        acoes: [
          OutlinedButton(
              onPressed: _carregar, child: const Text('Tentar novamente')),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.builder(
        itemCount: _receitas.length,
        itemBuilder: (context, i) => ReceitaCard(
          receita: _receitas[i],
          onTap: () => _abrirDetalhe(_receitas[i]),
        ),
      ),
    );
  }
}
