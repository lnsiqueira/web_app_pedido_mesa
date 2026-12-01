import 'package:flutter/material.dart';

const _laranja = Color(0xFFE8710A);

/// Como o cliente do quarto paga o pedido.
enum FormaPagamentoQuarto { pix, maquininha }

/// PIX no quarto: a opção já existe na tela, mas por enquanto fica escondida
/// (só aparece "Na entrega"). Para liberar, troque para true.
const pixNoQuartoAtivo = false;

/// Pedido pelo quarto: no lugar de informar a comanda, o cliente escolhe como
/// paga. Devolve a forma escolhida ou null se fechar.
Future<FormaPagamentoQuarto?> escolherFormaPagamentoQuarto(
    BuildContext context) {
  return showModalBottomSheet<FormaPagamentoQuarto>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) => const FormaPagamentoQuartoSheet(),
  );
}

class FormaPagamentoQuartoSheet extends StatelessWidget {
  const FormaPagamentoQuartoSheet(
      {super.key, this.pixAtivo = pixNoQuartoAtivo});

  /// Mostra a opção PIX (por padrão segue [pixNoQuartoAtivo])
  final bool pixAtivo;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // alça
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Como você quer pagar?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (pixAtivo) ...[
              _Opcao(
                icone: Icons.pix_rounded,
                titulo: 'PIX',
                descricao: 'Pague agora, pelo celular',
                onTap: () => Navigator.pop(context, FormaPagamentoQuarto.pix),
              ),
              const SizedBox(height: 12),
            ],
            _Opcao(
              icone: Icons.credit_card_rounded,
              titulo: 'Na entrega',
              descricao: 'O garçom leva a maquininha quando o pedido chegar',
              onTap: () =>
                  Navigator.pop(context, FormaPagamentoQuarto.maquininha),
            ),
          ],
        ),
      ),
    );
  }
}

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.icone,
    required this.titulo,
    required this.descricao,
    required this.onTap,
  });

  final IconData icone;
  final String titulo;
  final String descricao;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icone, color: _laranja, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(descricao,
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade700)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
