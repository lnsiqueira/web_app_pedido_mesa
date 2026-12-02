import 'package:flutter/material.dart';
import 'package:webapp_pedido_mesa/widgets/boas_vindas_quarto.dart'
    show naoEncolherDemaisComTeclado;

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

/// Depois da forma de pagamento: nome do cliente (vai na comanda).
/// Fica no alto da tela para o teclado do celular não cobrir.
Future<String?> pedirNomeClienteQuarto(BuildContext context,
    {String inicial = ''}) {
  return showDialog<String>(
    context: context,
    builder: (_) => NomeClienteQuartoDialog(inicial: inicial),
  );
}

class NomeClienteQuartoDialog extends StatefulWidget {
  const NomeClienteQuartoDialog({super.key, this.inicial = ''});

  final String inicial;

  @override
  State<NomeClienteQuartoDialog> createState() =>
      _NomeClienteQuartoDialogState();
}

class _NomeClienteQuartoDialogState extends State<NomeClienteQuartoDialog> {
  late final _nome = TextEditingController(text: widget.inicial);
  bool _erro = false;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _confirmar() {
    final nome = _nome.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (nome.length < 2) {
      setState(() => _erro = true);
      return;
    }
    Navigator.pop(context, nome);
  }

  @override
  Widget build(BuildContext context) {
    return naoEncolherDemaisComTeclado(
        context,
        Dialog(
          // no alto: com o teclado aberto (Android ou iPhone) continua visível
          alignment: Alignment.topCenter,
          insetPadding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Qual é o seu nome?',
                          style: TextStyle(
                              fontSize: 21, fontWeight: FontWeight.w800),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Fechar',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text('Para o garçom saber de quem é o pedido.',
                      style:
                          TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nome,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    onChanged: (_) {
                      if (_erro) setState(() => _erro = false);
                    },
                    onSubmitted: (_) => _confirmar(),
                    style: const TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      hintText: 'Seu nome',
                      counterText: '',
                      errorText: _erro ? 'Informe o seu nome' : null,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: _laranja, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _laranja,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _confirmar,
                      child: const Text('Enviar pedido',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }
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
