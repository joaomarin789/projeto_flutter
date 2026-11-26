import 'package:flutter/material.dart';

/// Imagem da receita com alternativa visual quando a URL falta ou falha (RF02).
class ImagemReceita extends StatelessWidget {
  final String? url;
  final double largura;
  final double altura;
  final double raio;

  const ImagemReceita({
    super.key,
    required this.url,
    required this.largura,
    required this.altura,
    this.raio = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: SizedBox(
        width: largura,
        height: altura,
        child: url == null
            ? _alternativa(context)
            : Image.network(
                url!,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                loadingBuilder: (context, child, progresso) {
                  if (progresso == null) return child;
                  return Container(
                    color: Colors.orange.shade50,
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (context, erro, pilha) => _alternativa(context),
              ),
      ),
    );
  }

  Widget _alternativa(BuildContext context) {
    return Container(
      color: Colors.orange.shade100,
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant_menu,
        color: Colors.orange.shade700,
        size: altura * 0.4,
      ),
    );
  }
}
