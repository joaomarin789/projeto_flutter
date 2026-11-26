import 'package:flutter/material.dart';
import 'package:projeto_flutter/models/receita.dart';
import 'package:projeto_flutter/pages/detalhe_page.dart';
import 'package:projeto_flutter/services/receita_service.dart';
import 'package:projeto_flutter/widgets/estados.dart';
import 'package:projeto_flutter/widgets/receita_card.dart';

/// Pesquisa por nome no endpoint remoto (RF03).
class PesquisaPage extends StatefulWidget {
  final String termoInicial;

  const PesquisaPage({super.key, this.termoInicial = ''});

  @override
  State<PesquisaPage> createState() => _PesquisaPageState();
}

class _PesquisaPageState extends State<PesquisaPage> {
  final _service = ReceitaService();
  final _controller = TextEditingController();
  final _foco = FocusNode();

  String? _consulta; // termo da última pesquisa feita
  List<Receita> _resultados = [];
  bool _carregando = false;
  String? _erro; // erro de rede/servidor
  String? _erroCampo; // erro de validação (campo vazio)

  // Cada pesquisa ganha um número. Se uma resposta antiga chegar depois de
  // uma mais nova, ela é descartada (evita estado confuso - RF06).
  int _requisicaoAtual = 0;

  @override
  void initState() {
    super.initState();
    if (widget.termoInicial.isNotEmpty) {
      _controller.text = widget.termoInicial;
      _pesquisar();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _pesquisar() async {
    // Trata espaços externos e recusa consulta vazia.
    final termo = _controller.text.trim();
    if (termo.isEmpty) {
      setState(() => _erroCampo = 'Digite um nome para pesquisar.');
      return;
    }
    if (_carregando) return;

    _foco.unfocus();
    _controller.text = termo;
    final numero = ++_requisicaoAtual;

    setState(() {
      _carregando = true;
      _erro = null;
      _erroCampo = null;
      _consulta = termo;
    });

    try {
      final resultados = await _service.pesquisar(termo);
      if (!mounted || numero != _requisicaoAtual) return;
      setState(() => _resultados = resultados);
    } on ReceitaException catch (e) {
      if (!mounted || numero != _requisicaoAtual) return;
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted && numero == _requisicaoAtual) {
        setState(() => _carregando = false);
      }
    }
  }

  void _limpar() {
    _requisicaoAtual++; // ignora qualquer resposta ainda pendente
    _controller.clear();
    setState(() {
      _consulta = null;
      _resultados = [];
      _carregando = false;
      _erro = null;
      _erroCampo = null;
    });
    _foco.requestFocus();
  }

  void _alterarPesquisa() {
    _foco.requestFocus();
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  void _abrirDetalhe(Receita receita) {
    // push mantém esta tela na pilha: ao voltar, o termo e os resultados
    // continuam iguais (RF09).
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetalhePage(receita: receita)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar receitas')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              focusNode: _foco,
              autofocus: widget.termoInicial.isEmpty,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _pesquisar(),
              onChanged: (_) {
                if (_erroCampo != null) setState(() => _erroCampo = null);
              },
              decoration: InputDecoration(
                labelText: 'Nome da receita',
                hintText: 'Buscar pelo nome',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                errorText: _erroCampo,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              // Desabilitado durante o carregamento (RF06).
              onPressed: _carregando ? null : _pesquisar,
              icon: const Icon(Icons.search),
              label: const Text('Pesquisar'),
            ),
            const SizedBox(height: 16),
            Expanded(child: _conteudo()),
          ],
        ),
      ),
    );
  }

  Widget _conteudo() {
    // Ainda não pesquisou nada.
    if (_consulta == null) {
      return const MensagemEstado(
        icone: Icons.manage_search,
        titulo: 'Qual receita você procura?',
        texto: 'Você pode buscar por parte do nome da receita.',
      );
    }

    if (_carregando) return const Carregando(mensagem: 'Pesquisando…');

    // RF07: falha de rede ou servidor.
    if (_erro != null) {
      return ErroCarregamento(mensagem: _erro!, onTentarNovamente: _pesquisar);
    }

    // RF08: a busca funcionou, mas não achou nada (diferente de erro).
    if (_resultados.isEmpty) {
      return MensagemEstado(
        icone: Icons.search_off,
        titulo: 'Nenhum resultado',
        texto: 'Não encontramos receitas para "$_consulta".\nTente outro termo.',
        acoes: [
          FilledButton(
            onPressed: _alterarPesquisa,
            child: const Text('Alterar pesquisa'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ver todas as receitas'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Resultados para "$_consulta"',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Text('Toque na receita para ver o preparo.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: _resultados.length,
            itemBuilder: (context, i) => ReceitaCard(
              receita: _resultados[i],
              onTap: () => _abrirDetalhe(_resultados[i]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: OutlinedButton.icon(
            onPressed: _limpar,
            icon: const Icon(Icons.clear),
            label: const Text('Limpar pesquisa'),
          ),
        ),
      ],
    );
  }
}
