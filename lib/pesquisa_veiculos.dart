import 'package:flutter/material.dart';

class PesquisaVeiculos extends StatefulWidget {
  const PesquisaVeiculos({super.key});

  @override
  State<PesquisaVeiculos> createState() => _PesquisaVeiculosState();
}

class _PesquisaVeiculosState extends State<PesquisaVeiculos> {
  final TextEditingController _controller = TextEditingController();

  String? _erro;
  String? _termoPesquisado;

  final List<Map<String, String>> _veiculos = [
    {'modelo': 'Toyota Corolla XEi', 'detalhes': '2025 • 0 km', 'preco': 'R\$ 159.990'},
    {'modelo': 'Toyota Hilux SRV', 'detalhes': '2024 • 25.000 km', 'preco': 'R\$ 249.900'},
    {'modelo': 'Jeep Compass Longitude', 'detalhes': '2024 • 18.000 km', 'preco': 'R\$ 142.500'},
    {'modelo': 'Jeep Renegade Sport', 'detalhes': '2023 • 30.000 km', 'preco': 'R\$ 98.900'},
    {'modelo': 'Honda Civic Touring', 'detalhes': '2023 • 32.000 km', 'preco': 'R\$ 134.900'},
    {'modelo': 'Honda HR-V EXL', 'detalhes': '2025 • 0 km', 'preco': 'R\$ 169.900'},
    {'modelo': 'Volkswagen Polo TSI', 'detalhes': '2025 • 0 km', 'preco': 'R\$ 104.790'},
    {'modelo': 'Volkswagen T-Cross Highline', 'detalhes': '2024 • 12.000 km', 'preco': 'R\$ 139.990'},
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pesquisar() {
    final termo = _controller.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (termo.isEmpty) {
      setState(() {
        _erro = 'O campo está vazio. Digite a marca ou o modelo do veículo '
            '(ex.: Corolla) e toque em Pesquisar.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    _controller.text = termo;
    setState(() {
      _erro = null;
      _termoPesquisado = termo;
    });
  }

  void _novaPesquisa() {
    _controller.clear();
    setState(() {
      _erro = null;
      _termoPesquisado = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultados = _termoPesquisado == null
        ? <Map<String, String>>[]
        : _veiculos
        .where((v) => v['modelo']!
        .toLowerCase()
        .contains(_termoPesquisado!.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Pesquisar Veículos'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _pesquisar(),
              onChanged: (_) {
                if (_erro != null) setState(() => _erro = null);
              },
              decoration: InputDecoration(
                labelText: 'Marca ou modelo do veículo',
                hintText: 'Ex.: Corolla',
                prefixIcon: const Icon(Icons.directions_car),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                errorText: _erro,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _pesquisar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.search),
                    label: const Text('Pesquisar'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _novaPesquisa,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Nova pesquisa'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_termoPesquisado == null)
              const Text(
                'Digite a marca ou o modelo e toque em Pesquisar.',
                style: TextStyle(color: Colors.black54),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(
                  'Pesquisando por: "$_termoPesquisado"',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${resultados.length} veículo(s) encontrado(s) — dados provisórios',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: resultados.isEmpty
                    ? const Center(
                  child: Text(
                    'Nenhum veículo encontrado. Tente outra marca ou modelo.',
                    textAlign: TextAlign.center,
                  ),
                )
                    : ListView.builder(
                  itemCount: resultados.length,
                  itemBuilder: (context, i) => _cardVeiculo(resultados[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cardVeiculo(Map<String, String> v) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 55,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.directions_car, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v['modelo']!,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(v['detalhes']!, style: const TextStyle(color: Colors.black54)),
                Text(
                  v['preco']!,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}